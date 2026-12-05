# Build and boot RAJOS

This guide reproduces the primary supported result: a Buildroot Linux system
booted in QEMU. All guest tests are disposable; QEMU uses TCG, has networking
disabled, and runs with snapshot mode. Do not use these instructions to
flash a physical board.

## Tested environment

- Ubuntu 24.04 LTS, including WSL2.
- Linux sources and build outputs on the WSL/Linux filesystem.
- QEMU 8.2.2.
- Buildroot 2026.11 at `fdd5941e9753447802dc5fdcd67da3fc31f86659`.
- Kernel 6.18.66; Bootlin x86_64 glibc external toolchain
  2026.08-1 (GCC 15.3.0).

The original host had 3.5 GiB of memory visible in WSL. Use one Buildroot
job and avoid running large builds concurrently.

## Prerequisites

In Ubuntu, install the build and QEMU dependencies:

```sh
sudo apt-get update
sudo apt-get install build-essential bc bison flex libelf-dev \
  libncurses-dev libssl-dev dwarves git cpio rsync python3 file \
  wget curl xz-utils unzip ca-certificates qemu-system-x86 qemu-utils \
  busybox-static
```

Use your own checkout path if it differs from the original Windows-mounted
path below. Keep Buildroot's downloaded source and output under `$HOME`,
not under `/mnt/c`.

```sh
export RAJOS_DIR=/mnt/c/projectss/RajOS
export BUILDROOT_DIR="$HOME/src/buildroot"
export BUILDROOT_OUTPUT="$HOME/buildroot-output/rajos-qemu-external"
mkdir -p "$HOME/src"
```

## Build the primary x86_64 guest

Clone the tested Buildroot release and select the committed RAJOS config:

```sh
git clone --depth 1 --branch 2026.11 \
  https://github.com/buildroot/buildroot.git "$BUILDROOT_DIR"
git -C "$BUILDROOT_DIR" rev-parse HEAD
```

The expected commit is
`fdd5941e9753447802dc5fdcd67da3fc31f86659`. Buildroot verifies source
downloads using its configured hashes; do not disable those checks.
Configure and build:

```sh
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
cd "$BUILDROOT_DIR"
make O="$BUILDROOT_OUTPUT" \
  BR2_DEFCONFIG="$RAJOS_DIR/configs/buildroot/rajos_x86_64_defconfig" \
  defconfig
make O="$BUILDROOT_OUTPUT" -j1
```

The build produces `images/bzImage` and `images/rootfs.ext2`. Buildroot
compiles Linux 6.18.66 and a BusyBox user space, using the configured
Bootlin external toolchain.

## Boot and check the guest

Return to the RAJOS checkout:

```sh
cd "$RAJOS_DIR"
BUILDROOT_OUTPUT="$BUILDROOT_OUTPUT" \
  bash scripts/qemu-buildroot-boot.sh
```

At the `buildroot login:` prompt, enter `root`; the test image's root
password is empty. Check the kernel and user identity, then shut down:

```sh
uname -r
id
poweroff
```

Expected kernel release: `6.18.66`. The boot log is
[`../logs/qemu-v6.18.66-buildroot-shell.log`](../logs/qemu-v6.18.66-buildroot-shell.log).
The script runs QEMU's `pc` machine with TCG, 512 MiB RAM, one CPU, a virtio
root disk, no NIC, serial I/O, and `-snapshot`.

## Re-run the focused tests

The committed scripts build and test each learning component against its
matching kernel:

| Test | Command | Evidence |
| --- | --- | --- |
| Initramfs boot | `bash scripts/build-initramfs.sh` then `bash scripts/qemu-boot.sh` | [`qemu-v6.18.66-initramfs-boot.log`](../logs/qemu-v6.18.66-initramfs-boot.log) |
| Load/unload hello module | Build and attach the disk using the commands below. | [`qemu-v6.18.66-hello-module.log`](../logs/qemu-v6.18.66-hello-module.log) |
| Character device | Build and attach the disk using the commands below. | [`qemu-v6.18.66-memdev.log`](../logs/qemu-v6.18.66-memdev.log) |
| ARM64 QEMU boot | `bash scripts/test-arm64-qemu.sh` after the ARM64 build below | [`qemu-v6.18.66-arm64.log`](../logs/qemu-v6.18.66-arm64.log) |
| Device Tree overlay | `ARM64_OUTPUT="$HOME/build-linux-arm64" bash scripts/test-qemu-dt-experiment.sh` | [`qemu-v6.18.66-dt-experiment.log`](../logs/qemu-v6.18.66-dt-experiment.log) |

From the RAJOS checkout, build and attach each optional module disk:

```sh
bash scripts/build-hello-module.sh
MODULE_DISK="$BUILDROOT_OUTPUT/images/rajos-module.ext2" \
  BUILDROOT_OUTPUT="$BUILDROOT_OUTPUT" bash scripts/qemu-buildroot-boot.sh

bash scripts/build-memdev-module.sh
MODULE_DISK="$BUILDROOT_OUTPUT/images/rajos-memdev.ext2" \
  BUILDROOT_OUTPUT="$BUILDROOT_OUTPUT" bash scripts/qemu-buildroot-boot.sh
```

For module and user-space test instructions, including commands run inside
the guest, see the [hello module](learning-notes/phase-5-kernel-module.md),
[character device](learning-notes/phase-6-character-device.md), and
[kernel internals](learning-notes/phase-7-kernel-internals.md) notes.

## Optional ARM64 cross-build

Install the cross-compiler and AArch64 QEMU:

```sh
sudo apt-get install gcc-aarch64-linux-gnu libc6-dev-arm64-cross \
  qemu-system-arm
```

If Linux v6.18.66 is not already checked out:

```sh
git clone --depth 1 --branch v6.18.66 \
  https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git \
  "$HOME/src/linux"
```

Create a separate clean worktree and build the kernel and DTBs:

```sh
git -C "$HOME/src/linux" worktree add --detach \
  "$HOME/src/linux-arm64" v6.18.66
LINUX_DIR="$HOME/src/linux-arm64" JOBS=2 \
  bash "$RAJOS_DIR/scripts/build-arm64-kernel.sh"
bash "$RAJOS_DIR/scripts/test-arm64-qemu.sh"
```

This tests the generic `virt` machine only. It does not emulate or validate
the Vicharak Axon. See the [ARM64 build note](learning-notes/phase-9-arm64-cross-compilation.md).

## Vicharak Axon scope

The Axon profile build is documented separately in the
[Phase 11 note](learning-notes/phase-11-vicharak-axon.md). The vendor
source required the tracked IMX519 syntax patch; the build produced kernel,
DTB, modules, and a FAT/extlinux boot partition. This is compile/package
evidence only. The physical board revision is unverified, the vendor U-Boot
source link was unavailable during research, and no board was flashed or
booted.
