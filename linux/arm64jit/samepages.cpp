// libarm64jit: the pages that are the same in every process of a runtime's phones once it is set up, as one copy.
//
// No process has address space randomization, so each loads Darling's loader and libraries, libarm64jit and the C library
// at the same addresses, and binds and initializes them to the same bytes: about 0.5 MB in each. The first process
// writes those pages to a file beside the runtime's translation image (<JIT cache>/same), which all its phones use; each maps it over
// its own where the bytes are equal. Mapped private, a page that is written later becomes the process's own again. The launcher empties
// the folder when a phone starts and no other one runs (core aot.rs drop_same_pages).
// So is what they and we keep in memory without a name: Darling's tables, the commpages, our entry points (boundary.cpp).
// A second pass before the program's main does the same with the pages that are read-only by then: dyld_sim has fixed up the shared
// cache's constants, which is the same work in every process again. And with the cache's code that we changed (malloc.cpp, objc.cpp),
// its data and dyld_sim's records of the libraries (dyldsim.cpp), if no other thread of the guest's runs that could write them. And,
// if none of ours runs either, with the libraries' data again: much of it was written since, with the same in every process.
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
#include <unordered_map>
#include <vector>

namespace a64 {
namespace {
constexpr u64 kPage = 4096;
struct Mapping { u64 a, b; int prot; bool unnamed = false; };  // unnamed: no file behind it
struct Header { char magic[8]; u64 pages; };  // then the pages' addresses, ascending, a hash of each, and from the next page on their bytes
constexpr char kMagic[8] = {'A', '6', '4', 'S', 'A', 'M', 'E', '2'};
u64 data_at(u64 pages) { return (sizeof(Header) + pages * 16 + kPage - 1) & ~(kPage - 1); }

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
// loader and translator, and where (every page is compared, so this need not tell more).
// `constants`: what is read-only, and the shared cache's code; with `cache_data` its writable pages too, with `all_data` every library's.
// Without `constants` memory without a name too. That is only right before there is a translator: it and the guest's heap count on
// zeros where they gave pages back (MADV_DONTNEED), and would find the file's bytes there.
std::vector<Mapping> library_data(u64 *key, bool constants, bool cache_data = false, bool all_data = false) {
    std::vector<Mapping> v;
    FILE *f = fopen("/proc/self/maps", "re");
    if (!f) return v;
    char l[4600];
    // what changes under our hands: this stack, and the thread's own block, which the kernel writes too (rseq)
    const u64 stack = (u64)__builtin_frame_address(0), thread = (u64)__builtin_thread_pointer();
    const auto holds = [](u64 a, u64 b, u64 x) { return a <= x && x < b; };
    *key = 0xcbf29ce484222325ull;
    std::string last;
    u64 size = 0;
    while (fgets(l, sizeof l, f)) {
        unsigned long a, b, off, ino;
        char r[5];
        int path = 0;
        if (sscanf(l, "%lx-%lx %4s %lx %*x:%*x %lu %n", &a, &b, r, &off, &ino, &path) < 5) continue;
        l[strcspn(l, "\n")] = 0;
        const char *name = l + path;
        const char *loader = path ? strstr(name, "/usr/lib/dyld") : nullptr;
        if (loader && loader[13]) loader = nullptr;
        if (loader || (path && strstr(name, "/libarm64jit.so")))
            for (u64 x : {(u64)a, (u64)ino}) *key = (*key ^ x) * 0x100000001b3ull;
        const bool file = ino && path && name[0] == '/' && strncmp(name, "/dev/", 5) && strncmp(name, "/memfd:", 7) && !strstr(name, ".aot.");
        if (file) {  // (a page past the file's end is a bus error; the path may be another file's by now: its length says nothing)
            struct stat st;
            if (last != name) size = stat(name, &st) == 0 && st.st_ino == ino ? (u64)st.st_size : 0, last = name;
            b = std::min<u64>(b, a + (size > off ? (size - off + kPage - 1) & ~(kPage - 1) : 0));
        }
        const bool write = r[1] == 'w', code = r[2] == 'x', cache = file && strstr(name, "dyld_sim_shared_cache");
        const bool unnamed = !constants && !ino && (!path || !name[0]) && b - a < (32u << 20) && !holds(a, b, stack) && !holds(a, b, thread);
        if ((!file && !unnamed) || r[0] != 'r' || r[3] != 'p' || (code && !(constants && cache))) continue;
        if ((!code && b - a > (constants ? 256u : 64u) << 20) || (constants && write && !all_data && !(cache && cache_data))) continue;
        v.push_back({a, b, PROT_READ | (write ? PROT_WRITE : 0) | (code ? PROT_EXEC : 0), unnamed});
    }
    fclose(f);
    return v;
}

// The mappings that the kernel empties at a fork, or when it needs memory: there the C library keeps the state of its random numbers
// (getrandom). With a file's pages in their place it would stay, and a parent and its child draw the same numbers. nullopt: no telling
std::optional<std::vector<Mapping>> wiped_memory() {
    FILE *f = fopen("/proc/self/smaps", "re");
    if (!f) return std::nullopt;
    std::vector<Mapping> v;
    char l[4600], r[5];
    unsigned long a = 0, b = 0, x, y;
    while (fgets(l, sizeof l, f)) {
        if (sscanf(l, "%lx-%lx %4s", &x, &y, r) == 3) a = x, b = y;
        else if (!strncmp(l, "VmFlags:", 8) && (strstr(l, " wf") || strstr(l, " dp"))) v.push_back({a, b, 0});
    }
    fclose(f);
    return v;
}

// Calls f(mapping, page, its entry in the page map, whether it is empty) for the pages of these mappings that are not a file's (any more)
template <class F>
void each_own_page(const std::vector<Mapping> &v, F f) {
    const int pm = open("/proc/self/pagemap", O_RDONLY | O_CLOEXEC);
    if (pm < 0) return;
    static const char zero[kPage] = {};
    std::vector<u64> e;
    for (const Mapping &m : v) {
        e.resize((m.b - m.a) / kPage);
        const ssize_t n = (ssize_t)(e.size() * 8);
        if (pread(pm, e.data(), n, (off_t)(m.a / kPage * 8)) != n) continue;
        for (size_t i = 0; i < e.size(); i++)
            if ((e[i] >> 63) && !(e[i] >> 61 & 1)) f(m, m.a + i * kPage, e[i], !memcmp((void *)(m.a + i * kPage), zero, kPage));
    }
    close(pm);
}

// What goes into a file: the own pages of these mappings that are not empty
std::vector<u64> own_pages(const std::vector<Mapping> &v) {
    std::vector<u64> out;
    const auto wiped = wiped_memory();
    if (!wiped) return out;
    each_own_page(v, [&](const Mapping &, u64 page, u64, bool empty) { if (!empty) out.push_back(page); });
    std::sort(out.begin(), out.end());  // (the setup's memory is among the files' mappings too, once it is shared)
    out.erase(std::unique(out.begin(), out.end()), out.end());
    std::erase_if(out, [&](u64 p) { return std::any_of(wiped->begin(), wiped->end(), [p](const Mapping &m) { return m.a <= p && p < m.b; }); });
    return out;
}

// Gives back the pages without a name that only hold zeros: the start of the libraries wrote those to their tables and malloc's, 40 KB in
// each process. Bit 56: this process's alone. The kernel's shared zero page does not have it, and costs nothing.
void drop_empty_pages(const std::vector<Mapping> &v) {
    each_own_page(v, [](const Mapping &m, u64 page, u64 entry, bool empty) {
        if (m.unnamed && empty && (entry >> 56 & 1)) madvise((void *)page, kPage, MADV_DONTNEED);
    });
}

// A new file at `path`, whole from the moment it is there. `write`: fills it, false if that failed.
template <class F>
void publish(const std::string &path, F write) {
    const std::string tmp = unique_tmp_path(path);
    const int fd = open(tmp.c_str(), O_RDWR | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
    if (fd < 0) return;
    const bool ok = write(fd);
    close(fd);
    if (ok) (void)!link(tmp.c_str(), path.c_str());  // (another process may have been first)
    unlink(tmp.c_str());
}

// Tells most pages apart without a look at the file's: the bytes are compared all the same before one is mapped
u64 page_hash(const void *page) {
    const auto *w = (const u64 *)page;
    u64 h[4] = {1, 2, 3, 4};
    for (size_t i = 0; i < kPage / 8; i += 4)
        for (int k = 0; k < 4; k++) h[k] = (h[k] ^ w[i + k]) * 0x9E3779B97F4A7C15ull, h[k] ^= h[k] >> 32;
    return h[0] ^ h[1] * 3 ^ h[2] * 5 ^ h[3] * 7;
}

bool write_pages(int fd, const std::vector<u64> &pages) {
    const u64 at = data_at(pages.size());
    Header h{};
    memcpy(h.magic, kMagic, sizeof h.magic);
    h.pages = pages.size();
    std::vector<u64> head(pages), bytes(kPage / 8);
    head.resize(2 * pages.size());
    bool ok = true;
    // (each page is copied first: its hash has to be that of the bytes in the file)
    for (size_t i = 0; ok && i < pages.size(); i++) {
        memcpy(bytes.data(), (void *)pages[i], kPage);
        head[pages.size() + i] = page_hash(bytes.data());
        ok = pwrite(fd, bytes.data(), kPage, (off_t)(at + i * kPage)) == (ssize_t)kPage;
    }
    return ok && pwrite(fd, &h, sizeof h, 0) == (ssize_t)sizeof h && pwrite(fd, head.data(), head.size() * 8, sizeof h) == (ssize_t)(head.size() * 8);
}

// A page of ours that is in some file. done: it has its copy. hash: 0 until it was not equal once (most pages of the first file are equal)
struct Own { u64 hash; bool done; };

// Maps the file's pages over those of `maps` (ascending) that are equal
void map_equal_pages(int fd, const std::vector<Mapping> &maps, std::unordered_map<u64, Own> &own) {
    struct stat st;
    const size_t size = fstat(fd, &st) == 0 ? (size_t)st.st_size : 0;
    Header h;
    if (size <= kPage || pread(fd, &h, sizeof h, 0) != (ssize_t)sizeof h || memcmp(h.magic, kMagic, sizeof h.magic) || h.pages >= (1u << 20) || data_at(h.pages) + h.pages * kPage != size) return;
    std::vector<u64> head(2 * h.pages);
    if (pread(fd, head.data(), head.size() * 8, sizeof h) != (ssize_t)(head.size() * 8)) return;
    const u64 *at = head.data(), *hash = at + h.pages, data = data_at(h.pages);
    struct Run { u64 i, n; int prot; };
    std::vector<Run> runs;  // pages that are neighbours in the file, in one mapping here, and look equal
    size_t m = 0;
    for (u64 i = 0; i < h.pages; i++) {
        while (m < maps.size() && maps[m].b <= at[i]) m++;
        if (m == maps.size()) break;
        if (at[i] < maps[m].a || at[i] % kPage) continue;
        const auto [o, fresh] = own.try_emplace(at[i], Own{0, false});
        if (o->second.done) continue;
        if (!fresh) {
            if (!o->second.hash) o->second.hash = page_hash((void *)at[i]);
            if (o->second.hash != hash[i]) continue;
        }
        if (!runs.empty() && runs.back().i + runs.back().n == i && at[i] == at[i - 1] + kPage && at[runs.back().i] >= maps[m].a) runs.back().n++;
        else runs.push_back({i, 1, maps[m].prot});
    }
    if (runs.empty()) return;
    auto *file = (const uint8_t *)mmap(nullptr, size, PROT_READ, MAP_PRIVATE, fd, 0);
    if (file == MAP_FAILED) return;
    // From here on nothing may allocate: malloc's state lies in a page that may be one of those compared
    for (const Run &r : runs)
        for (u64 i = r.i; i < r.i + r.n;) {
            u64 n = 0;
            while (i + n < r.i + r.n && !memcmp((void *)at[i + n], file + data + (i + n) * kPage, kPage)) n++;
            if (n && mmap((void *)at[i], n * kPage, r.prot, MAP_PRIVATE | MAP_FIXED, fd, (off_t)(data + i * kPage)) != MAP_FAILED)
                for (u64 k = 0; k < n; k++) own.find(at[i + k])->second.done = true;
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

// The folder of the files. None ("") with address space randomization, as the image builders have it: nothing would be equal to what such a
// process writes. And none if the folder is a link, or not this user's alone.
const std::string &shared_dir() {
    static const std::string dir = [] {
        const char *e = getenv("X86SIM_A64_SAME_PAGES");
        if ((e && atoi(e) == 0) || !(personality(0xffffffff) & ADDR_NO_RANDOMIZE)) return std::string();
        const std::string d = jitcache_dir() + "/same";
        struct stat st;
        mkdir(d.c_str(), 0700);
        return lstat(d.c_str(), &st) == 0 && S_ISDIR(st.st_mode) && st.st_uid == geteuid() && !(st.st_mode & 022) ? d + "/" : std::string();
    }();
    return dir;
}
}  // namespace

bool shares_files() { return !shared_dir().empty(); }

int open_shared(const std::string &name) { return shares_files() ? open((shared_dir() + name).c_str(), O_RDONLY | O_CLOEXEC) : -1; }

void publish_shared(const std::string &name, const void *bytes, size_t size) {
    if (shares_files()) publish(shared_dir() + name, [&](int fd) { return pwrite(fd, bytes, size, 0) == (ssize_t)size; });
}

int shared_file(const std::string &name, const std::vector<uint8_t> &bytes) {
    if (!shares_files()) return -1;
    // launchd_sim and a few processes that load something more have other addresses in it: room for some versions, and an end to them
    for (int k = 0; k < 8; k++) {
        const std::string file = name + "." + std::to_string(k);
        int fd = open_shared(file);
        if (fd < 0) {
            publish_shared(file, bytes.data(), bytes.size());
            if ((fd = open_shared(file)) < 0) return -1;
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
    if (shared_dir().empty() || (!constants && !alone)) return;
    std::unique_lock l(g_cache_prot_mu, std::defer_lock);  // a guest's changes of protection hold it shared
    std::unique_lock text(g_text_patch_mu, std::defer_lock);
    if (constants) std::lock(l, text);
    u64 key;
    std::vector<Mapping> maps = library_data(&key, constants, alone, quiet);
    // Before the first page is shared, never after: where a file is mapped by then, a page given back comes back with the file's bytes
    if (!constants && quiet) drop_empty_pages(maps);
    const auto records = constants ? dyld_records() : std::pair<u64, u64>{};  // (also if they are not shared here: the first process writes their table)
    if (constants && alone) {  // what was added since
        if (records.first) maps.push_back({records.first, records.second, PROT_READ | PROT_WRITE});
        maps.push_back({(u64)&fixed_data(), (u64)&fixed_data() + kPage, PROT_READ | PROT_WRITE});
        for (const auto &[a, b] : setup_memory()) maps.push_back({a & ~(kPage - 1), (b + kPage - 1) & ~(kPage - 1), PROT_READ | PROT_WRITE});
        std::sort(maps.begin(), maps.end(), [](const Mapping &x, const Mapping &y) { return x.a < y.a; });
    }
    char hex[20];
    snprintf(hex, sizeof hex, "%016lx%s", (unsigned long)key, constants ? "c" : "");
    // The first process may be one with other libraries than most. So what a file did not have goes into a next one. With three, the
    // early small services used them up: most pages with the keys of thread variables were the same in all and in no file
    std::unordered_map<u64, Own> own;
    for (int k = 0; k < 8; k++) {
        const std::string path = shared_dir() + "pages." + hex + "." + std::to_string(k);
        int fd = open(path.c_str(), O_RDONLY | O_CLOEXEC);
        if (fd < 0) {
            const std::vector<u64> pages = own_pages(maps);
            if (pages.size() < 16) return;
            publish(path, [&](int f) { return write_pages(f, pages); });
            if ((fd = open(path.c_str(), O_RDONLY | O_CLOEXEC)) < 0) return;
        }
        map_equal_pages(fd, maps, own);  // (the one that wrote it too)
        close(fd);
    }
}
}  // namespace a64
