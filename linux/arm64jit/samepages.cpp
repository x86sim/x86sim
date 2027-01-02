// libarm64jit: the pages that are the same in every process of a phone once it is set up, as one copy.
//
// No process has address space randomization, so each loads Darling's loader and libraries, libarm64jit and the C library
// at the same addresses, and binds and initializes them to the same bytes: about 0.5 MB in each. The first process
// writes those pages to a file in the phone's prefix (/private/var/run/x86sim-same-pages.*); each maps it over its own where the
// bytes are equal. Mapped private, a page that is written later becomes the process's own again.
// So is what they and we keep in memory without a name: Darling's tables, the commpages, our entry points (boundary.cpp).
// A second pass before the program's main does the same with the pages that are read-only by then: dyld_sim has fixed up the shared
// cache's constants, which is the same work in every process again. And with the cache's code that we changed (malloc.cpp, objc.cpp),
// and its data, if no other thread of the guest's runs that could write it. And, if none of ours runs either, with the libraries'
// data again: much of it was written since, with the same in every process.
// shared_file does it for a file every process makes: the stub dylibs (stubdylib.cpp), 138 KB in each.
// X86SIM_A64_SAME_PAGES=0 turns it off.
#include "a64.h"
#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <dirent.h>
#include <fcntl.h>
#include <mutex>
#include <shared_mutex>
#include <string>
#include <sys/mman.h>
#include <sys/personality.h>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

