// libarm64jit: the guest heap behind native malloc (malloc.cpp).
//
// Guest heap blocks must lie below 64 GB: arm64 iOS code packs pointers with flag bits above bit 36-47 (Swift and
// ObjC both do), and Darling's own malloc hands out 0x7f.. addresses. So this is a small native allocator over memory
// from reserve_aligned() (the guest-VM range [12 GB, 63 GB)):
// - small blocks (<= 32 KB): 40 size classes (16-byte steps to 128, then 4 per doubling), each class carving 1 MB
//   chunks; power-of-two classes are naturally aligned (blocks start at the 1 MB-aligned chunk base), which serves
//   memalign up to 4 KB. Per-thread free-list caches, refilled from / flushed to a global list per class.
// - large blocks: their own 16K-aligned mapping, sizes in a locked map.
// A chunk table (one byte per MB of the guest range) gives malloc_size in O(1). Pointers the heap does not own fall
// back to Darling's malloc (blocks that native code allocated and the guest frees).
// Speed 8: a scavenger thread (every 5 s) sorts each class's global free list and gives back (MADV_DONTNEED) the whole
// pages that free blocks cover; those blocks move to a side list kept in host memory (their headers would re-touch
// the pages), and refill hands them out after the free list. X86SIM_A64_GHEAP_SCAVENGE=0 turns it off.
// It looks at any class with a page of free blocks: with 256 KB as the least, 90 processes of 40 classes kept 45 MB.
// Speed 13: zero on free, as Apple's libmalloc does for small blocks. A free small block is all zero except its 16-byte
// header (list link + free marker), which small_alloc clears, so every small allocation comes back zeroed (and calloc
// needs no memset). Code relies on it: assetsd's LEOTokenizerCreate ARC-stores into a fresh sqlite3_malloc(8) and
// released the stale free-list link it found there. X86SIM_A64_GHEAP_ZERO=0 turns it off.
// RAM 15 (zero pages): zeroing by memset kept every page of a free block resident, also pages its owner never
// touched: free blocks of the 5-32 KB classes were 21 of a phone's ~37 MB of resident all-zero memory at idle (thread
// caches and global lists hold them). A free block now gives its whole interior pages back (MADV_DONTNEED: they read
// as zero and fault in fresh when used again) and memsets only the partial pages at its ends.
// X86SIM_A64_GHEAP_RELEASE=<bytes> is the smallest page run given back (default 4096; 0: memset everything, as before).
// A large calloc no longer memsets: large blocks are fresh mappings (reserve_low maps them anew), already zero.
#include "a64.h"
#include <cerrno>
#include <cstdlib>
#include <signal.h>
#include <atomic>
#include <mutex>
#include <thread>
#include <unistd.h>
#include <algorithm>
#include <string>
#include <unordered_map>
#include <vector>
#include <sys/mman.h>

