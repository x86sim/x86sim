// libarm64jit: purgeable memory. A program marks memory it can make again as volatile; the kernel may take its pages, and says so when the
// program wants the memory back (the old state is VM_PURGABLE_EMPTY). Darling keeps everything and answers "nonvolatile".
// ImageIO maps each picture it unpacks this way (mmap with VM_FLAGS_PURGABLE in the descriptor argument) and marks it volatile when nobody uses
// it any more: 22 MB on an idle home screen (the wallpaper's original beside CoreAnimation's converted copy, the widgets' pictures).
// SQLite does the same with its page cache (mach_vm_allocate), around every transaction: 10 MB on an idle home screen, 25 with a few apps.
// XNU takes volatile memory when it needs room. Here it goes after kKeep seconds, so that a picture in use is not unpacked again and again.
// Only such memory is followed, as long as nobody else can have its pages: a memory entry or a remap of one ends it (the GPU keeps
// the pages it was given). Everything else has Darling's answer.
#include "a64.h"
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <map>
#include <mutex>
#include <sys/mman.h>
#include <unistd.h>
#include <vector>

namespace a64 {
namespace {
using Clock = std::chrono::steady_clock;
constexpr std::chrono::seconds kKeep{10};
enum State { kNonvolatile = 0, kVolatile = 1, kEmpty = 2 };  // VM_PURGABLE_*
struct Region { u64 end, inode; State state; Clock::time_point since; bool shared = false; };  // inode 0: private memory. shared: not emptied (again); kept until the program was told
struct Regions {
    std::mutex mu;
    std::map<u64, Region> at;
    std::atomic<pid_t> pid = getpid();
    std::atomic<bool> any = false;  // (most processes never have such memory: nothing to look for then)
    bool forking = false;
};
Regions &regions() { static Regions &r = *new Regions; return r; }
// A child of a fork that did not go through purgeable_fork_lock (a bare system call) may have the lock held for good: nothing is followed there
bool own() { return regions().pid == getpid(); }

// Calls f(start, end, inode) for each writable mapping of shared anonymous memory in [a, b)
template <class F>
void mappings(u64 a, u64 b, F f) {
    FILE *m = fopen("/proc/self/maps", "re");
    if (!m) return;
    char l[512];
    while (fgets(l, sizeof l, m)) {
        unsigned long lo, hi, ino;
        char p[5];
        if (sscanf(l, "%lx-%lx %4s", &lo, &hi, p) != 3 || hi <= a) continue;
        if (lo >= b) break;
        if (p[1] != 'w' || p[3] != 's' || !strstr(l, "/memfd:darling-shared-anonymous") || sscanf(l, "%*x-%*x %*s %*x %*x:%*x %lu", &ino) != 1) continue;
        f(lo, hi, ino);
    }
    fclose(m);
}

std::map<u64, Region>::iterator find(Regions &r, u64 a) {
    auto i = r.at.upper_bound(a);
    return i == r.at.begin() || a >= (--i)->second.end ? r.at.end() : i;
}

void purge_old() {
    Regions &r = regions();
    std::lock_guard l(r.mu);
    std::vector<std::map<u64, Region>::iterator> due;
    for (auto i = r.at.begin(); i != r.at.end(); ++i)
        if (i->second.state == kVolatile && Clock::now() - i->second.since >= kKeep) due.push_back(i);
    if (due.empty()) return;
    std::erase_if(due, [](const auto &i) {
        Region &g = i->second;
        g.since = Clock::now();  // (one whose pages stay is looked at again later)
        if (g.inode) return false;
        // No look at the mappings: unmapped memory was forgotten, and a part that became a shared file's keeps its bytes
        madvise((void *)i->first, g.end - i->first, MADV_DONTNEED);
        g.state = kEmpty;
        return true;
    });
    if (due.empty()) return;
    size_t n = 0;  // both are in the order of their addresses: one look at the mappings for all
    mappings(due.front()->first, due.back()->second.end, [&](u64 lo, u64 hi, u64 inode) {
        while (n < due.size() && due[n]->second.end <= lo) n++;
        if (n == due.size() || hi <= due[n]->first || inode != due[n]->second.inode) return;
        Region &g = due[n]->second;
        // (told as empty as soon as anything is gone: a part may be locked)
        if (madvise((void *)lo, hi - lo, MADV_REMOVE) == 0) g.state = kEmpty;
    });
}
}  // namespace

void purgeable_mapped(u64 a, u64 len, bool shared) {
    if (!own()) return;
    Regions &r = regions();
    u64 inode = 0;
    if (shared) mappings(a, a + len, [&](u64 lo, u64, u64 ino) { if (lo == a) inode = ino; });
    std::lock_guard l(r.mu);
    if (shared && !inode) return;
    r.at[a] = {a + len, inode, kNonvolatile, {}};
    r.any = true;
}

// An emptied region is not forgotten: the program has not been told yet
void purgeable_forget(u64 a, u64 len) {
    Regions &r = regions();
    if (!r.any || !own()) return;
    std::lock_guard l(r.mu);
    for (auto i = r.at.begin(); i != r.at.end();) {
        if (i->first >= a + len || a >= i->second.end) { ++i; continue; }
        const u64 start = i->first;
        Region g = i->second;
        i = r.at.erase(i);
        if (g.state != kEmpty) continue;
        g.shared = true;
        if (a + len < g.end) r.at[a + len] = g;  // (after i, or i again: of a range below it)
        if (start < a) { g.end = a; r.at[start] = g; }
    }
}

static void mark_shared(Regions &r, u64 a, u64 len) {
    for (auto i = r.at.begin(); i != r.at.end();) {
        if (i->first >= a + len || a >= i->second.end) { ++i; continue; }
        if (i->second.state != kEmpty) { i = r.at.erase(i); continue; }
        (i++)->second.shared = true;
    }
}

void purgeable_shared(u64 a, u64 len) {
    Regions &r = regions();
    if (!r.any || !own()) return;
    std::lock_guard l(r.mu);
    mark_shared(r, a, len);
}

void purgeable_fork_lock() {
    Regions &r = regions();
    if (!own()) return;
    r.mu.lock();
    r.forking = true;
    // (private memory is each one's own after a fork: it goes on as it was)
    for (auto i = r.at.begin(); i != r.at.end();) {
        const auto [a, g] = *i++;
        if (g.inode) mark_shared(r, a, 1);
    }
}

// The child goes on with the same table: what was emptied before the fork is told to both
void purgeable_fork_unlock(bool child) {
    Regions &r = regions();
    if (!r.forking) return;
    r.forking = false;
    if (child) r.pid = getpid();
    r.mu.unlock();
}

bool purgeable_control(u64 a, int control, int *state) {
    constexpr int kSet = 0, kGet = 1, kStateMask = 3;
    if (!own() || !state || (control != kSet && control != kGet)) return false;
    Regions &r = regions();
    std::unique_lock l(r.mu);
    const auto i = find(r, a);
    if (i == r.at.end()) return false;
    Region &g = i->second;
    const State old = g.state;
    if (control == kSet) {
        const int want = *state & kStateMask;
        if (want == kNonvolatile && g.shared) { r.at.erase(i); *state = old; return true; }  // told: Darling answers from now on
        if (want == kNonvolatile) g.state = kNonvolatile;
        else if (old == kNonvolatile) {
            g.state = kVolatile;
            g.since = Clock::now();
        }
    }
    *state = old;
    l.unlock();
    static std::once_flag once;
    if (control == kSet) std::call_once(once, [] { every(5, purge_old); });
    return true;
}
}  // namespace a64
