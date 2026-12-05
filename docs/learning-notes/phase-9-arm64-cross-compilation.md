# Phase 9: ARM64 cross-compilation

## Host and target

The build host is x86_64 Ubuntu 24.04 under WSL2. The target is 64-bit ARM
(AArch64), using Linux v6.18.66 at commit
`2c7bb1d0212c23234a9f85123eb7a36eecc76776`.

`ARCH=arm64` selects the kernel architecture. `CROSS_COMPILE=aarch64-linux-gnu-`
is a tool prefix: Kbuild appends tools such as `gcc`, `ld`, and `ar` to it.
The compiler runs on the x86_64 host but emits AArch64 code. Kbuild also
builds host-side tools with the host compiler.

The tested toolchain was Ubuntu's AArch64 GNU cross compiler, GCC 13.3.0,
with GNU binutils 2.42. QEMU 8.2.2 provided the ARM64 emulator. On Ubuntu,
the required packages are:

```sh
sudo apt-get install gcc-aarch64-linux-gnu libc6-dev-arm64-cross qemu-system-arm
```

## Build

Keep the ARM64 build out of the existing x86_64 in-tree build. Create a
detached worktree at the same Linux tag:

```sh
git -C "$HOME/src/linux" worktree add --detach \
  "$HOME/src/linux-arm64" v6.18.66
```

Then build the upstream `arm64_defconfig`, kernel image, and device trees:

```sh
LINUX_DIR="$HOME/src/linux-arm64" JOBS=4 \
  bash scripts/build-arm64-kernel.sh
```

The script uses `$HOME/build-linux-arm64` as a separate output directory,
checks the source version and compiler, and saves the build output log to
[`../../logs/kernel-v6.18.66-arm64-build.log`](../../logs/kernel-v6.18.66-arm64-build.log).
It produces `arch/arm64/boot/Image`, `vmlinux`, and compiled DTBs. Kernel
modules are not built or installed in this phase.

## QEMU boot

Run the ARM64 kernel on QEMU's generic `virt` board:

```sh
LINUX_DIR="$HOME/src/linux-arm64" \
  bash scripts/test-arm64-qemu.sh
```

The test script statically cross-compiles a small init program, packages it
with `/dev/console` using the kernel's `gen_init_cpio`, and boots with QEMU
TCG, a Cortex-A57 CPU, 512 MiB of RAM, and a PL011 serial console. The init
checks `uname`, prints the machine and kernel release, then powers QEMU off.
The QEMU run uses QEMU's generated virtual-machine DT; the separately built
DTBs are not a Vicharak board description.

## Observed result and limits

The `Image` was identified as an ARM64 boot executable with 4 KiB pages;
`vmlinux` was an AArch64 ELF. The recorded `Image` SHA-256 is
`3f07e33ed69fe1c285a7b26e3c72481751307ea1fbfd670d5791b828e76b0ba9`.
QEMU reported:

```text
[RAJOS] PASS: machine=aarch64 release=6.18.66
reboot: Power down
```

The complete emulator serial capture is
[`../../logs/qemu-v6.18.66-arm64.log`](../../logs/qemu-v6.18.66-arm64.log).
This verifies a generic ARM64 kernel boot in QEMU only. It does not verify a
physical board, board-specific firmware, or a Vicharak image.