namespace a64 {

namespace {

constexpr u64 kLo = 0x300000000ull, kHi = 0xFC0000000ull, kChunk = 1ull << 20;
constexpr size_t kMaxSmall = 32768;
constexpr int kClasses = 40;
uint32_t g_class_size[kClasses + 1];
uint8_t g_class_of[kMaxSmall / 16 + 1];      // (size + 15) / 16 -> class
uint8_t g_chunk_class[(kHi - kLo) / kChunk];  // 0: not a small chunk; else class + 1

struct FreeBlock { FreeBlock *next; u64 magic; };
// Freed small blocks carry a marker in their second word: a second free of the same block is reported (with the
// guest backtrace) and ignored instead of corrupting the free lists.
// The marker can also be data. The first 16 bytes of a free block (list link and marker) are readable guest memory,
// and a guest that reads a block just freed (Apple's allocator leaves zeros there) can copy them into a live block:
// a SwiftUI app on iOS 26.5, at every launch (ForEach over _VariadicView_Children: the 104-byte frame of the
// subscript's read coroutine got the first 16 bytes of a Swift object deallocated just before). Freeing that live
// block printed "gheap: double free" with a 128-frame backtrace and leaked it. A free block is zero after its header
// (zero on free, Speed 13), so a block with the marker and anything else in its body is live and is freed as usual
// (marked_free). The guest-code fast paths compare only the marker and leave a match to gh_free: they need no change.
constexpr u64 kFreeMagic = 0x5f2c8e1d0a7b4f63ull;
struct Batch { FreeBlock *head; uint32_t n; };
struct Global {
    std::mutex mu;
    // What a thread gave back at once stays together and goes to the next that asks as it is: following a list of blocks that other
    // threads wrote, with the lock held, took four threads in bursts 100 to 700 ns a block.
    std::vector<Batch> batches;
    FreeBlock *free = nullptr;  // single ones: what a clean-up left, and what was over when a batch was split
    u64 carve = 0, carve_end = 0;  // current chunk
    u64 chunks = 0, nfree = 0;     // stats (memlog): chunks carved, blocks in batches and on the list
    std::vector<u64> released;     // free blocks whose pages were given back (no header written)
    u64 scavenged_at = 0;          // nfree after the last scavenge (skip a class until it grows)
} g_global[kClasses];
std::atomic<u64> g_released_bytes{0};
const bool g_zero = [] { const char *e = getenv("X86SIM_A64_GHEAP_ZERO"); return !(e && *e == '0'); }();
const u64 g_release_min = [] {
    const char *e = getenv("X86SIM_A64_GHEAP_RELEASE");
    return e && *e ? strtoull(e, nullptr, 0) : 4096ull;
}();

std::mutex g_large_mu;
std::unordered_map<u64, u64> g_large;  // address -> mapped size
u64 g_large_bytes;

struct Native {
    void (*free)(void *);
    size_t (*size)(const void *);
} d;

uint32_t g_limit[kClasses];  // limit_for(c)
constexpr uint32_t kGrowAfter = 16;  // flushes of a class
u64 g_default_zone;          // malloc.cpp's guest-side default zone (Perf 17: malloc_default_zone / zone fast paths)
struct Cache {
    // Perf 16: the first fields are read and written by the guest-code malloc/calloc/free fast paths
    // (tests/arm64/guestmalloc/*.s; guest TSD slot kHeapTsdSlot points here): offsets fixed below.
    FreeBlock *head[kClasses] = {};
    uint32_t count[kClasses] = {};
    const uint8_t *class_of = g_class_of;
    const uint8_t *chunk_class = g_chunk_class;
    const uint32_t *class_size = g_class_size;
    const uint32_t *limit = own_limit;
    const u64 *default_zone = &g_default_zone;
    uint8_t fills[kClasses] = {};  // refills so far (the batch doubles from 1 block)
    Cache *next = nullptr, **prev = nullptr;  // all thread caches (stats)
    // Free blocks this thread keeps of each class: a quarter of limit_for at first, twice as many after every kGrowAfter flushes.
    // Most threads of a phone did their work long ago, and sat on 18 MB; but where several allocate in bursts, they wait for each
    // other at the shared lists with so few (4 threads: 20 -> 200 ns a block). None of 4 KB and more at first: each keeps a page for its link.
    uint32_t own_limit[kClasses];
    uint8_t flushes[kClasses] = {};
    Cache();
    ~Cache();
};
std::mutex g_caches_mu;
Cache *g_caches;
Cache::Cache() {
    for (int c = 0; c < kClasses; c++) own_limit[c] = g_class_size[c] < 4096 ? std::max(2u, g_limit[c] / 4) : 0;
    std::lock_guard l(g_caches_mu);
    next = g_caches; prev = &g_caches;
    if (g_caches) g_caches->prev = &next;
    g_caches = this;
}
static_assert(offsetof(Cache, count) == 320 && offsetof(Cache, class_of) == 480 && offsetof(Cache, chunk_class) == 488 &&
              offsetof(Cache, class_size) == 496 && offsetof(Cache, limit) == 504 && offsetof(Cache, default_zone) == 512,
              "guest-code malloc offsets");
thread_local Cache t_cache;
void start_scavenger();

uint32_t limit_for(int c) {  // cached blocks per class: about 32 KB, at least 2, at most 256
    // (Speed 8: was 64 KB / at least 8, so the 13 classes of 8-32 KB held up to 1.5 MB per thread)
    uint32_t n = 32768 / g_class_size[c];
    return n < 2 ? 2 : n > 256 ? 256 : n;
}

void init_classes() {
    int c = 0;
    for (uint32_t s = 16; s <= 128; s += 16) g_class_size[c++] = s;
    for (uint32_t base = 128; base < kMaxSmall; base *= 2)
        for (int k = 1; k <= 4; k++) g_class_size[c++] = base + base / 4 * k;
    if (c != kClasses) die("gheap: %d classes", c);
    for (int k = 0; k < kClasses; k++) g_limit[k] = limit_for(k);
    for (size_t q = 0, k = 0; q <= kMaxSmall / 16; q++) {
        while (g_class_size[k] < q * 16) k++;
        g_class_of[q] = (uint8_t)k;
    }
}
struct Init { Init() { init_classes(); } } g_init;

// A free chunk, 0 if there is none to get. The caller holds its class's lock, and a fork takes all of those, so none sees this one held.
// 16 at a time, side by side: reserved one by one there is a hole behind each, so that each had a mapping and a page table to itself,
// 4 KB in most for one to four pages.
u64 new_chunk() {
    static std::mutex mu;
    static u64 next = 0, end = 0;
    std::lock_guard l(mu);
    for (u64 n : {16, 1}) {
        if (next != end) break;
        next = reserve_aligned(n * kChunk, 2 * kChunk - 1, PROT_READ | PROT_WRITE);
        end = next ? next + n * kChunk : 0;
    }
    if (!next) return 0;
    next += kChunk;
    return next - kChunk;
}

FreeBlock *refill(int c, uint32_t want, uint32_t *got) {
    Global &g = g_global[c];
    std::lock_guard l(g.mu);
    FreeBlock *head = nullptr; uint32_t n = 0;
    if (!g.batches.empty()) {  // (one that is smaller will do)
        Batch &b = g.batches.back();
        head = b.head; n = b.n;
        if (n > 2 * want) {  // its first blocks; the others stay one
            FreeBlock *last = head;
            for (uint32_t i = 1; i < want; i++) last = last->next;
            b = {last->next, b.n - want};
            last->next = nullptr; n = want;
        } else {
            for (; n > want; n--) { FreeBlock *over = head; head = over->next; over->next = g.free; g.free = over; }
            g.batches.pop_back();
        }
        g.nfree -= n;
        *got = n;
        return head;
    }
    while (n < want && g.free) { FreeBlock *b = g.free; g.free = b->next; b->next = head; head = b; n++; g.nfree--; }
    while (n < want && !g.released.empty()) {
        auto *b = (FreeBlock *)g.released.back(); g.released.pop_back();
        g_released_bytes -= g_class_size[c];
        b->next = head; head = b; n++;
    }
    u64 sz = g_class_size[c];
    while (n < want) {
        if (g.carve + sz > g.carve_end) {
            const u64 a = new_chunk();
            if (!a) {
                logf("gheap: no chunk for class %d (reserve %#lx, errno %d)", c, (unsigned long)a, errno);
                break;
            }
            g_chunk_class[(a - kLo) / kChunk] = (uint8_t)(c + 1);
            g.carve = a; g.carve_end = a + kChunk; g.chunks++;
            start_scavenger();
        }
        auto *b = (FreeBlock *)g.carve; g.carve += sz;
        b->next = head; head = b; n++;
    }
    *got = n;
    return head;
}
void flush(int c, uint32_t keep) {
    Cache &tc = t_cache;
    FreeBlock *list = nullptr; uint32_t n = 0;
    while (tc.count[c] > keep) { FreeBlock *b = tc.head[c]; tc.head[c] = b->next; b->next = list; list = b; tc.count[c]--; n++; }
    if (!list) return;
    Global &g = g_global[c];
    std::lock_guard l(g.mu);
    g.batches.push_back({list, n}); g.nfree += n;
}
Cache::~Cache() {
    for (int c = 0; c < kClasses; c++) flush(c, 0);
    std::lock_guard l(g_caches_mu);
    *prev = next;
    if (next) next->prev = prev;
}

// Gives back the pages of class c's global free blocks that lie wholly inside runs of adjacent free blocks. Blocks whose pages went
// before count as free neighbours, and so does what was never carved and what is left at a chunk's end: a run that ended there kept
// the page in between, 7 MB in a phone at rest.
// `all`: however little was freed since the last time.
void scavenge(int c, bool all = false) {
    Global &g = g_global[c];
    const u64 sz = g_class_size[c];
    std::lock_guard l(g.mu);
    if (g.nfree * sz < 4096 || (!all && g.nfree < g.scavenged_at + g.scavenged_at / 4)) return;
    constexpr u64 kBefore = 1;  // (blocks are 16-byte aligned) given back before
    std::vector<u64> v; v.reserve(g.nfree + g.released.size());
    for (FreeBlock *b = g.free; b; b = b->next) v.push_back((u64)b);
    for (const Batch &batch : g.batches) for (FreeBlock *b = batch.head; b; b = b->next) v.push_back((u64)b);
    std::vector<Batch>().swap(g.batches);
    std::sort(v.begin(), v.end());
    const auto before = (ptrdiff_t)v.size();
    for (u64 a : g.released) v.push_back(a | kBefore);  // (in order already: made here, and refill takes them from the end)
    std::inplace_merge(v.begin(), v.begin() + before, v.end());
    g.released.clear();
    FreeBlock *keep = nullptr; u64 nkeep = 0;
    auto put = [&](u64 a) { auto *b = (FreeBlock *)a; b->next = keep; keep = b; nkeep++; };
    for (size_t i = 0; i < v.size();) {
        size_t j = i + 1;
        bool more = !(v[i] & kBefore);
        for (; j < v.size() && (v[j] & ~kBefore) == (v[j - 1] & ~kBefore) + sz && (v[j] & ~(kChunk - 1)) == (v[i] & ~(kChunk - 1)); j++) more |= !(v[j] & kBefore);
        const u64 s = v[i] & ~kBefore, last = (v[j - 1] & ~kBefore) + sz, end = (s & ~(kChunk - 1)) + kChunk;
        const u64 e = last == g.carve || last + sz > end ? (last + 0xfff) & ~0xfffull : last, ps = (s + 0xfff) & ~0xfffull, pe = e & ~0xfffull;
        if (more && pe > ps) madvise((void *)ps, pe - ps, MADV_DONTNEED);
        for (; i < j; i++) {
            const u64 a = v[i] & ~kBefore;
            if (v[i] & kBefore) g.released.push_back(a);
            else if (pe > ps && a + sz > ps && a < pe) { g.released.push_back(a); g_released_bytes += sz; }
            else put(a);  // its header page stays: rewrite the list link below
        }
    }
    // put() relinked in reverse address order: magic words are untouched, the links are rewritten
    g.free = keep; g.nfree = nkeep; g.scavenged_at = nkeep;
}
void start_scavenger() {
    static std::once_flag once;
    std::call_once(once, [] {
        if (const char *e = getenv("X86SIM_A64_GHEAP_SCAVENGE"); e && *e == '0') return;
        every(5, [] { for (int c = 0; c < kClasses; c++) scavenge(c); });
    });
}

// Zero on free (Speed 13) without keeping pages resident (RAM 15): the whole pages past the header are dropped
// (zero-fill on the next touch), the partial pages at both ends memset. The header page is always memset: the free
// marker and list link are written right after.
inline void zero_block(u64 p, u64 sz) {
    const u64 ps = (p + sizeof(FreeBlock) + 0xfff) & ~0xfffull, pe = (p + sz) & ~0xfffull;
    if (!g_release_min || pe < ps + g_release_min || madvise((void *)ps, pe - ps, MADV_DONTNEED)) {
        memset((void *)p, 0, sz);
        return;
    }
    memset((void *)p, 0, ps - p);
    if (p + sz > pe) memset((void *)pe, 0, p + sz - pe);
}

inline int class_of_ptr(u64 p) {
    if (p < kLo || p >= kHi) return -1;
    return (int)g_chunk_class[(p - kLo) / kChunk] - 1;
}

void *small_alloc(int c) {
    Cache &tc = t_cache;
    FreeBlock *b = tc.head[c];
    if (__builtin_expect(!b, 0)) {
        uint32_t got;
        // Speed 10: the batch starts at one block and doubles per refill up to about 16 KB (it was always ~16 KB:
        // a thread that used a class once kept the rest touched and idle, up to 64 KB for the 32 KB class)
        // ... and half the limit, no more: with the half that a flush leaves, a burst that fits comes back without another flush
        const uint32_t full = std::max(1u, tc.own_limit[c] / 2), want = std::min<uint32_t>(full, 1u << tc.fills[c]);
        if (want < full) tc.fills[c]++;
        b = refill(c, want, &got);
        if (!b) return nullptr;
        tc.head[c] = b; tc.count[c] = got;
    }
    tc.head[c] = b->next; tc.count[c]--;
    b->next = nullptr; b->magic = 0;
    return b;
}
void *large_alloc(size_t size, size_t align) {
    u64 len = (size + 0x3fff) & ~0x3fffull;
    u64 a = reserve_aligned(len, align > 0x4000 ? align - 1 : 0, PROT_READ | PROT_WRITE);
    if (!a) {
        logf("gheap: large allocation of %zu bytes (align %zu) failed (reserve %#lx, errno %d)", size, align, (unsigned long)a, errno);
        return nullptr;
    }
    std::lock_guard l(g_large_mu);
    g_large[a] = len; g_large_bytes += len;
    return (void *)a;
}

}  // namespace

void gheap_set_native(void (*nfree)(void *), size_t (*nsize)(const void *)) { d.free = nfree; d.size = nsize; }

void *gheap_thread_cache() { return &t_cache; }
void gheap_trim() { for (int c = 0; c < kClasses; c++) scavenge(c, true); }
bool gheap_zeroes() { return g_zero; }
void gheap_set_default_zone(u64 z) { g_default_zone = z; }

size_t gh_size(const void *p) {
    int c = class_of_ptr((u64)p);
    if (c >= 0) return g_class_size[c];
    if ((u64)p >= kLo && (u64)p < kHi) {
        std::lock_guard l(g_large_mu);
        auto it = g_large.find((u64)p);
        if (it != g_large.end()) return it->second;
        return 0;
    }
    return p && d.size ? d.size(p) : 0;
}

void *gh_memalign(size_t align, size_t size) {
    if (!size) size = 1;
    if (align <= 16) {
        if (size <= kMaxSmall) return small_alloc(g_class_of[(size + 15) >> 4]);
        return large_alloc(size, 0);
    }
    if (align <= 4096 && size <= kMaxSmall) {
        size_t s = size > align ? size : align;
        size_t p2 = 1; while (p2 < s) p2 <<= 1;
        if (p2 <= kMaxSmall) return small_alloc(g_class_of[p2 >> 4]);
    }
    return large_alloc(size, align);
}
void *gh_malloc(size_t size) {
    if (__builtin_expect(size <= kMaxSmall, 1)) return small_alloc(g_class_of[(size + 15) >> 4]);
    return large_alloc(size, 0);
}
void *gh_calloc(size_t n, size_t s) {
    size_t t;
    if (__builtin_mul_overflow(n, s, &t)) return nullptr;
    void *p = gh_malloc(t);
    // small blocks are zero already (zero on free); large ones are fresh anonymous mappings (large_alloc)
    if (p && !g_zero && t <= kMaxSmall) memset(p, 0, t);
    return p;
}
// Whether the small block p (class c), whose second word is the free marker, is a free block: its body is zero
// (zero on free). Without zero on free (X86SIM_A64_GHEAP_ZERO=0) there is no telling, and the marker decides.
static bool marked_free(const void *p, int c) {
    if (!g_zero) return true;
    const u64 *w = (const u64 *)p;
    for (uint32_t k = 2; k < g_class_size[c] / 8; k++)
        if (w[k]) return false;
    return true;
}
void gh_free(void *p) {
    if (!p) return;
    int c = class_of_ptr((u64)p);
    if (__builtin_expect(c >= 0, 1)) {
        Cache &tc = t_cache;
        auto *b = (FreeBlock *)p;
        if (__builtin_expect(b->magic == kFreeMagic, 0) && marked_free(p, c)) {
            static std::atomic<int> reported{0};
            if (reported++ < 20) {
                logf("gheap: double free of %p (class size %u)", p, g_class_size[c]);
                if (GuestThread *t = GuestThread::current()) guest_backtrace(*t);
            }
            return;
        }
        if (g_zero) zero_block((u64)p, g_class_size[c]);
        b->magic = kFreeMagic;
        b->next = tc.head[c]; tc.head[c] = b;
        if (++tc.count[c] > tc.own_limit[c]) {
            if (tc.own_limit[c] < g_limit[c] && ++tc.flushes[c] == kGrowAfter) {
                tc.own_limit[c] = std::min(std::max(1u, 2 * tc.own_limit[c]), g_limit[c]);
                tc.flushes[c] = 0;
            }
            flush(c, tc.own_limit[c] / 2);
        }
        return;
    }
    if ((u64)p >= kLo && (u64)p < kHi) {
        u64 len = 0;
        {
            std::lock_guard l(g_large_mu);
            auto it = g_large.find((u64)p);
            if (it != g_large.end()) { len = it->second; g_large.erase(it); g_large_bytes -= len; }
        }
        if (len) munmap(p, len);
        else logf("gheap: free(%p): not a heap block (ignored)", p);
        return;
    }
    if (d.size && d.size(p)) { d.free(p); return; }
    static int warned;
    if (!warned++) logf("gheap: free(%p): not a heap block (ignored)", p);
}
void *gh_realloc(void *p, size_t size) {
    if (!p) return gh_malloc(size);
    size_t old = gh_size(p);
    if (old >= size && (old <= kMaxSmall || size > kMaxSmall) && size + 4096 > old / 2) return p;
    void *q = gh_malloc(size);
    if (!q) return nullptr;
    memcpy(q, p, old < size ? old : size);
    gh_free(p);
    return q;
}
// memlog line: small chunks carved / blocks on the global free lists (thread caches not counted) / large blocks, MB
// x86Sim (2026-11-13): fork() safety. libSystem's fork() calls _malloc_fork_prepare / _parent / _child around the
// syscall (malloc.cpp maps them here). These locks were not held across it: a fork while another thread was inside
// the guest heap left its lock held in the child, whose next malloc waited forever (tests/arm64/forkstress.c: 3 of 200
// forks hung in an app). Every heap lock is taken in one order before the fork and released on both sides after.
void gheap_fork_lock() {
    g_caches_mu.lock();
    for (int c = 0; c < kClasses; c++) g_global[c].mu.lock();
    g_large_mu.lock();
}
void gheap_fork_unlock() {
    g_large_mu.unlock();
    for (int c = kClasses - 1; c >= 0; c--) g_global[c].mu.unlock();
    g_caches_mu.unlock();
}

void gheap_stats() {
    u64 chunks = 0, freeb = 0; std::string top;
    std::vector<std::pair<u64, int>> v;
    for (int c = 0; c < kClasses; c++) {
        std::lock_guard l(g_global[c].mu);
        chunks += g_global[c].chunks; freeb += g_global[c].nfree * g_class_size[c];
        if (g_global[c].chunks) v.push_back({g_global[c].chunks, c});
    }
    std::sort(v.rbegin(), v.rend());
    for (size_t k = 0; k < v.size() && k < 8; k++) {
        const Global &g = g_global[v[k].second];
        char b[64]; snprintf(b, sizeof b, " %u:%lu/%.1f", g_class_size[v[k].second], (unsigned long)g.chunks, g.nfree * g_class_size[v[k].second] / 1048576.0);
        top += b;
    }
    u64 lb, ln, cached = 0; int nc = 0;
    { std::lock_guard l(g_large_mu); lb = g_large_bytes; ln = g_large.size(); }
    {
        std::lock_guard l(g_caches_mu);
        for (Cache *k = g_caches; k; k = k->next, nc++)
            for (int c = 0; c < kClasses; c++) cached += (u64)k->count[c] * g_class_size[c];
    }
    logf("memlog: gheap small %lu MB carved, %.1f MB on free lists (%.1f MB released), %.1f MB in %d thread caches; "
         "large %.1f MB in %lu; classes size:MB/freeMB%s", (unsigned long)chunks, freeb / 1048576.0,
         g_released_bytes.load() / 1048576.0, cached / 1048576.0, nc, lb / 1048576.0, (unsigned long)ln, top.c_str());
}
size_t gh_good_size(size_t size) {
    if (size <= kMaxSmall) return g_class_size[g_class_of[(size + 15) >> 4]];
    return (size + 0x3fff) & ~0x3fffull;
}

}  // namespace a64
