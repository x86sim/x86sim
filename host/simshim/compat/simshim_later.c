// x86Sim: services on demand. A boot leaves the jobs of the features only some apps need (features-def.json "auto") out
// of launchd, in <device>/LaunchDaemons-later, with a list of their Mach services (core later.rs writes both). An app
// that asks for one of these services gets the feature's jobs loaded first, here, and then its connection as ever.
// Apple's daemons and SpringBoard ask for them at every boot too, without anybody using them: for those they are not
// there, as with the feature switched off. Once loaded a job stays until the next boot (idle, jetsam ends its process).
// A simulator's launchctl loads them. A retail iPhone's or iPad's firmware has none, and its apps may not ask launchd:
// there host/later does, as root, which launchd starts for the request (core retail/services.rs writes its list).
#include <TargetConditionals.h>
#if TARGET_OS_SIMULATOR || TARGET_OS_IOS   // the kinds of device with features on auto
#include "simshim_real.h"
#include <dispatch/dispatch.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <mach/mach.h>
#include <mach-o/dyld.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

extern char** environ;
extern int posix_spawn(pid_t*, const char*, const void*, const void*, char* const*, char* const*);   // (spawn.h forbids it on a Watch and a TV)
typedef struct _xpc_connection_s* xpc_connection_t;
typedef struct xpc_session_s* xpc_session_t;
typedef struct _xpc_rich_error_s* xpc_rich_error_t;
extern xpc_connection_t xpc_connection_create_mach_service(const char* name, dispatch_queue_t q, uint64_t flags);
extern xpc_session_t xpc_session_create_mach_service(const char* name, dispatch_queue_t q, uint64_t flags, xpc_rich_error_t* err);
extern kern_return_t bootstrap_look_up(mach_port_t bp, const char* name, mach_port_t* port);
extern kern_return_t bootstrap_look_up2(mach_port_t bp, const char* name, mach_port_t* port, pid_t pid, uint64_t flags);

static char g_dir[PATH_MAX];   // <device>/LaunchDaemons-later; a retail device's: RETAIL_DIR
static char* g_list;           // its "services" file: "S <service> <feature>" and "J <feature> <label>" lines; a retail device's:
                               // "S <service> <label>" alone; NULL: nothing to do

#if SIMSHIM_RETAIL
#define RETAIL_DIR "/private/var/x86sim/later"
#endif

// The user's apps, tests and extensions (outside the runtime) and the runtime's own apps, but for its UI services that
// are always up and its extensions (at every boot Wallet's and Screen Time's widgets ask, shown or not)
static bool asks_for_a_user(void)
{
	static const char* const shell[] = {"InputUI", "PosterBoard", "WidgetRenderer_Default", "WidgetRenderer_Activities", "Spotlight",
		"ClockFace", "PineBoard", "HeadBoard", "TVSystemUIService"};   // (a Watch's, a TV's; a Vision Pro's: below)
	char exe[PATH_MAX]; uint32_t n = sizeof exe;
	if (_NSGetExecutablePath(exe, &n))
		return false;
	for (unsigned i = 0; i < sizeof shell / sizeof *shell; i++)
		if (!strcmp(getprogname(), shell[i]))
			return false;
#if SIMSHIM_RETAIL
	// (Weather's widget is where the user's apps are: what Apple's own extensions ask for does not count there either.) A
	// service that runs because an app asked for it asks for that app
	const char* label = getenv("XPC_SERVICE_NAME");
	if (strstr(exe, ".appex/"))
		return label && strncmp(label, "com.apple.", 10);
	if (strstr(exe, "/containers/Bundle/Application/") || !strncmp(exe, "/Applications/", 14))
		return true;
	char loaded[PATH_MAX];
	return label && *label && snprintf(loaded, sizeof loaded, RETAIL_DIR "/loaded-%s", label) < (int) sizeof loaded && !access(loaded, F_OK);
#else
	const char* root = getenv("SIMULATOR_ROOT");
	return root && (strncmp(exe, root, strlen(root)) || (strstr(exe + strlen(root), "/Applications/") && !strstr(exe, ".appex/") && !strstr(exe, "/Applications/Reality")));
#endif
}

