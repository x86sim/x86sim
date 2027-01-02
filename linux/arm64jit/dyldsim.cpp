// Changes to dyld_sim (iOS 27.x), applied after it is mapped, before it runs. Every place is found by its code; one that is not found is
// logged and left alone (tests/arm64/patches.sh: a table of the runtimes).
#include "a64.h"
#include "guest_strings.h"
#include <algorithm>
#include "macho.h"
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <optional>
#include <string>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/stat.h>
#include <sys/uio.h>
#include <unistd.h>
#include <unordered_map>
#include <utility>
#include <vector>

// Bump with every change to what dyld_sim_patches() writes, dyld_scan_read_code(), objc_hfa_read_code(),
// objc_tls_read_code() (objc.cpp) or audio_read_code() (audio.cpp) answers: the launcher keys the AOT image's dyld_sim,
// libobjc and CoreAudio chunks by it (tools/launcher key.rs, discover.rs), so an update translates them again.
extern "C" __attribute__((visibility("default"), used)) const unsigned long long x86sim_a64_dyld_patches = 9;

namespace a64 {

constexpr u64 kSearchLo = 0x1000, kSearchHi = 0x40000;
// mach_o::GenericTrie::find(CString name, bool skip_underscore): export tries, and the dyld cache's path trie, which dyld
// asks about every variant of every dependency's path (~100-byte paths). Apple's compares and skips an edge's bytes one
// at a time (~10 instructions each, a call per equal byte): 12-16% of what loading an app's libraries costs here. This
// one takes 8 bytes at a time; same bounds checks, failures and results (tests/arm64/dyldfuncs.c compares them, broken
// tries too). Guest code in the zero padding at the end of __TEXT (source: dyldsim.s). X86SIM_A64_DYLD_ROUTINES=0 keeps Apple's
// (this and the three below).
static const uint32_t kTrieFind[] = {
    0xa9401404u, 0xb40011c5u, 0xd280000au, 0x12000067u, 0xd10004b1u, 0xb200c3f0u, 0x386a688bu, 0x92401969u, 0x363801cbu, 0xd28000ecu,
    0xeb11015fu, 0x54001080u, 0x9100054au, 0x386a688bu, 0x92401963u, 0x9acc2063u, 0xaa030129u, 0x363800abu, 0xf100e19fu, 0x91001d8cu,
    0x54fffec9u, 0x1400007au, 0xcb0a022cu, 0xb5000042u, 0xb5000de9u, 0xeb0c013fu, 0x54000ea8u, 0x8b09014au, 0x9100054au, 0xeb05015fu,
    0x54000e22u, 0x386a688du, 0x34000dedu, 0x9100054au, 0xeb05015fu, 0x54000d82u, 0x386a688bu, 0xaa0103eeu, 0xaa0203efu, 0x52800020u,
    0x340007cbu, 0x370004c7u, 0xcb0a00acu, 0xf100219fu, 0xfa4829e0u, 0x540002c3u, 0xf86a688bu, 0xf94001ccu, 0xca0c016bu, 0xb500012bu,
    0x9100214au, 0x910021ceu, 0xd10021efu, 0xeb05015fu, 0x54000b22u, 0x386a688bu, 0x35fffe4bu, 0x1400002eu, 0xdac0016bu, 0xdac0116bu,
    0xd343fd6bu, 0x8b0b014au, 0x8b0b01ceu, 0xcb0b01efu, 0x386a688bu, 0x340004cbu, 0x1400000fu, 0xb40001cfu, 0x394001ccu, 0x6b0c017fu,
    0x54000161u, 0x910005ceu, 0xd10005efu, 0x9100054au, 0xeb05015fu, 0x54000882u, 0x386a688bu, 0x35fffbabu, 0x14000019u, 0x71017d7fu,
    0x54ffff20u, 0x52800000u, 0xcb0a00acu, 0xf100219fu, 0x54000103u, 0xf86a688bu, 0xcb10016cu, 0x8a2b018cu, 0xf201c18cu, 0x54000121u,
    0x9100214au, 0x17fffff7u, 0xb400066cu, 0x386a688bu, 0x3400012bu, 0x9100054au, 0xd100058cu, 0x17fffffbu, 0xdac0018cu, 0xdac0118cu,
    0x8b4c0d4au, 0x14000002u, 0x520000e0u, 0x9100054au, 0xeb05015fu, 0x540004c0u, 0x386a688bu, 0x92401969u, 0x363801cbu, 0xd28000ecu,
    0xeb11015fu, 0x54000400u, 0x9100054au, 0x386a688bu, 0x92401963u, 0x9acc2063u, 0xaa030129u, 0x363800abu, 0xf100e19fu, 0x91001d8cu,
    0x54fffec9u, 0x14000016u, 0xb40002a9u, 0xeb05013fu, 0x54000262u, 0x350000a0u, 0x9100054au, 0x510005adu, 0x35fff44du, 0x1400000eu,
    0xaa0e03e1u, 0xaa0f03e2u, 0xaa0903eau, 0x52800007u, 0x17ffff80u, 0x9100054au, 0x8b0a008au, 0xb100053fu, 0x9a890189u, 0xa900250au,
    0x52800029u, 0x39004109u, 0xd65f03c0u, 0x3900011fu, 0x3900411fu, 0xd65f03c0u,
};
// Apple's, up to its first loop: identical in every build it is looked up in
constexpr uint32_t kTrieFindSig[] = {0xd10183ffu, 0xa90167fau, 0xa9025ff8u, 0xa90357f6u, 0xa9044ff4u, 0xa9057bfdu, 0x910143fdu,
                                     0xaa0803f3u, 0xf9400408u, 0xb4000fe8u, 0xaa0303f4u, 0xaa0203f6u, 0xaa0103f7u, 0xaa0003f5u};
// dyld_sim's own strlen / strnlen / memcmp (byte loops, or nearly), which its load command and path checks call: another
// ~8% of loading an app's libraries. guest_strings.h's have the same results.
constexpr uint32_t kStrlenSig[] = {0xaa0003e8u, 0xf2400809u, 0x540001c0u, 0x39400008u, 0x340004a8u, 0xcb090008u, 0x91002108u};
constexpr uint32_t kStrnlenSig[] = {0xb4000141u, 0xaa0003e8u, 0xd2800000u, 0x38606909u, 0x340000a9u, 0x91000400u, 0xeb00003fu};
constexpr uint32_t kMemcmpSig[] = {0xb40000e2u, 0x38401408u, 0x38401429u, 0x6b090108u, 0x54000081u, 0xf1000442u, 0x54ffff61u};
// mach_o::Header::addressInCodeSection, asked for every bound symbol: a walk through two levels of blocks that measures each section's name
// (~215 ns). Ours is one loop (24 ns, source: dyldsim.s); anything but well-formed 64-bit load commands goes to Apple's, from the start.
static const uint32_t kCodeSection[] = {
    0xa9400c02u, 0xf100807fu, 0x54000703u, 0xb9400044u, 0x529f59e5u, 0x72bfdda5u, 0x6b05009fu, 0x54000661u, 0xb9401044u, 0x8b030043u,
    0x91008042u, 0x340005a4u, 0x91002045u, 0xeb0300bfu, 0x54000582u, 0x29401845u, 0x720004dfu, 0x7a4808c0u, 0x54000503u, 0x8b060047u,
    0xeb0300ffu, 0x540004a8u, 0x710004bfu, 0x54000460u, 0x710064bfu, 0x54000381u, 0xf10120dfu, 0x540003e3u, 0xb9404049u, 0x52800a08u,
    0x9ba87d29u, 0x91012129u, 0xeb06013fu, 0x54000321u, 0xb9402c48u, 0xb9403449u, 0x2a090108u, 0x350002a8u, 0x91012042u, 0xeb07005fu,
    0x540001a2u, 0xa9422448u, 0x8b080129u, 0xeb08003fu, 0xfa492022u, 0x91014042u, 0x54ffff22u, 0xb85f0048u, 0x52808009u, 0x72b00009u,
    0x6a09011fu, 0x1a9f07e0u, 0xd65f03c0u, 0xaa0703e2u, 0x51000484u, 0x17ffffd4u, 0x52800000u, 0xd65f03c0u, 0xd101c3ffu, 0x00000000u,
};
// Apple's: the block 34 words behind the function's start
constexpr uint32_t kCodeSectionBlockSig[] = {0xf9401c28u, 0xf9401409u, 0xeb09011fu, 0x540001e8u, 0xf940202au, 0x8b080148u, 0xeb08013fu, 0x54000162u,
                                             0xb9402c28u, 0x52808009u, 0x72b00009u, 0x6a09011fu};
// Where our routines go, before the end of dyld_sim's __TEXT: 0x5c000 in iOS 27.2 (its last section ends at 0x5914c), 0x50000 in iOS 26.5
constexpr u64 kTriePad = 0xf00, kStringPad = 0xc00, kSectionPad = 0xa00;

// Speed 28: the loaded-image scans themselves. JustInTimeLoader::loadDependents (one per dependent path) and
// Loader::getLoader (one per path variant) walk the whole loaded-loader vector calling Loader::matchesPath on each:
// ~900 loaders per lookup, O(images^2) per process. It was ~45% of
// Preferences' running guest samples in its first 10 s (~1.2 s of dyld_sim prepare; every process pays it). The loop
// head ("ldr w8, [vector, #gen]") is read by the JIT as "svc #kDyldScanSvcA/B" (MemoryReadCode, like swiftconf; guest
// memory is not written). The handler runs the same walk natively: the same order, the same matchesPath for a
// JustInTimeLoader (path strcmp; dylibs: LC_ID_DYLIB name). A loader with a PseudoDylib, one
// that is not a JustInTimeLoader, or an invalidated vector resumes the guest's own instructions for that iteration.
// X86SIM_A64_DYLD_SCAN=0 turns it off (the image keeps the old blocks of the loops until dyld_sim's chunk is rebuilt).
namespace {
// loop A (loadDependents block): head .. "b head"; loop B (getLoader block): head .. "b.ne head; b done"
constexpr uint32_t kLoopA[] = {0xb9404328u, 0x6b1b011fu, 0x54000141u, 0xf8408757u, 0xf9401e61u, 0xaa1703e0u, 0xaa1503e2u,
                               0u, 0x35000320u, 0xf100239cu, 0x54000300u, 0x17fffff5u};
constexpr uint32_t kLoopB[] = {0xb9402348u, 0x6b1c011fu, 0x540002e1u, 0xf9400377u, 0xf9401e81u, 0xaa1703e0u, 0xaa1303e2u,
                               0u, 0x340001a0u};
u64 g_loop_a = 0, g_loop_b = 0;
constexpr uint32_t kJitLoaderMagic = 0x6c347964u;  // 'l4yd'

u64 find_loop(u64 slide, const uint32_t *w, size_t n) {
    for (u64 a = kSearchLo; a + 4 * n < kSearchHi; a += 4) {
        const auto *q = (const uint32_t *)(slide + a);
        size_t i = 0;
        for (; i < n; i++)
            if (w[i] ? q[i] != w[i] : (q[i] >> 26) != 0x25) break;
        if (i == n) return slide + a;
    }
    return 0;
}

}  // namespace

// An image's load commands. Outside the dyld cache's code they are read through a copy (process_vm_readv): a header
// that is not mapped must not take the process down from native code (#231's "fatal native fault" here, guest pc in
// getLoader's scan). In it, where nearly all of a process's ~1300 images are, they are read in place: two system calls
// per image, twice per process, were ~1% of a boot. false: not readable, or sizeofcmds over 1 MB.
bool load_commands(u64 mh, LoadCommands &c) {
    auto rd = [](u64 a, void *out, size_t n) {
        iovec l{out, n}, r{(void *)a, n};
        return !n || process_vm_readv(getpid(), &l, 1, &r, 1, 0) == (ssize_t)n;
    };
    uint32_t h[8];
    if (in_cache_text(mh, sizeof h)) memcpy(h, (const void *)mh, sizeof h);
    else if (!rd(mh, h, sizeof h)) return false;
    c.ncmds = h[4], c.size = h[5];
    if (c.size > (1u << 20)) return false;
    c.p = (const char *)(mh + 0x20);
    if (in_cache_text(mh, 0x20 + c.size)) return true;
    c.copy.resize(c.size);
    c.p = c.copy.data();
    return rd(mh + 0x20, c.copy.data(), c.size);
}

namespace {

// A dylib's install name (its LC_ID_DYLIB) as dyld's Header::installName finds it: load commands walked within
// sizeofcmds, a command shorter than 8 bytes or past the end stops the walk with no name (dyld's "malformed load
// command": that loader then matches by its path only). false: not readable; the guest's own instructions do that loader.
bool install_name(u64 mh, std::string &out) {
    out.clear();
    LoadCommands c;
    if (!load_commands(mh, c)) return false;
    const uint32_t ncmds = c.ncmds, size = c.size;
    const char *lcs = c.p;
    for (uint32_t i = 0, off = 0; i < ncmds; i++) {
        if (off + 8 > size) return true;
        uint32_t cmd, csize;
        memcpy(&cmd, &lcs[off], 4), memcpy(&csize, &lcs[off + 4], 4);
        if (csize < 8 || csize > size - off) return true;
        if (cmd == 0xd) {
            uint32_t name = 0;
            if (csize >= 12) memcpy(&name, &lcs[off + 8], 4);
            if (name >= csize) return true;
            const char *n = &lcs[off + name];
            out.assign(n, strnlen(n, csize - name));
            return true;
        }
        off += csize;
    }
    return true;  // a dylib without LC_ID_DYLIB: "" as Header::installName
}

// Perf 3: a loader's path and install name (its LC_ID_DYLIB) as length + hash, computed once per loader: the scan
// compared every loader's full path with strcmp (simulator paths share a ~150-byte prefix) and walked a dylib's load
// commands for its install name, per loader, per lookup (~1300 loaders, thousands of lookups per process). The hashes
// only skip loaders that cannot match; a candidate is still compared in full, so the answer is the same. An entry is
// recomputed when the address holds a different loader (its mach header or flags word differ: reuse after dlclose).
// The install name is read only once the path did not match (as matchesPath: a loader matched by its path is never
// read) and kept as a copy, not a pointer into the image.
u64 str_hash(const char *s, size_t n) {
    u64 h = 0xcbf29ce484222325ull;
    for (size_t i = 0; i < n; i++) h = (h ^ (uint8_t)s[i]) * 0x100000001b3ull;
    return h;
}
struct LdInfo {
    u64 mh, f, path_hash, in_hash;
    std::string in;
    uint32_t path_len;
    int8_t in_state;  // 0 not read yet, 1 read, -1 not readable: the guest does this loader
};
std::mutex g_ld_mu;  // held for a whole dyld_scan_step
std::unordered_map<u64, LdInfo> g_ld;
const bool g_ld_cache = !(getenv("X86SIM_A64_DYLD_SCAN_CACHE") && atoi(getenv("X86SIM_A64_DYLD_SCAN_CACHE")) == 0);
LdInfo &ld_info(u64 ld, u64 f) {
    const u64 mh = *(const u64 *)(ld + 0x20);
    LdInfo &e = g_ld[ld];
    if (e.mh != mh || e.f != f || !e.path_len) {
        const char *p = (const char *)(ld + (f & 0xffff));
        const size_t pl = strlen(p);
        e.mh = mh, e.f = f, e.path_hash = str_hash(p, pl), e.path_len = (uint32_t)pl;
        e.in.clear(), e.in_hash = 0, e.in_state = 0;
    }
    return e;
}

void read_install_name(LdInfo &e) {
    if (e.in_state) return;
    e.in_state = install_name(e.mh, e.in) ? 1 : -1;
    e.in_hash = str_hash(e.in.data(), e.in.size());
}

// 1 match, 0 no match, -1 the guest must do this one. ph: str_hash(path, plen)
int matches(u64 ld, const char *path, size_t plen, u64 ph) {
    if (*(const uint32_t *)ld != kJitLoaderMagic) return -1;
    const u64 f = *(const u64 *)(ld + 0x28);
    if (g_ld_cache) {
        LdInfo &e = ld_info(ld, f);
        if (e.path_len == plen && e.path_hash == ph && !memcmp(path, (const char *)(ld + (f & 0xffff)), plen)) return 1;
        if (f & (1u << 20)) {
            read_install_name(e);
            if (e.in_state < 0) return -1;
            if (e.in.size() == plen && e.in_hash == ph && !memcmp(e.in.data(), path, plen)) return 1;
        }
        return *(const u64 *)(ld + 0x68) ? -1 : 0;
    }
    if (!strcmp(path, (const char *)(ld + (f & 0xffff)))) return 1;
    if (f & (1u << 20)) {
        std::string in;
        if (!install_name(*(const u64 *)(ld + 0x20), in)) return -1;
        if (in.size() == plen && !memcmp(in.data(), path, plen)) return 1;
    }
    return *(const u64 *)(ld + 0x68) ? -1 : 0;
}
}  // namespace

// The scans' index: which loaders a path can match, by path and install name hash. A process looks tens of thousands of
// paths up among its ~1300 loaders, and walking them all was the largest cost of the scans (~1.5% of a boot's CPU). It
// only skips loaders matches() answers 0 for: the first one it does not skip is still decided by matches(), in the
// loop below. Loaders the guest may have to do (not a JustInTimeLoader, a PseudoDylib, an unreadable header) are never
// skipped. RuntimeState::add bumps the generation once per loader, so a generation and a count that moved together mean
// the vector only grew (the loaders before are compared too); anything else indexes it anew. The newest loader is left
// out until another follows it: dyld may still be completing it (a PseudoDylib is set after the add).
// X86SIM_A64_DYLD_SCAN_VERIFY=1 also walks what was skipped and logs a loader that would have matched.
struct ScanIndex {
    uint32_t gen = 0;
    std::vector<u64> lds;                             // the loaders indexed: the vector's, in order, without its last
    std::unordered_multimap<u64, uint32_t> by_hash;  // -> position in the vector
    std::vector<uint32_t> odd;                        // ascending: never skipped
};
std::unordered_map<u64, ScanIndex> g_scans;  // by the lsl::Vector's address: getLoader walks two (loaded, delay-loaded)
const bool g_scan_verify = getenv("X86SIM_A64_DYLD_SCAN_VERIFY") && atoi(getenv("X86SIM_A64_DYLD_SCAN_VERIFY")) != 0;

// g_ld_mu held; the position of the first loader from `start` on that matches() does not answer 0 for, or count
size_t scan_from(ScanIndex &ix, const u64 *vec, size_t count, uint32_t gen, size_t start, const char *path, size_t plen, u64 ph) {
    const size_t had = ix.lds.size(), want = count - 1;
    if (gen != ix.gen || want != had) {
        const bool grew = want >= had && gen - ix.gen == (uint32_t)(want - had) && !memcmp(ix.lds.data(), vec, 8 * had);
        if (!grew) ix = ScanIndex{};
        ix.gen = gen;
        for (size_t i = ix.lds.size(); i < want; i++) {
            const u64 ld = vec[i];
            ix.lds.push_back(ld);
            if (*(const uint32_t *)ld != kJitLoaderMagic) { ix.odd.push_back((uint32_t)i); continue; }
            const u64 f = *(const u64 *)(ld + 0x28);
            LdInfo &e = ld_info(ld, f);
            ix.by_hash.emplace(e.path_hash, (uint32_t)i);
            if (f & (1u << 20)) {
                read_install_name(e);
                if (e.in_state > 0 && e.in_hash != e.path_hash) ix.by_hash.emplace(e.in_hash, (uint32_t)i);
            }
            if (e.in_state < 0 || *(const u64 *)(ld + 0x68)) ix.odd.push_back((uint32_t)i);
        }
    }
    size_t best = count;
    for (auto [it, end] = ix.by_hash.equal_range(ph); it != end; ++it)
        if (it->second >= start && it->second < best && matches(vec[it->second], path, plen, ph)) best = it->second;
    for (auto o = std::lower_bound(ix.odd.begin(), ix.odd.end(), start); o != ix.odd.end() && *o < best; ++o)
        if (matches(vec[*o], path, plen, ph)) best = *o;
    if (best == count && matches(vec[want], path, plen, ph)) best = want;
    if (g_scan_verify)
        for (size_t i = start; i < best; i++)
            if (matches(vec[i], path, plen, ph))
                logf("dyld_sim loader scan: loader %zu of %zu skipped, but it matches %s (index: %zu)", i, count, path, best);
    return best;
}

// Perf 23: dyld4::APIs::findImageMappedAt (dladdr, dyld_image_header_containing_address,
// dyld_image_path_containing_address, ...: libxpc, os_activity, Swift and ObjC metadata lookups ask it for an address's
// image many times a second) walks every loaded loader calling Loader::contains, and a JustInTimeLoader's contains
// walks the image's load commands twice through blocks (preferredLoadAddress, then forEachSegment) for every loader
// whose mach header is below the address: about half of ~900 per lookup. Under the JIT that was ~7% of SpringBoard's
// CPU closing and opening apps. The loop head of its block_invoke_2 ("ldr w8, [state, #gen]") reads as
// "svc #kDyldFindSvc"; the handler does the same walk natively, in the same order with the same hidden-flag test, and a
// JustInTimeLoader's segments (LC_SEGMENT_64: start = vmaddr + mh - __TEXT's vmaddr, size, initprot) are read once per
// loader (process_vm_readv: an unreadable header resumes the guest, as in install_name) and kept until the address
// holds another loader. Found: the guest's found path with contains' three results on its stack, as contains leaves
// them. A loader that is not a JustInTimeLoader, one with a PseudoDylib, a 32-bit or malformed load command, or an
// invalidated vector resume the guest's own instructions for that iteration. A lookup from the loop's start is answered
// from an index of every loader's segments (sorted; rebuilt when the vector's address, count or generation change):
// the shared cache images' common __LINKEDIT overlaps, so addresses where segments overlap are walked loader by loader,
// in vector order, as dyld does, and __PAGEZERO-like segments below their mach header are left out (contains never
// matches below it). Measured on SpringBoard closing and opening apps: findImageMappedAt from ~3% of its CPU to ~1%,
// dyld_sim's self time from ~7% to ~2%. X86SIM_A64_DYLD_FIND=0 turns it off, X86SIM_A64_DYLD_FIND_INDEX=0 keeps the
// walk only, X86SIM_A64_DYLD_FIND_VERIFY=1 also walks each indexed lookup and logs any answer that differs. Like the
// loops above, an AOT image keeps dyld_sim's old block until its chunk is rebuilt
// (x86sim aot build --only usr/lib/dyld_sim --force).
namespace {
struct LoopWord { uint32_t v, mask; };
// 27.2's block_invoke_2 from the loop head; branch and call targets masked
constexpr LoopWord kLoopC[] = {
    {0xb9404288u, ~0u}, {0x6b17011fu, ~0u}, {0x54000001u, 0xff00001fu}, {0xf94002d5u, ~0u}, {0x79400aa8u, ~0u},
    {0x53010508u, ~0u}, {0x3941c269u, ~0u}, {0x6b09011fu, ~0u}, {0x54000001u, 0xff00001fu}, {0xa9017fffu, ~0u},
    {0xf9401a62u, ~0u}, {0x39003fffu, ~0u}, {0x910063e3u, ~0u}, {0x910043e4u, ~0u}, {0x91003fe5u, ~0u},
    {0xaa1503e0u, ~0u}, {0xaa1403e1u, ~0u}, {0x94000000u, 0xfc000000u}, {0x35000000u, 0xff00001fu},
    {0x910022d6u, ~0u}, {0xf1002318u, ~0u}, {0x54000001u, 0xff00001fu}, {0x14000000u, 0xfc000000u},
};
// tvOS 27.2's: without the two stores that clear the results, so what follows the loop is 8 bytes nearer
constexpr LoopWord kLoopCShort[] = {
    {0xb9404288u, ~0u}, {0x6b17011fu, ~0u}, {0x54000001u, 0xff00001fu}, {0xf94002d5u, ~0u}, {0x79400aa8u, ~0u},
    {0x53010508u, ~0u}, {0x3941c269u, ~0u}, {0x6b09011fu, ~0u}, {0x54000001u, 0xff00001fu},
    {0xf9401a62u, ~0u}, {0x910063e3u, ~0u}, {0x910043e4u, ~0u}, {0x91003fe5u, ~0u},
    {0xaa1503e0u, ~0u}, {0xaa1403e1u, ~0u}, {0x94000000u, 0xfc000000u}, {0x35000000u, 0xff00001fu},
    {0x910022d6u, ~0u}, {0xf1002318u, ~0u}, {0x54000001u, 0xff00001fu}, {0x14000000u, 0xfc000000u},
};
u64 g_loop_c = 0, g_loop_c_found = 0, g_loop_c_end = 0, g_loop_c_stale = 0;
u64 find_loop_masked(u64 slide, const LoopWord *w, size_t n) {
    for (u64 a = kSearchLo; a + 4 * n < kSearchHi; a += 4) {
        const auto *q = (const uint32_t *)(slide + a);
        size_t i = 0;
        for (; i < n; i++)
            if ((q[i] & w[i].mask) != w[i].v) break;
        if (i == n) return slide + a;
    }
    return 0;
}
struct Seg { u64 start, size; uint8_t prot; };
struct LdSegs { u64 mh = 0, f = 0; int8_t state = 0; std::vector<Seg> segs; };  // state 1 read, -1 the guest's
std::mutex g_seg_mu;
std::unordered_map<u64, LdSegs> g_segs;
// The segments as JustInTimeLoader::contains sees them; false where it must be the guest's (unreadable, malformed,
// LC_SEGMENT): forEachLoadCommand's own checks (a command under 8 bytes or past sizeofcmds) end its walk with an error.
bool read_segs(u64 mh, std::vector<Seg> &out) {
    out.clear();
    LoadCommands c;
    if (!load_commands(mh, c)) return false;
    const uint32_t ncmds = c.ncmds, size = c.size;
    const char *lcs = c.p;
    u64 text = 0;
    bool have_text = false;
    struct Raw { u64 vm, vs; uint8_t prot; };
    std::vector<Raw> raw;
    for (uint32_t i = 0, off = 0; i < ncmds; i++) {
        if (off + 8 > size) return false;
        uint32_t cmd, csize;
        memcpy(&cmd, &lcs[off], 4), memcpy(&csize, &lcs[off + 4], 4);
        if (csize < 8 || csize > size - off) return false;
        if (cmd == 0x1) return false;
        if (cmd == 0x19) {
            if (csize < 0x48) return false;
            u64 vm, vs;
            uint32_t initprot;
            memcpy(&vm, &lcs[off + 0x18], 8), memcpy(&vs, &lcs[off + 0x20], 8), memcpy(&initprot, &lcs[off + 0x3c], 4);
            const char *name = &lcs[off + 8];
            if (!have_text && strnlen(name, 16) == 6 && !memcmp(name, "__TEXT", 6)) text = vm, have_text = true;
            raw.push_back({vm, vs, (uint8_t)initprot});
        }
        off += csize;
    }
    const u64 slide = mh - text;
    for (const Raw &s : raw) out.push_back({s.vm + slide, s.vs, s.prot});
    return true;
}
LdSegs &segs_of(u64 ld) {  // g_seg_mu held; ld a JustInTimeLoader
    const u64 mh = *(const u64 *)(ld + 0x20), f = *(const u64 *)(ld + 0x28);
    LdSegs &e = g_segs[ld];
    if (e.mh != mh || e.f != f || !e.state) {
        e.mh = mh, e.f = f;
        e.state = read_segs(mh, e.segs) ? 1 : -1;
    }
    return e;
}
// The index: every loader's segments sorted by start, for a vector whose loaders are all JustInTimeLoaders without a
// PseudoDylib whose segments were read, and whose segments do not overlap (then at most one segment holds an address,
// and the scan's first match in vector order is that segment's loader, or none: its hidden flag and "address below the
// mach header" are still tested per lookup). Built for one (vector, count, generation); any other shape, or a vector
// the index cannot take, is scanned loader by loader as before.
struct Iv { u64 start, end, ld, cur; uint8_t prot; };
struct Index {
    u64 vec = 0, count = 0;
    uint32_t gen = 0;
    bool ok = false, built = false;
    std::vector<Iv> ivs;                    // sorted, disjoint
    std::vector<std::pair<u64, u64>> slow;  // sorted, disjoint: where segments overlap, scanned
};
Index g_idx;
const bool g_find_verify = getenv("X86SIM_A64_DYLD_FIND_VERIFY") && atoi(getenv("X86SIM_A64_DYLD_FIND_VERIFY")) != 0;
// The guest loop's answer, natively: the loader (0 none), or ~0 where a loader is the guest's own
u64 walk(u64 vec, u64 count, u64 addr, uint8_t hidden) {
    for (u64 i = 0; i < count; i++) {
        const u64 ld = *(const u64 *)(vec + 8 * i);
        if (((*(const uint16_t *)(ld + 4) >> 1) & 1) != hidden) continue;
        if (*(const uint32_t *)ld != kJitLoaderMagic) return ~0ull;
        if (addr < *(const u64 *)(ld + 0x20)) continue;
        if (*(const u64 *)(ld + 0x68)) return ~0ull;
        const LdSegs &e = segs_of(ld);
        if (e.state < 0) return ~0ull;
        for (const Seg &sg : e.segs)
            if (sg.start <= addr && addr < sg.start + sg.size) return ld;
    }
    return 0;
}
const bool g_find_index = !(getenv("X86SIM_A64_DYLD_FIND_INDEX") && atoi(getenv("X86SIM_A64_DYLD_FIND_INDEX")) == 0);
const Index &index_for(u64 vec, u64 count, uint32_t gen) {  // g_seg_mu held
    if (g_idx.built && g_idx.vec == vec && g_idx.count == count && g_idx.gen == gen) return g_idx;
    g_idx = Index{};
    g_idx.vec = vec, g_idx.count = count, g_idx.gen = gen, g_idx.built = true;
    for (u64 i = 0; i < count; i++) {
        const u64 cur = vec + 8 * i, ld = *(const u64 *)cur;
        if (*(const uint32_t *)ld != kJitLoaderMagic || *(const u64 *)(ld + 0x68)) return g_idx;
        const LdSegs &e = segs_of(ld);
        if (e.state < 0) return g_idx;
        const u64 mh = *(const u64 *)(ld + 0x20);
        for (const Seg &sg : e.segs)  // a segment ending at or below the mach header (__PAGEZERO) never holds a match
            if (sg.size && sg.start + sg.size > mh) g_idx.ivs.push_back({sg.start, sg.start + sg.size, ld, cur, sg.prot});
    }
    std::sort(g_idx.ivs.begin(), g_idx.ivs.end(), [](const Iv &a, const Iv &b) { return a.start < b.start; });
    // Segments that overlap another (the shared cache images' common __LINKEDIT) leave the index: an address in one of
    // them is scanned loader by loader, so the first in vector order still answers. Every other address is in at most
    // one indexed segment.
    std::vector<Iv> clean;
    for (size_t i = 0; i < g_idx.ivs.size();) {
        size_t j = i + 1;
        u64 end = g_idx.ivs[i].end;
        while (j < g_idx.ivs.size() && g_idx.ivs[j].start < end) end = std::max(end, g_idx.ivs[j].end), j++;
        if (j == i + 1) clean.push_back(g_idx.ivs[i]);
        else g_idx.slow.push_back({g_idx.ivs[i].start, end});
        i = j;
    }
    g_idx.ivs.swap(clean);
    g_idx.ok = true;
    return g_idx;
}
}  // namespace

// Forgets what the scans and the search by address keep of each loader (names, segments, their indexes): 0.25 MB in a daemon
// of 450 libraries. The next one reads it again from the loaders and their headers.
// dyld_sim's records of the libraries it loaded (JustInTimeLoader: 0.8 KB each, a third of it the path). CoreFoundation alone needs 460 of the
// cache's libraries, so every process has 0.4 MB of the same records, each at addresses of its own, and they point to each other. Here they
// have the same addresses in every process, and share_same_pages() finds most pages equal (but for which libraries are initialized): 17 MB
// in 52 programs of a phone at rest, for 1 ms at each start.
// The first process to find none writes the table of them, for all phones of the runtime: CoreFoundation's record and all that it leads to. dyld_sim never frees a cache
// library's record, nor those of the stub dylibs, which libSystem needs. A library that is not in the table gets its record from
// dyld_sim's allocator as before: the "bl malloc" in JustInTimeLoader::make reads as "svc #kDyldRecordSvc".
// A dlopen handle is a record's address, and dyld_sim takes it only if its allocator owns that memory (APIs::validLoader, the one caller of
// Allocator::owned): the "mov w0, #0" at that function's end reads as "svc #kDyldOwnedSvc".
bool g_place_records = false;
namespace {
constexpr u64 kRecordsMax = 1u << 20;
// (another number with every change of RecordAt or of where the records are)
std::string record_table() { return "loader-records.1." + cache_uuid(); }
struct RecordAt { u64 mh; uint32_t size, off; };
u64 g_record_call = 0, g_record_owned = 0, g_records = 0;
bool g_placing = false;                 // new records may still get a place
bool g_record_padding = false;          // where FileID lies in a record is as we know it
std::vector<RecordAt> g_record_table;   // by mh
std::vector<RecordAt> g_first_records;  // in the process that writes the table: what it has placed, in order

// lsl::Allocator::owned(const void *p, uint64_t size): a walk through its pools
constexpr uint32_t kOwnedSig[] = {0xf9400408u, 0xb4000188u, 0x9240dc29u, 0x8b02012au, 0xf940110bu, 0xeb09017fu, 0x540000a8u, 0xf940150cu,
                                  0x8b0c016bu, 0xeb0b015fu, 0x540000a9u, 0xf9400908u, 0xb5ffff08u, 0x52800000u, 0xd65f03c0u};

// JustInTimeLoader::make(state, header, path, ...): ldr x0, [x19, #0x10]; add x1, x8, #1; bl malloc; mov x22, x0, with the header in x23, the path in x20
void find_record_call(u64 slide) {
    for (u64 a = kSearchLo; a + 0x200 < kSearchHi; a += 4) {
        const auto *q = (const uint32_t *)(slide + a);
        if (q[0] != 0xf9400a60u || q[1] != 0x91000501u || q[2] >> 26 != 0x25 || q[3] != 0xaa0003f6u) continue;
        const uint32_t *from = q - 64;
        if (std::find(from, q, 0xaa0103f7u) == q || std::find(from, q, 0xaa0203f4u) == q) continue;
        g_record_call = slide + a + 8;
        // str xzr, [x22, #0x30]; ldp q0, q1, [x25]: the 32 bytes of FileID go behind that, to 0x38
        for (const uint32_t *w = q; w < q + 0x80; w++) g_record_padding |= w[0] == 0xf9001adfu && w[1] == 0xad400720u;
        break;
    }
    for (u64 a = kSearchLo; a + sizeof kOwnedSig < kSearchHi && !g_record_owned; a += 4)
        if (!memcmp((const void *)(slide + a), kOwnedSig, sizeof kOwnedSig)) g_record_owned = slide + a + 4 * 13;
    if (!g_record_owned) g_record_call = 0;
    patch_found("dyld_sim library records", g_record_call);
}

void open_records() {
    if (!shares_files()) return;
    void *at = (void *)((u64)&fixed_data() - kRecordsMax);  // (free, between the host call stubs and that)
    void *p = mmap(at, kRecordsMax, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE | MAP_FIXED_NOREPLACE, -1, 0);
    if (p == MAP_FAILED) return;
    if (p != at) { munmap(p, kRecordsMax); return; }
    prctl(0x53564d41 /* PR_SET_VMA */, 0 /* ANON_NAME */, (unsigned long)p, kRecordsMax, (unsigned long)"a64:records");
    g_records = (u64)p, g_placing = true;
    const int fd = open_shared(record_table());
    struct stat st;
    if (fd < 0) return;
    if (fstat(fd, &st) == 0) g_record_table.resize(st.st_size / sizeof(RecordAt));
    if (pread(fd, g_record_table.data(), g_record_table.size() * sizeof(RecordAt), 0) != (ssize_t)(g_record_table.size() * sizeof(RecordAt))) g_placing = false;
    close(fd);
    // what another version left there is no table: nothing is moved then
    u64 before = 0;
    for (const RecordAt &r : g_record_table) {
        if (r.mh <= before || r.off % 16 || !r.size || (u64)r.off + r.size > kRecordsMax) g_placing = false;
        before = r.mh;
    }
}

u64 record_place(u64 mh, u64 size, const char *path) {
    static const bool opened = (open_records(), true);
    (void)opened;
    if (!g_placing) return 0;
    if (!g_record_table.empty()) {
        const auto r = std::lower_bound(g_record_table.begin(), g_record_table.end(), mh, [](const RecordAt &e, u64 m) { return e.mh < m; });
        return r != g_record_table.end() && r->mh == mh && r->size == size && !*(const uint32_t *)(g_records + r->off) ? g_records + r->off : 0;
    }
    if (!in_cache_text(mh, 0x20) && !strstr(path, "/stubs/libsystem_")) return 0;
    const u64 off = g_first_records.empty() ? 0 : (g_first_records.back().off + g_first_records.back().size + 15) & ~15ull;
    if (off + size > kRecordsMax) return 0;
    g_first_records.push_back({mh, (uint32_t)size, (uint32_t)off});
    return g_records + off;
}

// The first process, before main: CoreFoundation's record and those it leads to
void write_record_table() {
    std::unordered_map<u64, const RecordAt *> todo;  // by address
    std::vector<RecordAt> found;                     // `off`: where it is here
    for (const RecordAt &r : g_first_records) {
        const char *path = (const char *)(g_records + r.off + *(const uint16_t *)(g_records + r.off + 0x28));
        if (std::string_view(path).ends_with("/CoreFoundation.framework/CoreFoundation")) found.push_back(r);
        else todo[g_records + r.off] = &r;
    }
    for (size_t i = 0; i < found.size(); i++) {
        const u64 at = g_records + found[i].off, end = at + *(const uint16_t *)(at + 0x28);  // (where the path begins)
        for (u64 a = at + 0x58; a + 8 <= end; a += 8)
            if (const auto r = todo.find(*(const u64 *)a); r != todo.end()) found.push_back(*r->second), todo.erase(r);
    }
    uint32_t off = 0;
    for (RecordAt &r : found) r.off = off, off = (off + r.size + 15) & ~15u;
    std::sort(found.begin(), found.end(), [](const RecordAt &a, const RecordAt &b) { return a.mh < b.mh; });
    if (!found.empty()) publish_shared(record_table(), found.data(), found.size() * sizeof(RecordAt));
}
}  // namespace

void dyld_record_step(GuestThread &t) {
    if (const u64 at = g_place_records ? record_place(t.x(23), t.x(1), (const char *)t.x(20)) : 0) return t.set_x(0, at);
    const int32_t words = (int32_t)(*(const uint32_t *)g_record_call << 6) >> 6;  // Apple's "bl"
    t.set_x(30, g_record_call + 4);
    t.jit->SetPC(g_record_call + 4 * (int64_t)words);
}

void dyld_owned_step(GuestThread &t) {
    const u64 p = t.x(1), size = t.x(2);  // (both as the caller gave them)
    t.set_x(0, g_records && p >= g_records && p + size <= g_records + kRecordsMax);
}

std::pair<u64, u64> dyld_records() {
    if (!g_first_records.empty()) {
        write_record_table();
        g_placing = false;  // (from now on all are dyld_sim's; what is there stays)
        decltype(g_first_records){}.swap(g_first_records);
    }
    if (!g_placing) return {0, 0};
    u64 end = 0;
    for (const RecordAt &r : g_record_table) {
        end = std::max(end, (u64)r.off + r.size);
        // FileID ends in a bool: the 7 bytes behind it are what was on the stack
        if (g_record_padding && *(const uint32_t *)(g_records + r.off) == kJitLoaderMagic) memset((void *)(g_records + r.off + 0x51), 0, 7);
    }
    return {g_records, g_records + ((end + 4095) & ~4095ull)};
}

void dyld_scan_forget() {
    {
        std::lock_guard<std::mutex> lk(g_ld_mu);
        decltype(g_ld){}.swap(g_ld);
        decltype(g_scans){}.swap(g_scans);
    }
    std::lock_guard<std::mutex> lk(g_seg_mu);
    decltype(g_segs){}.swap(g_segs);
    g_idx = Index{};
}

std::optional<uint32_t> dyld_scan_read_code(u64 a) {
    if (a == g_loop_a && a) return 0xd4000001u | (kDyldScanSvcA << 5);
    if (a == g_loop_b && a) return 0xd4000001u | (kDyldScanSvcB << 5);
    if (a == g_loop_c && a) return 0xd4000001u | (kDyldFindSvc << 5);
    if (a == g_record_call && a) return 0xd4000001u | (kDyldRecordSvc << 5);
    if (a == g_record_owned && a) return 0xd4000001u | (kDyldOwnedSvc << 5);
    return std::nullopt;
}

// x19 block (address at +0x30, the hidden flag byte at +0x70), x20 RuntimeState (loader vector's generation at
// +0x40), x22 cursor, w23 generation, x24 bytes left. found: x21 the loader and [sp+0x18] segment
// start, [sp+0x10] its size, [sp+0xf] its permissions; the guest's iteration starts at head+0xc.
void dyld_find_step(GuestThread &t) {
    const u64 head = g_loop_c;
    const u64 state = t.x(20), blk = t.x(19);
    const uint32_t gen = (uint32_t)t.x(23);
    const u64 addr = *(const u64 *)(blk + 0x30);
    const uint8_t hidden = *(const uint8_t *)(blk + 0x70);
    u64 cur = t.x(22), left = t.x(24);
    auto guest = [&](u64 pc) { t.set_x(22, cur), t.set_x(24, left), t.jit->SetPC(pc); };
    std::lock_guard<std::mutex> lk(g_seg_mu);
    // From the loop's start only (the whole vector ahead): the index answers for all of it at once.
    const u64 vec = *(const u64 *)(state + 0x28), count = *(const u64 *)(state + 0x30);
    if (g_find_index && cur == vec && left == 8 * count && count && *(const uint32_t *)(state + 0x40) == gen) {
        const Index &ix = index_for(vec, count, gen);
        auto in_slow = [&] {
            auto r = std::upper_bound(ix.slow.begin(), ix.slow.end(), addr,
                                      [](u64 a, const std::pair<u64, u64> &v) { return a < v.first; });
            return r != ix.slow.begin() && addr < (--r)->second;
        };
        if (ix.ok && !in_slow()) {
            auto it = std::upper_bound(ix.ivs.begin(), ix.ivs.end(), addr, [](u64 a, const Iv &v) { return a < v.start; });
            const Iv *hit = nullptr;
            if (it != ix.ivs.begin()) {
                const Iv &v = *std::prev(it);
                if (addr < v.end && addr >= *(const u64 *)(v.ld + 0x20) && ((*(const uint16_t *)(v.ld + 4) >> 1) & 1) == hidden)
                    hit = &v;
            }
            if (g_find_verify) {
                const u64 w = walk(vec, count, addr, hidden);
                if (w != ~0ull && w != (hit ? hit->ld : 0))
                    logf("dyld_sim findImageMappedAt: index %#llx, walk %#llx for %#llx", (unsigned long long)(hit ? hit->ld : 0),
                         (unsigned long long)w, (unsigned long long)addr);
            }
            if (hit) {
                const u64 sp = t.sp();
                *(u64 *)(sp + 0x18) = hit->start;
                *(u64 *)(sp + 0x10) = hit->end - hit->start;
                *(uint8_t *)(sp + 0xf) = hit->prot;
                t.set_x(21, hit->ld);
                cur = hit->cur, left = 8 * count - (hit->cur - vec);
                return guest(g_loop_c_found);
            }
            cur = vec + 8 * count, left = 0;
            return guest(g_loop_c_end);
        }
    }
    for (;;) {
        if (*(const uint32_t *)(state + 0x40) != gen) return guest(g_loop_c_stale);
        const u64 ld = *(const u64 *)cur;
        if (((*(const uint16_t *)(ld + 4) >> 1) & 1) == hidden) {
            if (*(const uint32_t *)ld != kJitLoaderMagic) return guest(head + 0xc);
            const u64 mh = *(const u64 *)(ld + 0x20);
            if (addr >= mh) {
                if (*(const u64 *)(ld + 0x68)) return guest(head + 0xc);
                const LdSegs &e = segs_of(ld);
                if (e.state < 0) return guest(head + 0xc);
                for (const Seg &s : e.segs) {
                    if (s.start <= addr && addr < s.start + s.size) {
                        const u64 sp = t.sp();
                        *(u64 *)(sp + 0x18) = s.start;
                        *(u64 *)(sp + 0x10) = s.size;
                        *(uint8_t *)(sp + 0xf) = s.prot;
                        t.set_x(21, ld);
                        return guest(g_loop_c_found);
                    }
                }
            }
        }
        cur += 8;
        left -= 8;
        if (!left) return guest(g_loop_c_end);
    }
}

// loop A: x25 state (vector at +0x28, generation +0x40), x26 cursor, w27 generation, x28 bytes left, x21 path,
// x19 block (state at +0x38). found -> head+0x84 (cbnz x23 ...), end -> head+0x88, invalidated -> head+0x30.
// loop B: x26 vector (generation +0x20), x27 cursor, w28 generation, x22 bytes left, x19 path, x20 block.
// found -> head+0x24, end -> head+0x6c, invalidated -> head+0x64; the guest's iteration starts at head+0xc.
void dyld_scan_step(GuestThread &t, bool b) {
    const u64 head = b ? g_loop_b : g_loop_a;
    const u64 vec = t.x(b ? 26 : 25);
    const uint32_t gen = (uint32_t)t.x(b ? 28 : 27);
    const char *path = (const char *)t.x(b ? 19 : 21);
    const u64 state = *(const u64 *)(t.x(b ? 20 : 19) + 0x38);
    const size_t plen = strlen(path);
    const u64 ph = g_ld_cache ? str_hash(path, plen) : 0;
    const int rc = b ? 27 : 26, rn = b ? 22 : 28;
    u64 cur = t.x(rc), left = t.x(rn);
    std::lock_guard<std::mutex> lk(g_ld_mu);
    // the loaders' Vector: data, count (loop A has the RuntimeState, 0x20 before the Vector)
    const u64 first = *(const u64 *)(vec + (b ? 8 : 0x28)), count = *(const u64 *)(vec + (b ? 0x10 : 0x30));
    if (g_ld_cache && left && cur >= first && cur + left == first + 8 * count && *(const uint32_t *)(vec + (b ? 0x20 : 0x40)) == gen) {
        const u64 to = first + 8 * scan_from(g_scans[b ? vec : vec + 0x20], (const u64 *)first, count, gen, (cur - first) / 8, path, plen, ph);
        left -= to - cur, cur = to;
        if (!left) {  // no loader: leave the loop from its last iteration
            cur -= 8, left = 8;
        }
    }
    for (;;) {
        if (*(const uint32_t *)(vec + (b ? 0x20 : 0x40)) != gen) {
            t.set_x(rc, cur), t.set_x(rn, left);
            t.jit->SetPC(head + (b ? 0x64 : 0x30));
            return;
        }
        const u64 ld = *(const u64 *)cur;
        const int m = matches(ld, path, plen, ph);
        if (m < 0) {
            t.set_x(rc, cur), t.set_x(rn, left);
            t.jit->SetPC(head + 0xc);
            return;
        }
        t.set_x(23, ld);
        if (m) {
            t.set_x(0, 1), t.set_x(1, state), t.set_x(2, (u64)path);
            if (!b) cur += 8;  // "ldr x23, [x26], #8" advanced before the call
            t.set_x(rc, cur), t.set_x(rn, left);
            t.jit->SetPC(head + (b ? 0x24 : 0x84));
            return;
        }
        cur += 8;
        left -= 8;
        if (!left) {
            t.set_x(0, 0), t.set_x(1, state), t.set_x(2, (u64)path);
            t.set_x(rc, cur), t.set_x(rn, 0);
            t.jit->SetPC(head + (b ? 0x6c : 0x88));
            return;
        }
    }
}

// Perf 1: dyld4::APIs::dyld_shared_cache_some_image_overridden() returns RuntimeState's overridden-cached-dylib count
// != 0 (JustInTimeLoader::make counts every image loaded from outside the cache at a path the cache has). Our
// libsystem_kernel/platform/pthread stub dylibs (stubdylib.cpp: the native host libraries) are three such images by
// design, so it was always true, and libswiftCore then registers every shared-cache image's conformance section
// (addImageProtocolConformanceBlockCallbackUnsafe) instead of using the cache's precomputed conformance tables:
// swift_conformsToProtocol misses walked 612 cache sections (~346K records) on top of the dyld lookups, ~6M native
// round trips in a cold Settings launch. The stubs carry no Swift conformances and no ObjC classes, so the cache's
// Swift and ObjC tables stay exact for them; every other on-disk copy of a cached image is hidden from dyld_sim
// (host.cpp dyld_hides), so these stubs are the only overrides left. Its "ldr w19, [x0, #0x418]" (the count) reads
// "mov w19, #0". X86SIM_A64_DYLD_OVERRIDES=1 keeps dyld's answer.
// Applied by the AOT builder too (jitcache.cpp), so the image's dyld_sim chunk is translated from the same words.
constexpr uint32_t kOverriddenCount27[] = {0xb9441813u /* ldr w19, [x0, #0x418] */, 0xf9400408u /* ldr x8, [x0, #8] */};
constexpr uint32_t kOverriddenCount26[] = {0x394e3813u /* ldrb w19, [x0, #0x38e] */, 0xf9400408u /* ldr x8, [x0, #8] */};

static void patch_overridden(u64 slide) {
    if (const char *e = getenv("X86SIM_A64_DYLD_OVERRIDES"); e && atoi(e) == 1) return;
    for (u64 a = kSearchLo; a + 8 < kSearchHi; a += 4) {
        auto *q = (uint32_t *)(slide + a);
        if ((q[0] == kOverriddenCount27[0] && q[1] == kOverriddenCount27[1]) ||
            (q[0] == kOverriddenCount26[0] && q[1] == kOverriddenCount26[1])) {
            q[0] = 0x52800013u;  // mov w19, #0
            patch_found("dyld_sim some_image_overridden", true);
            return;
        }
    }
    patch_found("dyld_sim some_image_overridden", false);
}

// The end of the last section in dyld_sim's __TEXT and of __TEXT itself (it is linked at 0): zero padding lies between them
static std::pair<u64, u64> text_padding(u64 slide) {
    auto *h = (const mach_header_64 *)slide;
    auto *lc = (const load_command *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++, lc = (const load_command *)((const char *)lc + lc->cmdsize)) {
        auto *seg = (const segment_command_64 *)lc;
        if (lc->cmd != LC_SEGMENT_64 || strncmp(seg->segname, "__TEXT", 16)) continue;
        auto *sect = (const section_64 *)(seg + 1);
        u64 used = 0;
        for (uint32_t k = 0; k < seg->nsects; k++) used = std::max(used, sect[k].addr + sect[k].size);
        return {used, seg->vmsize};
    }
    return {};
}

// Puts `code` `from_end` bytes before the end of __TEXT, in its padding, and a branch to it at the function that starts `before` words in front of `sig`.
// Code that ends in the function's first instruction and an empty word goes on in the function there
template <size_t N, size_t M> static void replace_function(u64 slide, const char *what, const uint32_t (&sig)[M], const uint32_t (&code)[N], u64 from_end, size_t before = 0) {
    const auto [used, end] = text_padding(slide);
    if (end < used + from_end || from_end < sizeof code) return logf("%s: no room at the end of __TEXT; not replaced", what);
    const u64 pad = end - from_end;
    auto *to = (uint32_t *)(slide + pad);
    for (size_t i = 0; i < N; i++)
        if (to[i]) return logf("%s: __TEXT padding in use; not replaced", what);
    for (u64 a = kSearchLo; a + sizeof sig < kSearchHi; a += 4) {
        auto *q = (uint32_t *)(slide + a);
        if (memcmp(q, sig, sizeof sig)) continue;
        q -= before, a -= 4 * before;
        const bool on = !code[N - 1];
        if (on && q[0] != code[N - 2]) break;
        memcpy(to, code, sizeof code);
        if (on) to[N - 1] = 0x14000000u | ((uint32_t)(&q[1] - &to[N - 1]) & 0x3ffffffu);  // b
        q[0] = 0x14000000u | (uint32_t)((pad - a) >> 2);  // b
        patch_found(what, true);
        return;
    }
    patch_found(what, false);
}

void dyld_sim_patches(u64 slide) {
    if (const char *e = getenv("X86SIM_A64_DYLD_SCAN"); !e || atoi(e) != 0) {
        g_loop_a = find_loop(slide, kLoopA, sizeof kLoopA / 4);
        g_loop_b = find_loop(slide, kLoopB, sizeof kLoopB / 4);
        patch_found("dyld_sim loadDependents scan", g_loop_a), patch_found("dyld_sim getLoader scan", g_loop_b);
    }
    if (const char *e = getenv("X86SIM_A64_DYLD_FIND"); !e || atoi(e) != 0) {
        u64 len = sizeof kLoopC / sizeof kLoopC[0];
        g_loop_c = find_loop_masked(slide, kLoopC, len);
        if (!g_loop_c) len = sizeof kLoopCShort / sizeof kLoopCShort[0], g_loop_c = find_loop_masked(slide, kLoopCShort, len);
        // behind the loop: bl vectorIteratorInvalidated and a b back into it, the code for a match, the function's end
        g_loop_c_stale = g_loop_c + 4 * len, g_loop_c_found = g_loop_c_stale + 8, g_loop_c_end = g_loop_c_stale + 0xa0;
        patch_found("dyld_sim findImageMappedAt scan", g_loop_c);
    }
    find_record_call(slide);
    patch_overridden(slide);
    if (const char *e = getenv("X86SIM_A64_DYLD_ROUTINES"); !e || atoi(e) != 0) {
        replace_function(slide, "dyld_sim trie lookup", kTrieFindSig, kTrieFind, kTriePad);
        replace_function(slide, "dyld_sim strlen", kStrlenSig, kStrlen, kStringPad);
        replace_function(slide, "dyld_sim strnlen", kStrnlenSig, kStrnlen, kStringPad - sizeof kStrlen);
        replace_function(slide, "dyld_sim memcmp", kMemcmpSig, kMemcmp, kStringPad - sizeof kStrlen - sizeof kStrnlen);
        replace_function(slide, "dyld_sim code section lookup", kCodeSectionBlockSig, kCodeSection, kSectionPad, 34);
    }
}

}  // namespace a64
