// A program with more pthread keys of its own than 256: the libraries of the shared cache have theirs from 512 on (library_key() in
// handlers.cpp), and neither may be given the other's. Each key's value is a buffer; a library that had the same key would take
// it for its thread variables and write there, or put its own pointer in the key's place.
#include <dlfcn.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { kKeys = 420, kSize = 4096 };
static pthread_key_t key[kKeys];
static char *value[kKeys];

static int wrong(void) {
    int n = 0;
    for (int i = 0; i < kKeys; i++) {
        if (pthread_getspecific(key[i]) != value[i]) { n++; continue; }
        for (int k = 0; k < kSize; k++) if (value[i][k] != 0x5a) { n++; break; }
    }
    return n;
}

int main(void) {
    for (int i = 0; i < kKeys; i++) {
        if (pthread_key_create(&key[i], NULL)) { printf("key %d refused\n", i); return 2; }
        for (int k = 0; k < i; k++) if (key[k] == key[i]) { printf("key %lu given out twice\n", key[i]); return 1; }
        value[i] = memset(malloc(kSize), 0x5a, kSize);
        pthread_setspecific(key[i], value[i]);
    }
    const int before = wrong();
    // their keys are made as they are loaded
    if (!dlopen("/System/Library/Frameworks/SwiftUI.framework/SwiftUI", RTLD_NOW)) return 2;
    printf("%d keys, %lu to %lu: %d wrong, %d with SwiftUI's libraries loaded (want: 0, 0)\n", kKeys, key[0], key[kKeys - 1], before, wrong());
    return before || wrong();
}
