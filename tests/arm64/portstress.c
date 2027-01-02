// Many Mach ports and XPC peers at once, each message counted: every one has to come once, whole and in order. What it is for:
// each port with a dispatch source or an XPC connection is a kqueue channel to darlingserver (libkqueue's linux/machport.c), and a lost
// wake-up there is a message that never comes.
//   ports    mach messages to PORTS ports from SENDERS threads, every 16th with out-of-line memory, received by dispatch sources
//   peers    XPC connections to an anonymous listener: messages with and without a reply
//   churn    sources made, used once and cancelled
//   trips    round trips one at a time: a mach message and back through a source, and XPC with a reply, at once and
//            after a pause; median and 90 % in us
//   exec     the program replaces itself while all of that is open, and does a short round again
// Usage: portstress.sim [seconds, 10] [ports, 200], or portstress.sim trips [count, 3000]; build: clang -isysroot <iPhoneSimulator.sdk> -target arm64-apple-ios17.0-simulator -fblocks
#include <dispatch/dispatch.h>
#include <mach/mach.h>
#include <mach/mach_time.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <unistd.h>
#include <xpc/xpc.h>

enum { SENDERS = 8, MAX_PORTS = 1000, PEERS = 24 };
typedef struct { mach_msg_header_t h; mach_msg_body_t body; mach_msg_ool_descriptor_t ool; uint32_t value; } Big;
typedef struct { mach_msg_header_t h; uint32_t value; } Small;
typedef union { Small small; Big big; char room[sizeof(Big) + 128]; } Any;

static int ports = 200;
static mach_port_t port[MAX_PORTS];
static _Atomic uint32_t sent[MAX_PORTS], received[MAX_PORTS], peerSent[PEERS], peerReceived[PEERS];
static atomic_int failures;
static atomic_bool stop;
#define BAD(...) do { if (atomic_fetch_add(&failures, 1) < 10) printf("FAIL " __VA_ARGS__); } while (0)

static double now(void) {
	static mach_timebase_info_data_t base;
	if (!base.denom) mach_timebase_info(&base);
	return (double)mach_absolute_time() * base.numer / base.denom / 1e9;
}

static mach_port_t makePort(void) {
	mach_port_t p;
	mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &p);
	mach_port_insert_right(mach_task_self(), p, p, MACH_MSG_TYPE_MAKE_SEND);
	return p;
}

static int sendValue(mach_port_t to, uint32_t value, int big, int timeout) {
	Any m = {0};
	m.small.h.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, 0);
	m.small.h.msgh_remote_port = to;
	m.small.h.msgh_size = sizeof(Small);
	m.small.value = value;
	static char memory[40000];
	if (big) {
		m.big.h.msgh_bits |= MACH_MSGH_BITS_COMPLEX;
		m.big.h.msgh_size = sizeof(Big);
		m.big.body.msgh_descriptor_count = 1;
		m.big.ool = (mach_msg_ool_descriptor_t){ .address = memory, .size = sizeof(memory), .copy = MACH_MSG_VIRTUAL_COPY, .type = MACH_MSG_OOL_DESCRIPTOR };
		m.big.value = value;
	}
	return mach_msg(&m.small.h, MACH_SEND_MSG | (timeout ? MACH_SEND_TIMEOUT : 0), m.small.h.msgh_size, 0, 0, timeout, 0);
}

static int receive(mach_port_t from, uint32_t* value) {
	Any m;
	if (mach_msg(&m.small.h, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof(m), from, 0, 0) != KERN_SUCCESS) return 0;
	if (m.small.h.msgh_bits & MACH_MSGH_BITS_COMPLEX) {
		*value = m.big.value;
		if (m.big.ool.size != 40000) BAD("out-of-line memory of %u bytes\n", m.big.ool.size);
		vm_deallocate(mach_task_self(), (vm_address_t)m.big.ool.address, m.big.ool.size);
	} else {
		*value = m.small.value;
	}
	return 1;
}

static void* sender(void* arg) {
	int s = (int)(intptr_t)arg;
	for (uint32_t i = 0; !stop; i++) {
		int p = s + (int)(arc4random_uniform((uint32_t)((ports - s + SENDERS - 1) / SENDERS))) * SENDERS; // a port has one sender
		if (sendValue(port[p], sent[p] + 1, i % 16 == 0, 200) == KERN_SUCCESS) sent[p]++;
		if (i % 64 == 0) usleep(200);
	}
	return NULL;
}