static void later_read(void* unused)
{
	char p[PATH_MAX]; struct stat st; int fd;
	(void) unused;
	if (!asks_for_a_user())
		return;
#if SIMSHIM_RETAIL
	snprintf(g_dir, sizeof g_dir, "%s", RETAIL_DIR);
#else
	const char* data = getenv("SIMULATOR_SHARED_RESOURCES_DIRECTORY");
	if (!data)
		return;
	snprintf(g_dir, sizeof g_dir, "%s/../LaunchDaemons-later", data);
#endif
	snprintf(p, sizeof p, "%s/services", g_dir);
	if ((fd = open(p, O_RDONLY | O_CLOEXEC)) < 0)
		return;
	char* b = !fstat(fd, &st) ? calloc(1, (size_t) st.st_size + 1) : NULL;
	if (b && read(fd, b, (size_t) st.st_size) == st.st_size)
		g_list = b;
	else
		free(b);
	close(fd);
}

#if SIMSHIM_RETAIL
static __typeof__(&xpc_connection_create_mach_service) g_connection;   // the real ones, past shim_enter's jump
static __typeof__(&xpc_session_create_mach_service) g_session;
static __typeof__(&bootstrap_look_up) g_look_up;
static __typeof__(&bootstrap_look_up2) g_look_up2;
typedef void* xpc_object_t;
extern xpc_object_t xpc_dictionary_create(const char* const* keys, const xpc_object_t* values, size_t n);
extern void xpc_dictionary_set_string(xpc_object_t d, const char* key, const char* value);
extern xpc_object_t xpc_connection_send_message_with_reply_sync(xpc_connection_t c, xpc_object_t m);
extern void xpc_connection_set_event_handler(xpc_connection_t c, void (^h)(xpc_object_t));
extern void xpc_connection_resume(xpc_connection_t c);
extern void xpc_connection_cancel(xpc_connection_t c);
extern void xpc_release(xpc_object_t o);

// Has host/later load the one job that has the service, unless it did already (its "loaded-<label>")
static void later_load(const char* service, const char* label)
{
	char done[PATH_MAX];
	snprintf(done, sizeof done, "%s/loaded-%s", g_dir, label);
	if (!g_connection || !access(done, F_OK))
		return;
	xpc_connection_t c = g_connection("com.x86sim.later", NULL, 0);
	if (!c)
		return;
	xpc_connection_set_event_handler(c, ^(xpc_object_t e) { (void) e; });
	xpc_connection_resume(c);
	xpc_object_t m = xpc_dictionary_create(NULL, NULL, 0);
	xpc_dictionary_set_string(m, "service", service);
	xpc_object_t r = xpc_connection_send_message_with_reply_sync(c, m);
	if (r)
		xpc_release(r);
	xpc_release(m);
	xpc_connection_cancel(c);
	xpc_release(c);
}
#else
// Loads the feature's jobs that are still there, all with one launchctl, one process at a time
static void later_load(const char* service, const char* feature)
{
	enum { kMax = 32 };
	char lock[PATH_MAX], tool[PATH_MAX], line[160], *argv[kMax + 3] = {tool, "load"};
	int n = 2, fd, status = -1; pid_t pid;
	snprintf(lock, sizeof lock, "%s/lock", g_dir);
	if ((fd = open(lock, O_CREAT | O_RDWR | O_CLOEXEC, 0666)) < 0)
		return;
	while (flock(fd, LOCK_EX) && errno == EINTR) ;
	const size_t k = (size_t) snprintf(line, sizeof line, "\nJ %s ", feature);
	for (const char* at = g_list; n < kMax + 2 && (at = strstr(at, line)); at += k) {
		char from[PATH_MAX], to[PATH_MAX]; const int l = (int) strcspn(at + k, "\n");
		snprintf(from, sizeof from, "%s/%.*s.plist", g_dir, l, at + k);
		snprintf(to, sizeof to, "%s/../LaunchDaemons/%.*s.plist", g_dir, l, at + k);
		if (!rename(from, to))   // not there: loaded already, with a feature that has it too
			argv[n++] = strdup(to);
	}
	if (n > 2) {
		const uint64_t t = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
		snprintf(tool, sizeof tool, "%s/bin/launchctl", getenv("SIMULATOR_ROOT"));
		const int e = posix_spawn(&pid, tool, NULL, NULL, argv, environ);
		if (!e)
			while (waitpid(pid, &status, 0) < 0 && errno == EINTR) ;
		snprintf(lock, sizeof lock, "%s/log", g_dir);
		FILE* out = fopen(lock, "ae");
		if (out) {
			fprintf(out, "%ld %s: %s asked for %s: %d jobs in %llu ms%s\n", (long) time(NULL), feature, getprogname(), service, n - 2,
			        (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t) / 1000000, e || status ? " (launchctl failed)" : "");
			fclose(out);
		}
	}
	while (n > 2)
		free(argv[--n]);
	close(fd);
}
#endif

