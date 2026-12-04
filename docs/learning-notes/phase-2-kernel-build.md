# Phase 2: compile the x86_64 kernel

## Build inputs

- Linux stable tag: `v6.18.66`
- Source commit: `2c7bb1d0212c23234a9f85123eb7a36eecc76776`
- Configuration: [`../../configs/kernel/x86_64_defconfig`](../../configs/kernel/x86_64_defconfig)
- Compiler: GCC 13.3.0
- Build tool: GNU Make 4.3
- Build parallelism: 2 jobs
- Build log: [`../../logs/kernel-v6.18.66-x86_64-build.log`](../../logs/kernel-v6.18.66-x86_64-build.log)

The saved configuration was compared byte-for-byte with the source
checkout's `.config` before and after the build.

## Command used

Run in Ubuntu WSL from the Linux source checkout:

```sh
cd ~/src/linux
make -j2
```

`make` reads `.config` and builds the configured kernel. `-j2` allows two
build jobs at once; it was kept low because WSL reported 3.5 GiB total
memory on this host. The full command output was saved to
`rajOS-kernel-build.log` in the source checkout. A copy is committed under
`logs/`; local absolute source paths have been replaced with
`<Linux-source>`.

## Observed result

The command exited successfully and ended with:

```text
Kernel: arch/x86/boot/bzImage is ready  (#1)
```

| Output | Observed value |
| --- | --- |
| Kernel version | `6.18.66` |
| Boot image | `arch/x86/boot/bzImage`, 14 MiB |
| Uncompressed kernel | `vmlinux`, 50 MiB |
| Boot image SHA-256 | `fa8251be67ff4c05a8c2b80aef0bc34a54bf63993c7db1e63d2b208fa448bc5d` |
| Build log | 3,990 lines |

These are build outputs only. The kernel has **not** been booted; image
creation does not prove that the kernel starts successfully in QEMU or on
physical hardware. The compiled files remain in the WSL source tree and
are not committed to this repository.

## Reproduce and verify

In the existing checkout, the saved baseline can be restored before
rebuilding:

```sh
cd ~/src/linux
cp /mnt/c/projectss/RajOS/configs/kernel/x86_64_defconfig .config
make -j2
test -s arch/x86/boot/bzImage
file arch/x86/boot/bzImage
sha256sum arch/x86/boot/bzImage
```

Builds may differ if the compiler, source, configuration, or build
environment changes. Record those inputs when updating this result.
