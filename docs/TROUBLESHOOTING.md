# Troubleshooting

## Buildroot rejects the environment or uses an unexpected tool

Run builds inside Ubuntu, not Windows PowerShell. Windows paths imported
into WSL can cause Buildroot's host dependency checks to fail. For the
documented Buildroot build, use the Linux-only path:

```sh
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
```

Keep Buildroot source and output under `$HOME`; the RAJOS checkout may
remain under `/mnt/c`.

## Build fails from memory pressure

The tested WSL environment exposed 3.5 GiB of memory. Buildroot was built
with `-j1`; the kernel cross-build used `JOBS=2`. Close other large builds
and reduce parallelism before retrying. Do not remove compiler or
configuration checks to get a partial build.

## QEMU says an image is missing

The boot scripts validate their expected files before launching QEMU:

- Buildroot: `images/bzImage` and `images/rootfs.ext2` under
  `$BUILDROOT_OUTPUT`.
- ARM64: `arch/arm64/boot/Image` under `$ARM64_OUTPUT`.
- Modules: an ext2 disk image passed in `MODULE_DISK`.

Check that the environment variable points to the same output directory
used by the build. See [`BUILD_AND_BOOT.md`](BUILD_AND_BOOT.md) for defaults.

## QEMU boots but the console looks blank

Use the supplied script from Ubuntu and keep the terminal attached to
stdio. The guest is text-only; it uses a serial console, no graphical
display, and no network device. Wait for the Buildroot login prompt. For
automated smoke tests, use `scripts/test-arm64-qemu.sh`, which checks the
serial PASS marker and powers off cleanly.

## `insmod` reports an invalid module format

Modules must be built against the exact kernel that is running. For the
Buildroot guest, use `scripts/build-hello-module.sh` or
`scripts/build-memdev-module.sh`; these use Buildroot's Linux build tree,
`Module.symvers`, and target compiler. Compare `uname -r` in the guest with
the module `vermagic`. Do not build these modules against a different
upstream checkout and assume the result is compatible.

## The module test disk is not `/dev/vdb`

QEMU uses `/dev/vda` for the root filesystem and attaches the optional
module disk as a second virtio drive. Confirm `/dev/vdb` exists (for
example, with `ls -l /dev/vdb`); mount its ext2 filesystem before running
`insmod`. `-snapshot` discards guest writes when QEMU exits.

## ARM64 build works, but does not boot on a board

The ARM64 QEMU test uses the generic `virt` machine, not a Rockchip board.
An ARM64 `Image` or a QEMU `virt` boot does not prove that the correct
board DTB, bootloader, firmware, or storage layout is present.

For the Axon-specific version and source limitations, read
[`learning-notes/phase-11-vicharak-axon.md`](learning-notes/phase-11-vicharak-axon.md).
The Axon DTS says `VO.2`, while Vicharak's current downloads include V0.3
hardware files. No physical revision was verified. Do not flash or boot
the generated artifacts on a board based only on this compile result.

## A test fails after a source or toolchain update

Confirm the kernel version, exact source commit, configuration, compiler,
and output directory recorded for that test. Kernel modules and
configuration-dependent tests are version-sensitive. Run the smallest
matching test script and inspect its committed log before changing
configuration or source.
