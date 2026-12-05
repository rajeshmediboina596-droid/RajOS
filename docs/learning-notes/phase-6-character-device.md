# Phase 6: Bounded in-memory character device

## Design

[`../../drivers/memdev/rajos_memdev.c`](../../drivers/memdev/rajos_memdev.c)
implements one dynamically numbered character device named
`/dev/rajos_memdev`. `alloc_chrdev_region` reserves a major/minor number,
`cdev_add` connects that number to the driver's `file_operations`, and
`device_create` asks devtmpfs to create the device node. The major number is
assigned at load time; do not rely on the observed number being stable.

The device stores at most 256 bytes in kernel memory. Reads and writes use
the file position, so `lseek` can rewind or overwrite existing data. Writes
may append at the end but cannot create holes. Oversized writes are limited
to the remaining capacity, and a later write at capacity returns `ENOSPC`.
The shared buffer is protected by a mutex. User pointers are accessed only
with `copy_to_user` and `copy_from_user`; writes first copy to a temporary
buffer so a bad user pointer cannot partially alter device contents.

Initialization unwinds the character-device number and `cdev` if class or
device creation fails. Unloading removes the device node and class, deletes
the `cdev`, and releases the number. The module does not access hardware or
allocate external resources.

## Build

The module is built against the same Linux 6.18.66 Buildroot kernel tree
used by the QEMU guest. The build requires `CONFIG_MODULES=y`,
`CONFIG_DEVTMPFS=y`, and the generated `Module.symvers`. The script also
cross-compiles the user-space test with Buildroot's target compiler and
places both artifacts on a 16 MiB ext2 disk:

```sh
bash scripts/build-memdev-module.sh
```

The test program in [`../../tests/memdev_test.c`](../../tests/memdev_test.c)
checks a read/write round trip, EOF behavior, inaccessible user pointers,
rejection of writes that create gaps, the 256-byte limit, and `ENOSPC`.

## QEMU test

Attach the generated test disk to the isolated Buildroot guest:

```sh
MODULE_DISK="$HOME/buildroot-output/rajos-qemu-external/images/rajos-memdev.ext2" \
  bash scripts/qemu-buildroot-boot.sh
```

At the root login prompt:

```sh
mkdir -p /mnt/memdev
mount -t ext2 /dev/vdb /mnt/memdev
insmod /mnt/memdev/rajos_memdev.ko
ls -l /dev/rajos_memdev
grep rajos_memdev /proc/devices
/mnt/memdev/memdev_test
rmmod rajos_memdev
test ! -e /dev/rajos_memdev && echo DEVICE_NODE_REMOVED
dmesg | grep rajos_memdev
poweroff
```

The observed guest ran Linux 6.18.66. It created a character node with
dynamic major 250, passed every test in `memdev_test`, removed the node on
module unload, and logged registration/unregistration. QEMU used TCG,
disabled networking, and snapshot mode. The captured serial excerpt is
[`../../logs/qemu-v6.18.66-memdev.log`](../../logs/qemu-v6.18.66-memdev.log).