static void later_need(const char* service)
{
	static dispatch_once_t once;
	char line[256], feature[128] = "";   // (a retail device's: the job's label)
	dispatch_once_f(&once, NULL, later_read);
	if (!g_list || !service)
		return;
	const int k = snprintf(line, sizeof line, "\nS %s ", service);
	const char* at = k < (int) sizeof line ? strstr(g_list, line) : NULL;
	if (at && sscanf(at + k, "%127[^\n]", feature) == 1)
		later_load(service, feature);
}

static xpc_connection_t shim_later_connection(const char* name, dispatch_queue_t q, uint64_t flags)
{
	if (!(flags & 1 /* XPC_CONNECTION_MACH_SERVICE_LISTENER */))
		later_need(name);
#if SIMSHIM_RETAIL
	return g_connection(name, q, flags);
#else
	return SHIM_REAL(xpc_connection_create_mach_service)(name, q, flags);
#endif
}

static xpc_session_t shim_later_session(const char* name, dispatch_queue_t q, uint64_t flags, xpc_rich_error_t* err)
{
	later_need(name);
#if SIMSHIM_RETAIL
	return g_session(name, q, flags, err);
#else
	return SHIM_REAL(xpc_session_create_mach_service)(name, q, flags, err);
#endif
}

static kern_return_t shim_later_look_up(mach_port_t bp, const char* name, mach_port_t* port)
{
	later_need(name);
#if SIMSHIM_RETAIL
	return g_look_up(bp, name, port);
#else
	return SHIM_REAL(bootstrap_look_up)(bp, name, port);
#endif
}

static kern_return_t shim_later_look_up2(mach_port_t bp, const char* name, mach_port_t* port, pid_t pid, uint64_t flags)
{
	later_need(name);
#if SIMSHIM_RETAIL
	return g_look_up2(bp, name, port, pid, flags);
#else
	return SHIM_REAL(bootstrap_look_up2)(bp, name, port, pid, flags);
#endif
}

#if SIMSHIM_RETAIL
#include "simshim_enter.h"

// In a shipped device's shared cache the libraries call each other directly (NSXPCConnection jumps into libxpc), past
// every pointer dyld's interposing replaces. And dyld replaces them in every library of the cache that has one, loaded or
// not, in every program: for bootstrap_look_up that was 27 pages in each, 12 MB a phone. So these functions are entered
// through a jump to ours (shim_enter), in the programs that ask for a user.
// The jump, with the way around it in *real before the first caller comes through
#define LATER_ENTER(real, fn, ours) do { void* around = shim_enter((void*) &fn, (void*) &ours, (void**) &real); \
	if (!around) fprintf(stderr, "simshim: " #fn " cannot be entered: no services on demand through it\n"); } while (0)

__attribute__((constructor)) static void shim_later_init(void)   // before the program has other threads
{
	if (!asks_for_a_user() || access(RETAIL_DIR "/services", R_OK))
		return;
	LATER_ENTER(g_connection, xpc_connection_create_mach_service, shim_later_connection);
	if (!g_connection)   // (later_load asks host/later through it)
		return;
	LATER_ENTER(g_session, xpc_session_create_mach_service, shim_later_session);
	LATER_ENTER(g_look_up, bootstrap_look_up, shim_later_look_up);
	LATER_ENTER(g_look_up2, bootstrap_look_up2, shim_later_look_up2);
}
#else
DYLD_INTERPOSE(shim_later_connection, xpc_connection_create_mach_service)
DYLD_INTERPOSE(shim_later_session, xpc_session_create_mach_service)
DYLD_INTERPOSE(shim_later_look_up, bootstrap_look_up)
DYLD_INTERPOSE(shim_later_look_up2, bootstrap_look_up2)
#endif
#endif
