# Phase 3: boot the kernel in QEMU

## Test setup

The kernel was booted with a small initramfs containing Ubuntu's static
BusyBox binary and a project `/init` script. An initramfs is a temporary
root filesystem loaded into memory with the kernel; it lets us check the
boot path without disks or Buildroot.

The kernel configuration has the required initramfs, gzip, devtmpfs,
procfs, sysfs, and 8250 serial-console options enabled. The init script
mounts procfs and sysfs, prints a marker and `uname -r`, then powers off.
This is a non-interactive smoke test, not yet the usable RAJOS shell
expected from the Buildroot phase.

## Reproduce

The scripts expect Ubuntu WSL, static BusyBox, the built kernel in
`~/src/linux`, and QEMU on `PATH`.

```sh
cd /mnt/c/projectss/RajOS
bash scripts/build-initramfs.sh
bash scripts/qemu-boot.sh
```

By default, the initramfs is written to
`~/rajOS-initramfs.cpio.gz`. Set `INITRAMFS` to use a different archive,
or `LINUX_DIR` to use a different kernel checkout. The QEMU command uses
the `pc` machine, TCG emulation, 512 MiB RAM, one vCPU, a serial console,
and `rdinit=/init`. It has no disk and explicitly disables networking.

## Observed result

| Item | Observed value |
| --- | --- |
| QEMU | 8.2.2 |
| Static BusyBox | 1.36.1 (`busybox-static` 1:1.36.1-6ubuntu3.1) |
| Kernel | Linux 6.18.66 |
| Initramfs | 1.1 MiB compressed; SHA-256 `ada54f0c904f85d4a4c83a05dab1ef37fc5a97b3c66060c01bd3242af669849c` |
| Console log | [`../../logs/qemu-v6.18.66-initramfs-boot.log`](../../logs/qemu-v6.18.66-initramfs-boot.log) |

The guest reached `/init`, printed:

```text
[RAJOS] initramfs reached /init
[RAJOS] kernel version: 6.18.66
[RAJOS] initramfs smoke test passed
```

It then powered down cleanly. The boot log also records that the optional
wireless regulatory database was unavailable; this test has no wireless
hardware or firmware and does not depend on that database. The kernel
builder identity in the committed console log is redacted.

This verifies a QEMU boot into the test initramfs. It does not verify a
Buildroot root filesystem, interactive login, or physical hardware.