namespace a64 {
namespace {
constexpr u64 kPage = 4096;
struct Mapping { u64 a, b; int prot; };
struct Header { char magic[8]; u64 pages; };  // then the pages' addresses, ascending, and from the next page on their bytes
constexpr char kMagic[8] = {'A', '6', '4', 'S', 'A', 'M', 'E', '1'};
u64 data_at(u64 pages) { return (sizeof(Header) + pages * 8 + kPage - 1) & ~(kPage - 1); }

// How many threads there are beside this one, as the kernel lists them; -1: no telling
int other_threads() {
    int n = -1;
    if (DIR *d = opendir("/proc/self/task")) {
        while (dirent *e = readdir(d)) n += e->d_name[0] != '.';
        closedir(d);
    }
    return n;
}

// The data of the process's libraries: private file mappings without code. `key`: which
// loader and translator, and where (every page is compared, so this need not tell more). `prefix`: the phone's, from the loader's path.
// `constants`: what is read-only, and the shared cache's code; with `cache_data` its writable pages too, with `all_data` every library's.
// Without `constants` memory without a name too. That is only right before there is a translator: it and the guest's heap count on
// zeros where they gave pages back (MADV_DONTNEED), and would find the file's bytes there.
std::vector<Mapping> library_data(u64 *key, std::string *prefix, bool constants, bool cache_data = false, bool all_data = false) {
    std::vector<Mapping> v;
    FILE *f = fopen("/proc/self/maps", "re");
    if (!f) return v;
    char l[4600];
    // what changes under our hands: this stack, and the thread's own block, which the kernel writes too (rseq)
    const u64 stack = (u64)__builtin_frame_address(0), thread = (u64)__builtin_thread_pointer();
    const auto holds = [](u64 a, u64 b, u64 x) { return a <= x && x < b; };
    *key = 0xcbf29ce484222325ull;
    while (fgets(l, sizeof l, f)) {
        unsigned long a, b, off, ino;
        char r[5];
        int path = 0;
        if (sscanf(l, "%lx-%lx %4s %lx %*x:%*x %lu %n", &a, &b, r, &off, &ino, &path) < 5) continue;
        l[strcspn(l, "\n")] = 0;
        const char *name = l + path;
        const char *loader = path ? strstr(name, "/usr/lib/dyld") : nullptr;
        if (loader && loader[13]) loader = nullptr;
        if (loader) prefix->assign(name, loader);
        if (loader || (path && strstr(name, "/libarm64jit.so")))
            for (u64 x : {(u64)a, (u64)ino}) *key = (*key ^ x) * 0x100000001b3ull;
        const bool file = ino && path && name[0] == '/' && strncmp(name, "/dev/", 5) && strncmp(name, "/memfd:", 7) && !strstr(name, ".aot.");
        const bool write = r[1] == 'w', code = r[2] == 'x', cache = file && strstr(name, "dyld_sim_shared_cache");
        const bool unnamed = !constants && !ino && (!path || !name[0]) && b - a < (32u << 20) && !holds(a, b, stack) && !holds(a, b, thread);
        if ((!file && !unnamed) || r[0] != 'r' || r[3] != 'p' || (code && !(constants && cache))) continue;
        if ((!code && b - a > (constants ? 256u : 64u) << 20) || (constants && write && !all_data && !(cache && cache_data))) continue;
        v.push_back({a, b, PROT_READ | (write ? PROT_WRITE : 0) | (code ? PROT_EXEC : 0)});
    }
    fclose(f);
    return v;
}

// The pages of these mappings that are the process's own (written, so no longer the file's) and not empty
std::vector<u64> own_pages(const std::vector<Mapping> &v) {
    std::vector<u64> out;
    const int pm = open("/proc/self/pagemap", O_RDONLY | O_CLOEXEC);
    if (pm < 0) return out;
    static const char zero[kPage] = {};
    std::vector<u64> e;
    for (const Mapping &m : v) {
        e.resize((m.b - m.a) / kPage);
        const ssize_t n = (ssize_t)(e.size() * 8);
        if (pread(pm, e.data(), n, (off_t)(m.a / kPage * 8)) != n) continue;
        for (size_t i = 0; i < e.size(); i++)
            if ((e[i] >> 63) && !(e[i] >> 61 & 1) && memcmp((void *)(m.a + i * kPage), zero, kPage)) out.push_back(m.a + i * kPage);
    }
    close(pm);
    std::sort(out.begin(), out.end());  // (the setup's memory is among the files' mappings too, once it is shared)
    out.erase(std::unique(out.begin(), out.end()), out.end());
    return out;
}

// A new file at `path`, whole from the moment it is there. `write`: fills it, false if that failed.
template <class F>
void publish(const std::string &path, F write) {
    const std::string tmp = path + ".tmp" + std::to_string(getpid());
    const int fd = open(tmp.c_str(), O_RDWR | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
    if (fd < 0) return;
    const bool ok = write(fd);
    close(fd);
    if (ok) (void)!link(tmp.c_str(), path.c_str());  // (another process may have been first)
    unlink(tmp.c_str());
}

bool write_pages(int fd, const std::vector<u64> &pages) {
    const u64 at = data_at(pages.size());
    Header h{};
    memcpy(h.magic, kMagic, sizeof h.magic);
    h.pages = pages.size();
    bool ok = pwrite(fd, &h, sizeof h, 0) == (ssize_t)sizeof h && pwrite(fd, pages.data(), pages.size() * 8, sizeof h) == (ssize_t)(pages.size() * 8);
    for (size_t i = 0; ok && i < pages.size(); i++) ok = pwrite(fd, (void *)pages[i], kPage, (off_t)(at + i * kPage)) == (ssize_t)kPage;
    return ok;
}

// Maps the file's pages over those of `maps` (ascending) that are equal
void map_equal_pages(int fd, const std::vector<Mapping> &maps) {
    struct stat st;
    const size_t size = fstat(fd, &st) == 0 ? (size_t)st.st_size : 0;
    auto *file = size > kPage ? (const uint8_t *)mmap(nullptr, size, PROT_READ, MAP_PRIVATE, fd, 0) : (const uint8_t *)MAP_FAILED;
    if (file == MAP_FAILED) return;
    const auto &h = *(const Header *)file;
    const u64 *at = (const u64 *)(file + sizeof h), data = data_at(h.pages);
    const bool whole = !memcmp(h.magic, kMagic, sizeof h.magic) && h.pages < (1u << 20) && data + h.pages * kPage == size;
    size_t m = 0;
    for (u64 i = 0; whole && i < h.pages;) {
        while (m < maps.size() && maps[m].b <= at[i]) m++;
        if (m == maps.size()) break;
        // a run of pages that are neighbours in the file, in one mapping here, and equal
        u64 n = 0;
        while (i + n < h.pages && at[i + n] == at[i] + n * kPage && at[i] >= maps[m].a && at[i + n] < maps[m].b &&
               !memcmp((void *)at[i + n], file + data + (i + n) * kPage, kPage))
            n++;
        if (n) mmap((void *)at[i], n * kPage, maps[m].prot, MAP_PRIVATE | MAP_FIXED, fd, (off_t)(data + i * kPage));
        i += n ? n : 1;
    }
    munmap((void *)file, size);
}

struct SignalsBlocked {
    sigset_t before;
    SignalsBlocked() {
        sigset_t all;
        sigfillset(&all);
        pthread_sigmask(SIG_SETMASK, &all, &before);
    }
    ~SignalsBlocked() { pthread_sigmask(SIG_SETMASK, &before, nullptr); }
};

bool same_pages_off() {
    const char *e = getenv("X86SIM_A64_SAME_PAGES");
    return e && atoi(e) == 0;
}

std::string run_dir(const std::string &prefix) { return prefix + "/private/var/run/"; }  // (emptied when the phone starts)
}  // namespace

int shared_file(const std::string &name, const std::vector<uint8_t> &bytes) {
    if (same_pages_off() || !(personality(0xffffffff) & ADDR_NO_RANDOMIZE)) return -1;  // (its addresses are its own)
    static const std::string prefix = [] {
        u64 key;
        std::string p;
        library_data(&key, &p, false);
        return p;
    }();
    if (prefix.empty()) return -1;
    // launchd_sim and a few processes that load something more have other addresses in it: room for some versions, and an end to them
    for (int k = 0; k < 8; k++) {
        const std::string path = run_dir(prefix) + "x86sim-" + name + "." + std::to_string(k);
        int fd = open(path.c_str(), O_RDONLY | O_CLOEXEC);
        if (fd < 0) {
            publish(path, [&](int f) { return pwrite(f, bytes.data(), bytes.size(), 0) == (ssize_t)bytes.size(); });
            if ((fd = open(path.c_str(), O_RDONLY | O_CLOEXEC)) < 0) return -1;
        }
        struct stat st;
        if (fstat(fd, &st) == 0 && (size_t)st.st_size == bytes.size()) {
            void *m = mmap(nullptr, bytes.size(), PROT_READ, MAP_PRIVATE, fd, 0);
            const bool same = m != MAP_FAILED && !memcmp(m, bytes.data(), bytes.size());
            if (m != MAP_FAILED) munmap(m, bytes.size());
            if (same) return fd;
        }
        close(fd);
    }
    return -1;
}

void share_same_pages(bool constants) {
    // A write between the comparison and the mapping would be lost. So writable pages are for a process with one thread, and its signal
    // handlers wait until the end; a read-only page or code has to be made writable first, which needs a lock.
    const SignalsBlocked blocked;
    // One of ours (native_thread) counts itself out before it has ended, and may still write to our data and the C library's: only the
    // kernel's list says that none is left. And if the count changed meanwhile, a thread of the guest's may have taken the place of ours.
    const int ours = g_native_threads, others = other_threads();
    const bool alone = others == ours && g_native_threads == ours, quiet = others == 0;
    if (same_pages_off() || (!constants && !alone)) return;
    std::unique_lock l(g_cache_prot_mu, std::defer_lock);  // a guest's changes of protection hold it shared
    std::unique_lock text(g_text_patch_mu, std::defer_lock);
    if (constants) std::lock(l, text);
    u64 key;
    std::string prefix;
    std::vector<Mapping> maps = library_data(&key, &prefix, constants, alone, quiet);
    if (prefix.empty()) return;
    if (constants && alone) {  // what was added since
        maps.push_back({(u64)&fixed_data(), (u64)&fixed_data() + kPage, PROT_READ | PROT_WRITE});
        for (const auto &[a, b] : setup_memory()) maps.push_back({a & ~(kPage - 1), (b + kPage - 1) & ~(kPage - 1), PROT_READ | PROT_WRITE});
        std::sort(maps.begin(), maps.end(), [](const Mapping &x, const Mapping &y) { return x.a < y.a; });
    }
    char hex[20];
    snprintf(hex, sizeof hex, "%016lx%s", (unsigned long)key, constants ? "c" : "");
    // The first process may be one with other libraries than most. So what a file did not have goes into a next one; some versions, and an end
    for (int k = 0; k < 3; k++) {
        const std::string path = run_dir(prefix) + "x86sim-same-pages." + hex + "." + std::to_string(k);
        int fd = open(path.c_str(), O_RDONLY | O_CLOEXEC);
        if (fd < 0) {
            const std::vector<u64> pages = own_pages(maps);
            if (pages.size() < 16) return;
            publish(path, [&](int f) { return write_pages(f, pages); });
            if ((fd = open(path.c_str(), O_RDONLY | O_CLOEXEC)) < 0) return;
        }
        map_equal_pages(fd, maps);  // (the one that wrote it too)
        close(fd);
    }
}
}  // namespace a64
