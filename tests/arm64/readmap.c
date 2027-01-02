// A big read of a runtime file is the file's pages mapped over the buffer (linux/arm64jit/handlers.cpp h_read), and must look like a
// read: the same bytes as small ones give, the file's position after it, a short count at the end of the file, nothing touched behind
// it; a store to the buffer stays in the buffer. Every kind of read is checked: at the start, from an odd offset, past the end, into
// shared memory (another mapping of it sees the bytes). Prints "readmap: ok" and exits 0, or what differs and exits 1.
// Run: tests/arm64/run.sh readmap.sim, or x86sim simctl spawn in a phone.
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

static int g_fail;
static void check(int ok, const char *what) {
    if (!ok) {
        printf("readmap: FAIL: %s\n", what);
        g_fail = 1;
    }
}

int main(void) {
    const char *root = getenv("SIMULATOR_ROOT");
    char path[1024];
    snprintf(path, sizeof path, "%s/System/Library/Frameworks/CoreImage.framework/ci_filters.metallib", root ? root : "");
    const int fd = open(path, O_RDONLY);
    struct stat st;
    if (fd < 0 || fstat(fd, &st)) {
        perror(path);
        return 2;
    }
    const size_t n = (size_t) st.st_size, room = (n + 0x3fff & ~(size_t) 0x3fff) + 0x4000;
    char *want = malloc(n), *got = malloc(room);
    for (size_t at = 0; at < n; at += 4000)  // (too small to be mapped)
        pread(fd, want + at, n - at < 4000 ? n - at : 4000, (off_t) at);

    memset(got, 'x', room);
    check(read(fd, got, room) == (ssize_t) n, "read: count at the end of the file");
    check(!memcmp(got, want, n), "read: bytes");
    check(got[n] == 'x' && got[room - 1] == 'x', "read: nothing behind the last byte");
    check(lseek(fd, 0, SEEK_CUR) == st.st_size, "read: position");
    check(read(fd, got, room) == 0, "read: at the end");

    got[5] ^= 1;
    got[n / 2] ^= 1;
    char c[2];
    pread(fd, c, 1, 5);
    pread(fd, c + 1, 1, (off_t) (n / 2));
    check(c[0] == want[5] && c[1] == want[n / 2], "a store to the buffer stays out of the file");
    check(got[5] != want[5] && got[n / 2] != want[n / 2] && got[6] == want[6], "a store to the buffer");

    const size_t half = n / 2 & ~(size_t) 0x3fff;
    check(pread(fd, got, n - half, (off_t) half) == (ssize_t) (n - half) && !memcmp(got, want + half, n - half), "pread: from the middle");
    check(lseek(fd, 0, SEEK_CUR) == st.st_size, "pread: position");
    check(pread(fd, got, n, 100) == (ssize_t) n - 100 && !memcmp(got, want + 100, n - 100), "pread: odd offset");
    check(pread(fd, got + 1, n, 0) == (ssize_t) n && !memcmp(got + 1, want, n), "pread: odd address");

    char file[] = "/tmp/readmap.XXXXXX";
    const int sh = mkstemp(file);
    unlink(file);
    ftruncate(sh, (off_t) room);
    char *a = mmap(NULL, room, PROT_READ | PROT_WRITE, MAP_SHARED, sh, 0), *b = mmap(NULL, room, PROT_READ, MAP_SHARED, sh, 0);
    check(pread(fd, a, n, 0) == (ssize_t) n && !memcmp(b, want, n), "pread: into shared memory");

    free(got);
    got = calloc(1, room);  // the same place again, most likely
    for (size_t i = 0; i < room; i++)
        if (got[i]) {
            check(0, "a new block is zero");
            break;
        }
    if (!g_fail) puts("readmap: ok");
    return g_fail;
}
