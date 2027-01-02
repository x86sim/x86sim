// Build: clang -target arm64-apple-ios17.0-simulator -O1 -o purgeable.sim purgeable.c   (with the simulator SDK)
// Run: x86sim --phone NAME spawn tests/arm64/purgeable.sim   (PASS / FAIL, 20 s)
// Purgeable memory as ImageIO uses it (linux/arm64jit/purgeable.cpp): volatile memory may lose its pages, but only if the program is told
// (VM_PURGABLE_EMPTY). Memory that is wanted back at once, that is not volatile, that was freed and mapped again, or that another mapping
// shares keeps its bytes. Passes on macOS too, where the kernel purges only when it needs room (said in the output).
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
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
	char *kept = map(1), *back = map(2), *gone = map(3), *freed = map(4), *shared = map(5), *again, *in_child = map(7);

	CHECK(set(back, VM_PURGABLE_VOLATILE) == VM_PURGABLE_NONVOLATILE);
	CHECK(set(back, VM_PURGABLE_NONVOLATILE) != VM_PURGABLE_EMPTY && all(back, 2));
	CHECK(set(gone, VM_PURGABLE_VOLATILE) == VM_PURGABLE_NONVOLATILE);
	set(freed, VM_PURGABLE_VOLATILE);
	CHECK(munmap(freed, SIZE) == 0);
	again = mmap(freed, SIZE, PROT_READ | PROT_WRITE, MAP_ANON | MAP_SHARED | MAP_FIXED, -1, 0);
	CHECK(again == freed);
	memset(again, 6, SIZE);

	memory_object_size_t size = SIZE;
	mach_port_t entry = MACH_PORT_NULL;
	CHECK(mach_make_memory_entry_64(mach_task_self(), &size, (memory_object_offset_t)(uintptr_t)shared, VM_PROT_READ | VM_PROT_WRITE, &entry, MACH_PORT_NULL) == KERN_SUCCESS);
	set(shared, VM_PURGABLE_VOLATILE);

	// a child marks the parent's memory: the parent, which never did, keeps it
	pid_t pid = fork();
	if (pid == 0) {
		int state = VM_PURGABLE_VOLATILE;
		vm_purgable_control(mach_task_self(), (vm_address_t)in_child, VM_PURGABLE_SET_STATE, &state);
		_exit(0);
	}
	waitpid(pid, NULL, 0);

	sleep(18);
	CHECK(all(kept, 1));
	CHECK(all(back, 2));
	CHECK(all(again, 6));
	CHECK(all(in_child, 7));
	int old = set(shared, VM_PURGABLE_NONVOLATILE);
	CHECK(old == VM_PURGABLE_EMPTY || all(shared, 5));
	old = set(gone, VM_PURGABLE_NONVOLATILE);
	printf("volatile for 18 s: %s\n", old == VM_PURGABLE_EMPTY ? "purged" : "kept");
	CHECK(all(gone, old == VM_PURGABLE_EMPTY ? 0 : 3));
	memset(gone, 8, SIZE);
	sleep(12);
	CHECK(all(gone, 8));  // wanted again: not purged any more

	puts(failures ? "FAIL" : "PASS");
	return failures != 0;
}
