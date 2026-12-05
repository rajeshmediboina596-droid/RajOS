# Phase 7: Kernel internals and debugging

## Safe experiments

The Phase 7 demo is a user-space program, not a kernel modification. It
creates a child process that blocks on a pipe, reads the child's state from
`/proc/<pid>/status`, and then lets the child write to a private anonymous
mapping. After `waitpid`, the parent verifies its mapping still contains its
original value. This demonstrates process lifecycle and copy-on-write
behavior without changing the scheduler or memory-management code.

The same program starts four pthreads that increment a shared counter under a
mutex. The observed value is 40,000. This is a small synchronization
experiment; it does not demonstrate kernel spinlocks or atomic operations.

## Build and run

Build the cross-compiled program and its ext2 test disk:

```sh
bash scripts/build-kernel-internals-demo.sh
```

Boot the disposable Buildroot guest with the test disk attached:

```sh
MODULE_DISK="$HOME/buildroot-output/rajos-qemu-external/images/rajos-internals.ext2" \
  bash scripts/qemu-buildroot-boot.sh
```

At the guest root prompt:

```sh
mkdir -p /mnt/internals
mount -t ext2 /dev/vdb /mnt/internals
strace -f -o /tmp/rajos.trace /mnt/internals/kernel_internals_demo
grep clone /tmp/rajos.trace | head -n 2
grep mmap /tmp/rajos.trace | head -n 2
grep wait4 /tmp/rajos.trace | head -n 1
grep futex /tmp/rajos.trace | head -n 2
head -n 6 /proc/interrupts
poweroff
```

The guest ran Linux 6.18.66 and strace 7.3. The demo reported the child
sleeping while blocked, confirmed the parent's mapping was unchanged after
the child's write, and passed the mutex counter check. The captured trace
included `clone` (the process-creation syscall used by this libc's `fork`
wrapper), anonymous `mmap`, `wait4`, and `futex` activity. The test trace file
is in the guest's temporary `/tmp`; it is not present on the host after
poweroff. A sanitized serial excerpt is in
[`../../logs/qemu-v6.18.66-kernel-internals.log`](../../logs/qemu-v6.18.66-kernel-internals.log).

`/proc/interrupts` showed CPU0 interrupt counters, including timer, serial,
and virtio devices. This is a counter snapshot, not an interrupt trace.
`CONFIG_FTRACE` and `CONFIG_DEBUG_FS` were not enabled in the tested kernel,
so ftrace was unavailable. `strace` observes system calls at the user/kernel
boundary; it does not expose internal kernel execution.

## Source and concepts

In the matching Linux v6.18.66 source tree, `kernel/fork.c` contains
`copy_process` and the fork implementation; `arch/x86/entry/syscall_64.c`
contains `do_syscall_64`; `mm/memory.c` contains `do_wp_page` and
`wp_page_copy`; and `arch/x86/kernel/irq.c` and `kernel/irq/handle.c`
contain interrupt dispatch paths. These are reading references only; this
phase changed none of those core paths.

For further reading, see the kernel documentation in
`Documentation/core-api/printk-basics.rst`,
`Documentation/locking/mutex-design.rst`,
`Documentation/locking/spinlocks.rst`, and
`Documentation/trace/ftrace.rst`.
