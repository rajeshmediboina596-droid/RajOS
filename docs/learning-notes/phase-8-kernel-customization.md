# Phase 8: Exporting the kernel configuration

## Customization

This phase enables the kernel's built-in configuration export:

```diff
-# CONFIG_IKCONFIG is not set
+CONFIG_IKCONFIG=y
+CONFIG_IKCONFIG_PROC=y
```

`CONFIG_IKCONFIG` embeds a compressed copy of the build configuration in the
kernel image. `CONFIG_IKCONFIG_PROC` exposes that copy as `/proc/config.gz`
when procfs is mounted. The option is read-only and helps inspect exactly
which kernel features were compiled in; it does not change scheduling,
memory management, or device behavior. A configuration can reveal enabled
features, so this is intended for the educational QEMU image, not as a
general recommendation to expose build details from production systems.

The initramfs test at [`../../configs/qemu/init`](../../configs/qemu/init)
checks that the exported file contains both expected settings and prints a
PASS marker. If the file is absent, it reports that explicitly.

## Build and test

Use the Linux v6.18.66 source checkout and the saved repository config:

```sh
export LINUX_DIR="$HOME/src/linux"
cp /mnt/c/projectss/RajOS/configs/kernel/x86_64_defconfig "$LINUX_DIR/.config"
make -C "$LINUX_DIR" -j2 olddefconfig
grep -E '^(CONFIG_IKCONFIG|CONFIG_IKCONFIG_PROC)=' "$LINUX_DIR/.config"
make -C "$LINUX_DIR" -j2

BUSYBOX=/bin/busybox bash scripts/build-initramfs.sh \
  "$HOME/phase8-initramfs.cpio.gz"
LINUX_DIR="$LINUX_DIR" \
INITRAMFS="$HOME/phase8-initramfs.cpio.gz" \
  bash scripts/qemu-boot.sh
```

QEMU runs the kernel with TCG, one CPU, no network, and the test initramfs.
The init script mounts procfs, checks the exported configuration, and powers
the VM off after the smoke test.

## Before and after

Before the customization, the saved kernel config had
`# CONFIG_IKCONFIG is not set`. Booting that Linux 6.18.66 kernel in QEMU
reported `/proc/config.gz` absent while the existing initramfs smoke test
passed. After enabling the two options, the kernel rebuilt successfully and
the same QEMU test printed:

```text
[RAJOS] PASS: kernel config is available at /proc/config.gz
[RAJOS] kernel version: 6.18.66
[RAJOS] initramfs smoke test passed
```

The committed serial excerpt records both observations in
[`../../logs/qemu-v6.18.66-ikconfig-proc.log`](../../logs/qemu-v6.18.66-ikconfig-proc.log).
This verifies the config export under QEMU; it does not claim a behavior
change on physical hardware.
