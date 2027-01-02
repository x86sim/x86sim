// Build: clang -target arm64-apple-ios17.0-simulator -O1 -o purgeable.sim purgeable.c   (with the simulator SDK)
// Run: x86sim --phone NAME spawn tests/arm64/purgeable.sim   (PASS / FAIL, 20 s)
// Purgeable memory as ImageIO (mmap) and SQLite (mach_vm_allocate) use it (linux/arm64jit/purgeable.cpp): volatile memory may lose its pages, but only if the program is told
// (VM_PURGABLE_EMPTY). Memory that is wanted back at once, that is not volatile, that was freed and mapped again, or that another mapping
// shares keeps its bytes. Passes on macOS too, where the kernel purges only when it needs room (said in the output).
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>

#define SIZE (1 << 20)
static int failures;
#define CHECK(c) do { if (!(c)) { printf("line %d: %s\n", __LINE__, #c); failures++; } } while (0)

static char *map(int fill)
{
	char *p = mmap(NULL, SIZE, PROT_READ | PROT_WRITE, MAP_ANON | MAP_SHARED, VM_MAKE_TAG(VM_MEMORY_IMAGEIO) | VM_FLAGS_PURGABLE, 0);
	CHECK(p != MAP_FAILED);
	memset(p, fill, SIZE);
	return p;
}

static char *allocate(int fill)
{
	mach_vm_address_t a = 0;
	CHECK(mach_vm_allocate(mach_task_self(), &a, SIZE, VM_FLAGS_ANYWHERE | VM_FLAGS_PURGABLE | VM_MAKE_TAG(VM_MEMORY_SQLITE)) == KERN_SUCCESS);
	memset((char *)(uintptr_t)a, fill, SIZE);
	return (char *)(uintptr_t)a;
}

static int set(char *p, int state)
{
	CHECK(vm_purgable_control(mach_task_self(), (vm_address_t)p, VM_PURGABLE_SET_STATE, &state) == KERN_SUCCESS);
	return state & VM_PURGABLE_STATE_MASK;
}

static int all(const char *p, int v)
{
	for (size_t i = 0; i < SIZE; i++)
		if (p[i] != v) return 0;
	return 1;
}

int main(void)
{
	// First of all: shared memory from before a fork belongs to both processes, and is never emptied here
	char *in_child = map(7);

	// a child marks the parent's memory: the parent, which never did, keeps it
	pid_t pid = fork();
	if (pid == 0) {
		int state = VM_PURGABLE_VOLATILE;
		vm_purgable_control(mach_task_self(), (vm_address_t)in_child, VM_PURGABLE_SET_STATE, &state);
		_exit(0);
	}
	waitpid(pid, NULL, 0);

	char *kept = map(1), *back = map(2), *gone = map(3), *freed = map(4), *shared = map(5), *again;
	char *cache = allocate(9), *cache_kept = allocate(10), *cache_freed = allocate(11), *cache_again;

	CHECK(set(back, VM_PURGABLE_VOLATILE) == VM_PURGABLE_NONVOLATILE);
	CHECK(set(back, VM_PURGABLE_NONVOLATILE) != VM_PURGABLE_EMPTY && all(back, 2));
	set(freed, VM_PURGABLE_VOLATILE);
	CHECK(munmap(freed, SIZE) == 0);
	again = mmap(freed, SIZE, PROT_READ | PROT_WRITE, MAP_ANON | MAP_SHARED | MAP_FIXED, -1, 0);
	CHECK(again == freed);
	memset(again, 6, SIZE);

	set(cache_kept, VM_PURGABLE_VOLATILE);
	CHECK(set(cache_kept, VM_PURGABLE_NONVOLATILE) != VM_PURGABLE_EMPTY && all(cache_kept, 10));
	set(cache_freed, VM_PURGABLE_VOLATILE);
	CHECK(mach_vm_deallocate(mach_task_self(), (mach_vm_address_t)(uintptr_t)cache_freed, SIZE) == KERN_SUCCESS);
	cache_again = mmap(cache_freed, SIZE, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE | MAP_FIXED, -1, 0);
	CHECK(cache_again == cache_freed);
	memset(cache_again, 12, SIZE);

	memory_object_size_t size = SIZE;
	mach_port_t entry = MACH_PORT_NULL;
	CHECK(mach_make_memory_entry_64(mach_task_self(), &size, (memory_object_offset_t)(uintptr_t)shared, VM_PROT_READ | VM_PROT_WRITE, &entry, MACH_PORT_NULL) == KERN_SUCCESS);
	set(shared, VM_PURGABLE_VOLATILE);

	CHECK(set(gone, VM_PURGABLE_VOLATILE) == VM_PURGABLE_NONVOLATILE);
	CHECK(set(cache, VM_PURGABLE_VOLATILE) == VM_PURGABLE_NONVOLATILE);

	sleep(18);
	CHECK(all(kept, 1));
	CHECK(all(back, 2));
	CHECK(all(again, 6));
	CHECK(all(in_child, 7));
	CHECK(all(cache_kept, 10));
	CHECK(all(cache_again, 12));
	int old = set(shared, VM_PURGABLE_NONVOLATILE);
	CHECK(old == VM_PURGABLE_EMPTY || all(shared, 5));
	old = set(gone, VM_PURGABLE_NONVOLATILE);
	int purged = old == VM_PURGABLE_EMPTY;
	printf("volatile for 18 s: %s\n", old == VM_PURGABLE_EMPTY ? "purged" : "kept");
	CHECK(all(gone, old == VM_PURGABLE_EMPTY ? 0 : 3));
	memset(gone, 8, SIZE);
	old = set(cache, VM_PURGABLE_NONVOLATILE);
	purged += old == VM_PURGABLE_EMPTY;
	printf("allocated, volatile for 18 s: %s\n", old == VM_PURGABLE_EMPTY ? "purged" : "kept");
	CHECK(all(cache, old == VM_PURGABLE_EMPTY ? 0 : 9));
	sleep(12);
	CHECK(all(gone, 8));  // wanted again: not purged any more

	// x86Sim empties such memory after 10 s: if it did not, the checks above showed nothing (every simulator process has this variable there)
	if (getenv("X86SIM_A64_LOG")) CHECK(purged == 2);

	puts(failures ? "FAIL" : "PASS");
	return failures != 0;
}
