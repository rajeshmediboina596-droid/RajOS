# Phase 5: First loadable kernel module

## What the module demonstrates

[`../../drivers/hello/rajos_hello.c`](../../drivers/hello/rajos_hello.c)
is a deliberately small, log-only module. `module_init` registers the
initialization function, which emits a message when the kernel loads the
module. `module_exit` registers the cleanup function, which emits a message
when the module is removed. The module allocates no resources, so there are
no additional cleanup steps. `MODULE_LICENSE("GPL")` supplies the required
license metadata.

This is a loadable module, not built-in kernel code: it can be inserted and
removed while the system is running. It does not access hardware or expose
any device interface.

## Build against the exact kernel

The Buildroot kernel build tree is Linux 6.18.66, with `CONFIG_MODULES=y`,
`CONFIG_MODULE_UNLOAD=y`, and a generated `Module.symvers`. Build the
external module and a small ext2 disk image from the project root:

```sh
bash scripts/build-hello-module.sh
```

The script uses Buildroot's `host/bin/x86_64-linux-` compiler wrapper,
copies the module sources to the Linux-side Buildroot output tree, and
invokes Kbuild with that exact kernel build tree. Keeping generated module
files on the WSL Linux filesystem avoids timestamp skew from building on
the Windows-mounted project directory. It stages the resulting
`rajos_hello.ko` in `images/rajos-module.ext2`, a 16 MiB ext2 image.

The built module's `vermagic` is `6.18.66 SMP preempt mod_unload`, matching
the running kernel. The source and build products stay separate; the module
binary and generated filesystem image are not committed.

## Load and unload in QEMU

Attach the module disk to the existing isolated QEMU boot:

```sh
MODULE_DISK="$HOME/buildroot-output/rajos-qemu-external/images/rajos-module.ext2" \
  bash scripts/qemu-buildroot-boot.sh
```

At the root login prompt, mount the second virtio disk and test the module:

```sh
mkdir -p /mnt/modules
mount -t ext2 /dev/vdb /mnt/modules
insmod /mnt/modules/rajos_hello.ko
grep '^rajos_hello ' /proc/modules
dmesg | grep rajos_hello
rmmod rajos_hello
grep '^rajos_hello ' /proc/modules || echo MODULE_UNLOADED
dmesg | grep rajos_hello
poweroff
```

QEMU runs with TCG, no network device, and snapshot mode. The test booted
Linux 6.18.66, showed the module in `/proc/modules` after `insmod`, printed
both `rajos_hello: loaded` and `rajos_hello: unloaded` in the kernel log,
and showed `MODULE_UNLOADED` after `rmmod`. The kernel's
`loading out-of-tree module taints kernel` message is expected for an
external module and is not a load failure.

The selected serial output is recorded in
[`../../logs/qemu-v6.18.66-hello-module.log`](../../logs/qemu-v6.18.66-hello-module.log).
