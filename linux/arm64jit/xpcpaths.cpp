// libarm64jit: a process tells launchd only of the system's frameworks that have XPC services.
//
// libxpc sends launchd_sim the path of every library a process has, so that it finds the XPC services inside them. On a device Apple's own
// frameworks wait in a list until the process asks for a service; libxpc knows them by "/System/Library/Frameworks/" at the path's
// start, and in a simulator the runtime's folder stands before it. So all went at once: 326 paths from a small service, 15,500 in the
// launchd_sim of a phone at rest, 5 MB. Nine in ten are of frameworks without a service (180 of iOS 27.2's have one).
// libxpc leaves out what lies in /usr/lib; that comparison is ours now and leaves those frameworks out too. An app's own frameworks and
// any other path go to launchd as before. It is the "bl strncmp" in libxpc's _xpc_dyld_image_callback, read as "svc #kXpcPathSvc"
// (iOS, tvOS, watchOS and visionOS 27; 26.5 has other code there and sends all).
#include "a64.h"
#include <algorithm>
#include <cstring>
#include <dirent.h>
#include <sys/stat.h>
#include <unistd.h>

namespace a64 {
namespace {
// mov x1, x24 ("/usr/lib"); mov w2, #8; bl strncmp; cbz w0, skip; mov x0, x27; mov x1, x25 ("/usr/local/lib"); mov w2, #14
constexpr u32 kBefore[] = {0xaa1b03e0u, 0xaa1803e1u, 0x52800102u}, kAfter[] = {0x340004c0u, 0xaa1b03e0u, 0xaa1903e1u, 0x528001c2u};
std::string table_name() { return "xpc-frameworks.1." + cache_uuid(); }  // (another number with every change of what is in it)

u64 name_hash(std::string_view s) {
    u64 h = 0xcbf29ce484222325ull;
    for (const char c : s) h = (h ^ (uint8_t)c) * 0x100000001b3ull;
    return h;
}

// The runtime's folder as the guest sees it, with "/System/Library/" behind it
const std::string &library_dir() {
    static const std::string dir = g_dyld_path.substr(0, g_dyld_path.size() - strlen("/usr/lib/dyld_sim")) + "/System/Library/";
    return dir;
}

// The hashes of the system's frameworks with XPC services ("PrivateFrameworks/X.framework"), ascending; empty: not known. The first
// process looks them up in the runtime (4,000 folders), for all its phones
const std::vector<u64> &service_frameworks() {
    static const std::vector<u64> table = [] {
        std::vector<u64> t;
        if (const int fd = open_shared(table_name()); fd >= 0) {
            struct stat st;
            if (fstat(fd, &st) == 0) t.resize(st.st_size / 8);
            if (pread(fd, t.data(), t.size() * 8, 0) != (ssize_t)(t.size() * 8) || !std::is_sorted(t.begin(), t.end())) t.clear();
            close(fd);
            return t;
        }
        const char *dir = library_dir().c_str();
        if (!strncmp(dir, "/Volumes/SystemRoot/", 20)) dir += 19;  // (as Linux names it)
        for (const std::string top : {"Frameworks/", "PrivateFrameworks/"}) {
            DIR *d = opendir((dir + top).c_str());
            if (!d) return std::vector<u64>{};
            while (const dirent *e = readdir(d))
                if (access((dir + top + e->d_name + "/XPCServices").c_str(), F_OK) == 0) t.push_back(name_hash(top + e->d_name));
            closedir(d);
        }
        std::sort(t.begin(), t.end());
        publish_shared(table_name(), t.data(), t.size() * 8);
        return t;
    }();
    return table;
}

// A library of one of the system's frameworks (…/X.framework/X) without XPC services
bool without_services(const char *path) {
    const std::string &lib = library_dir();
    if (!shares_files() || strncmp(path, lib.c_str(), lib.size())) return false;
    const std::string_view rest = path + lib.size();
    if (!rest.starts_with("Frameworks/") && !rest.starts_with("PrivateFrameworks/")) return false;
    // one in a deeper folder is sent
    const size_t name = rest.find('/') + 1, end = rest.find('/', name);
    if (end == rest.npos || !rest.substr(name, end - name).ends_with(".framework") || rest.find('/', end + 1) != rest.npos) return false;
    const auto &t = service_frameworks();
    return !t.empty() && !std::binary_search(t.begin(), t.end(), name_hash(rest.substr(0, end)));
}
}  // namespace

std::optional<u32> xpc_read_code(u64 a) {
    if (!in_cache_text(a - sizeof kBefore, sizeof kBefore + 4 + sizeof kAfter)) return std::nullopt;
    const auto *q = (const u32 *)a;
    if (q[0] >> 26 != 0x25 || memcmp(q - 3, kBefore, sizeof kBefore) || memcmp(q + 1, kAfter, sizeof kAfter)) return std::nullopt;
    return 0xd4000001u | (kXpcPathSvc << 5);
}

void xpc_path_step(GuestThread &t) {
    const char *path = (const char *)t.x(0);
    t.set_x(0, strncmp(path, "/usr/lib", 8) && !without_services(path));
}
}  // namespace a64
