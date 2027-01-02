// pthread_key_delete clears the key's value in every thread: libpthread gives the same key out again, and one made anew
// starts with NULL everywhere. With the old value in it a program would use, or free, what the key's last owner left.
#include <pthread.h>
#include <stdio.h>

static pthread_key_t key;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t changed = PTHREAD_COND_INITIALIZER;
static int step;
static void *old_value;

static void reach(int n) {
    pthread_mutex_lock(&lock);
    step = n;
    pthread_cond_broadcast(&changed);
    pthread_mutex_unlock(&lock);
}
static void wait_for(int n) {
    pthread_mutex_lock(&lock);
    while (step < n) pthread_cond_wait(&changed, &lock);
    pthread_mutex_unlock(&lock);
}
static void *other_thread(void *arg) {
    (void)arg;
    pthread_setspecific(key, (void *)1);
    reach(1);
    wait_for(2);  // the key was deleted and made anew
    old_value = pthread_getspecific(key);
    return NULL;
}

int main(void) {
    pthread_t t;
    if (pthread_key_create(&key, NULL)) return 2;
    const pthread_key_t first = key;
    pthread_setspecific(key, (void *)2);
    pthread_create(&t, NULL, other_thread, NULL);
    wait_for(1);
    if (pthread_key_delete(key) || pthread_key_create(&key, NULL)) return 2;
    void *const mine = pthread_getspecific(key);
    reach(2);
    pthread_join(t, NULL);
    printf("key %lu, then %lu: values %p here, %p in the other thread (want: the same key, no values)\n", first, key, mine, old_value);
    return key != first || mine || old_value;
}