static xpc_connection_t listener;
static void listenForPeers(void) {
	listener = xpc_connection_create(NULL, dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0));
	xpc_connection_set_event_handler(listener, ^(xpc_object_t peer) {
		if (xpc_get_type(peer) != XPC_TYPE_CONNECTION) return;
		xpc_connection_set_event_handler((xpc_connection_t)peer, ^(xpc_object_t m) {
			if (xpc_get_type(m) != XPC_TYPE_DICTIONARY) return;
			uint32_t n = (uint32_t)xpc_dictionary_get_uint64(m, "n");
			int64_t p = xpc_dictionary_get_int64(m, "p");
			if (p >= 0 && ++peerReceived[p] != n) BAD("peer %lld: message %u instead of %u\n", p, n, (uint32_t)peerReceived[p]);
			xpc_object_t reply = xpc_dictionary_create_reply(m);
			if (reply) {
				xpc_dictionary_set_uint64(reply, "n", n);
				xpc_connection_send_message((xpc_connection_t)peer, reply);
				xpc_release(reply);
			}
		});
		xpc_connection_resume((xpc_connection_t)peer);
		xpc_retain(peer);
	});
	xpc_connection_resume(listener);
}
static xpc_connection_t connectPeer(void) {
	xpc_endpoint_t endpoint = xpc_endpoint_create(listener);
	xpc_connection_t c = xpc_connection_create_from_endpoint(endpoint);
	xpc_connection_set_event_handler(c, ^(xpc_object_t e) { (void)e; });
	xpc_connection_resume(c);
	xpc_release(endpoint);
	return c;
}
static uint32_t ask(xpc_connection_t c, int64_t p, uint32_t n, int reply) {
	xpc_object_t m = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_uint64(m, "n", n);
	xpc_dictionary_set_int64(m, "p", p);
	uint32_t answer = n;
	if (reply) {
		xpc_object_t r = xpc_connection_send_message_with_reply_sync(c, m);
		answer = xpc_get_type(r) == XPC_TYPE_DICTIONARY ? (uint32_t)xpc_dictionary_get_uint64(r, "n") : 0;
		xpc_release(r);
	} else {
		xpc_connection_send_message(c, m);
	}
	xpc_release(m);
	return answer;
}
static xpc_connection_t peers[PEERS];
static void* peerThread(void* arg) {
	int first = (int)(intptr_t)arg;
	for (uint32_t i = 0; !stop; i++) {
		int p = first + (int)(i % (PEERS / 4)) * 4;
		uint32_t n = ++peerSent[p];
		if (ask(peers[p], p, n, i % 3 == 0) != n) BAD("peer %d: a wrong answer to %u\n", p, n);
	}
	return NULL;
}

static atomic_int churned;
static void* churn(void* arg) {
	(void)arg;
	while (!stop) {
		mach_port_t p = makePort();
		dispatch_semaphore_t got = dispatch_semaphore_create(0), gone = dispatch_semaphore_create(0);
		dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_MACH_RECV, p, 0, dispatch_get_global_queue(0, 0));
		dispatch_source_set_event_handler(s, ^{ uint32_t v; while (receive(p, &v)) dispatch_semaphore_signal(got); });
		dispatch_source_set_cancel_handler(s, ^{ dispatch_semaphore_signal(gone); });
		dispatch_resume(s);
		sendValue(p, 1, 0, 0);
		if (dispatch_semaphore_wait(got, dispatch_time(0, 10 * NSEC_PER_SEC))) BAD("a new source never saw its message\n");
		dispatch_source_cancel(s);
		if (dispatch_semaphore_wait(gone, dispatch_time(0, 10 * NSEC_PER_SEC))) BAD("a source was never cancelled\n");
		dispatch_release(s);
		mach_port_deallocate(mach_task_self(), p);
		mach_port_mod_refs(mach_task_self(), p, MACH_PORT_RIGHT_RECEIVE, -1);
		churned++;
	}
	return NULL;
}

static int byValue(const void* a, const void* b) { double x = *(const double*)a, y = *(const double*)b; return x < y ? -1 : x > y; }
// pause: us before each, so that the receiver sleeps in kevent; without, it is often still awake and takes the message directly
static void trips(const char* name, int n, int pause, void (^once)(void)) {
	double* t = malloc((size_t)n * sizeof(double));
	struct rusage b;
	getrusage(RUSAGE_SELF, &b);
	double before = (double)(b.ru_utime.tv_sec + b.ru_stime.tv_sec) * 1e6 + b.ru_utime.tv_usec + b.ru_stime.tv_usec;
	for (int i = 0; i < n / 10; i++) once();
	for (int i = 0; i < n; i++) { if (pause) usleep((useconds_t)pause); double a = now(); once(); t[i] = (now() - a) * 1e6; }
	qsort(t, (size_t)n, sizeof(double), byValue);
	struct rusage u;
	getrusage(RUSAGE_SELF, &u);
	double cpu = (double)(u.ru_utime.tv_sec + u.ru_stime.tv_sec) * 1e6 + u.ru_utime.tv_usec + u.ru_stime.tv_usec - before;
	printf("trip %s: median %.1f us, 90 %% %.1f us, %.1f us of this program's CPU each\n", name, t[n / 2], t[n * 9 / 10], cpu / (n + n / 10));
	free(t);
}

int main(int argc, char** argv) {
	setvbuf(stdout, NULL, _IOLBF, 0);
	int again = argc > 1 && !strcmp(argv[1], "again");
	double seconds = again ? 1 : argc > 1 ? atof(argv[1]) : 10;
	if (!again && argc > 2 && strcmp(argv[1], "trips")) ports = atoi(argv[2]);
	if (ports > MAX_PORTS) ports = MAX_PORTS;
	dispatch_queue_t queue[4];
	for (int i = 0; i < 4; i++) queue[i] = dispatch_queue_create("ports", i < 2 ? DISPATCH_QUEUE_SERIAL : DISPATCH_QUEUE_CONCURRENT);
	for (int i = 0; i < ports; i++) {
		port[i] = makePort();
		dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_MACH_RECV, port[i], 0, queue[i % 4]);
		dispatch_source_set_event_handler(s, ^{
			uint32_t v;
			while (receive(port[i], &v)) if (++received[i] != v) BAD("port %d: message %u instead of %u\n", i, v, (uint32_t)received[i]);
		});
		dispatch_resume(s);
	}
	listenForPeers();
	for (int i = 0; i < PEERS; i++) peers[i] = connectPeer();

	if (!again) {
		int only = argc > 1 && !strcmp(argv[1], "trips"), n = only && argc > 2 ? atoi(argv[2]) : 3000;
		mach_port_t there = makePort(), back = makePort();
		dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_MACH_RECV, there, 0, dispatch_queue_create("trip", NULL));
		dispatch_source_set_event_handler(s, ^{ uint32_t v; while (receive(there, &v)) sendValue(back, v, 0, 0); });
		dispatch_resume(s);
		void (^mach)(void) = ^{ Any m; sendValue(there, 1, 0, 0); mach_msg(&m.small.h, MACH_RCV_MSG, 0, sizeof(m), back, 0, 0); };
		trips("mach", n, 0, mach);
		trips("mach, asleep", n / 2, 500, mach);
		xpc_connection_t c = connectPeer();
		trips("xpc", n, 0, ^{ ask(c, -1, 1, 1); });
		trips("xpc, asleep", n / 2, 500, ^{ ask(c, -1, 1, 1); });
		if (only) return 0;
	}

	pthread_t t[SENDERS + 5];
	for (int i = 0; i < SENDERS; i++) pthread_create(&t[i], NULL, sender, (void*)(intptr_t)i);
	for (int i = 0; i < 4; i++) pthread_create(&t[SENDERS + i], NULL, peerThread, (void*)(intptr_t)i);
	pthread_create(&t[SENDERS + 4], NULL, churn, NULL);
	double end = now() + seconds;
	while (now() < end && failures < 10) usleep(20000);
	stop = true;
	for (int i = 0; i < SENDERS + 5; i++) pthread_join(t[i], NULL);
	// what is under way arrives within 10 s
	uint64_t all = 0, peerAll = 0;
	int left = 1;
	for (double limit = now() + 10; left && now() < limit; usleep(5000)) {
		left = 0; all = peerAll = 0;
		for (int i = 0; i < ports; i++) { left += sent[i] != received[i]; all += received[i]; }
		for (int i = 0; i < PEERS; i++) { left += peerSent[i] != peerReceived[i]; peerAll += peerReceived[i]; }
	}
	if (left) BAD("%d ports and peers still miss messages\n", left);
	printf("%s: %llu messages on %d ports, %llu to %d peers, %d sources made and cancelled\n", again ? "after exec" : "stress", all, ports, peerAll, PEERS, (int)churned);
	if (failures) { printf("FAILED\n"); return 1; }
	if (!again) {
		stop = false;
		for (int i = 0; i < 3; i++) pthread_create(&t[i], NULL, sender, (void*)(intptr_t)i);
		usleep(20000);
		execv(argv[0], (char*[]){ argv[0], "again", NULL });
		printf("FAIL execv\nFAILED\n");
		return 1;
	}
	printf("PASSED\n");
	return 0;
}
