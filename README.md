# RAJOS

RAJOS is a learning-focused, custom Embedded Linux operating system built
around the upstream Linux kernel and a minimal user space. The goal is to
understand and demonstrate kernel configuration and builds, QEMU booting,
Buildroot, safe kernel-module and character-device development, ARM64
cross-compilation, and board-specific embedded Linux workflows.

RAJOS is not a kernel written from scratch or a production-ready
distribution. Work starts with a generic x86_64 system in QEMU; hardware
bring-up comes only after the relevant platform and recovery process are
verified.

## Project guide

- [`RAJOS_Project_Blueprint.md`](RAJOS_Project_Blueprint.md) is the project
  scope, learning roadmap, safety guidance, and milestone checklist.
- [`CLAUDE.md`](CLAUDE.md) describes the learning-first workflow expected
  from AI assistants working in this repository.
- [`docs/learning-notes/phase-0-environment.md`](docs/learning-notes/phase-0-environment.md)
  records the verified development environment.
- [`docs/learning-notes/phase-1-linux-source.md`](docs/learning-notes/phase-1-linux-source.md)
  records the selected Linux source and configuration.
- [`docs/learning-notes/phase-2-kernel-build.md`](docs/learning-notes/phase-2-kernel-build.md)
  records the first kernel build.
- [`docs/learning-notes/phase-3-qemu-boot.md`](docs/learning-notes/phase-3-qemu-boot.md)
  records the first QEMU boot.
- [`docs/learning-notes/phase-4-buildroot.md`](docs/learning-notes/phase-4-buildroot.md)
  records the Buildroot image and shell boot.
- [`docs/learning-notes/phase-5-kernel-module.md`](docs/learning-notes/phase-5-kernel-module.md)
  records the first loadable module and QEMU test.
- [`docs/learning-notes/phase-6-character-device.md`](docs/learning-notes/phase-6-character-device.md)
  records the bounded character device and its user-space tests.
- [`docs/learning-notes/phase-7-kernel-internals.md`](docs/learning-notes/phase-7-kernel-internals.md)
  records safe process, memory, concurrency, and syscall-tracing experiments.
- [`docs/learning-notes/phase-8-kernel-customization.md`](docs/learning-notes/phase-8-kernel-customization.md)
  records the kernel-config export customization and QEMU before/after test.
- [`docs/learning-notes/phase-9-arm64-cross-compilation.md`](docs/learning-notes/phase-9-arm64-cross-compilation.md)
  records the AArch64 cross-build and QEMU `virt` boot.
- [`docs/learning-notes/phase-10-uboot-device-tree.md`](docs/learning-notes/phase-10-uboot-device-tree.md)
  records the U-Boot/Device Tree study and emulator-only overlay test.
- [`docs/learning-notes/phase-11-vicharak-axon.md`](docs/learning-notes/phase-11-vicharak-axon.md)
  records the Vicharak Axon vendor-kernel build and its revision and boot
  limitations.

## Current status

**Phases 7–11 complete.** The Linux 6.18.66 Buildroot guest now includes
`strace` and a user-space experiment that demonstrated process state,
copy-on-write memory, and mutex-protected threads. QEMU tracing captured
clone, mmap, wait, and futex syscalls; `/proc/interrupts` was inspected as a
counter snapshot. Kernel ftrace/debugfs were not enabled, and no core
scheduler or memory-management code was changed. Phase 8 enables the
compressed kernel configuration at `/proc/config.gz`; QEMU confirmed the
file was absent before the change and accessible afterward. The v6.18.66
kernel was cross-compiled for AArch64 and booted under QEMU's `virt` machine.
Phase 10 traced QEMU's GPIO key from its Device Tree node to the Linux
`gpio-keys` driver and verified a `status = "disabled"` overlay using
baseline and modified QEMU boots. The PL011 console and ARM64 init test
continued to work. No physical-board testing has been done.

Phase 11 selected Vicharak Axon (RK3588) and reproduced the vendor's Linux
6.1 `rk3588_axon.mk` profile with Clang 17.0.3. The Image, Axon DTB, module
archive, and FAT16/extlinux boot partition were verified. A tracked,
minimal IMX519 case-scope patch was needed because the pinned, unmodified
vendor source does not compile with its selected Clang toolchain. The DTS
model labels the Linux target `VO.2`, while current official downloads also
publish V0.3 files; no physical board revision was verified. This is
compile-and-package evidence only: no QEMU Axon boot, U-Boot build, flashing,
or physical-board test was performed. See
`docs/learning-notes/phase-11-vicharak-axon.md` and
`logs/vicharak-axon-kernel-build.log`.

## Learning and safety principles

- Work in small, explainable steps; understand changes before applying them.
- Start with QEMU rather than modifying the host's production kernel.
- Test against the exact kernel and tool versions being documented.
- Do not access arbitrary physical memory or hardware registers in
  educational drivers.
- Do not flash a board without confirming its exact revision and documented
  recovery procedure.
- Distinguish observed test results from expected results, and state hardware
  limitations honestly.

## Planned milestones

1. Confirm the development environment and initialize the project workflow.
2. Select and record a Linux source version and inspect its layout.
3. Configure and compile an x86_64 kernel.
4. Boot the kernel in QEMU and capture reproducible evidence.
5. Build a minimal Buildroot system and boot to a shell.
6. Develop and test a bounded, safe character-device driver.
7. Explore kernel internals and debugging with small, safe experiments.
8. Document kernel customization and ARM64 cross-compilation.
9. Study U-Boot and Device Tree using a safe emulator-only experiment.
10. Research and reproduce a build for a specifically verified Vicharak
   board and hardware revision.
11. Assemble the portfolio release and reproducible project guide.

See the blueprint for detailed exit criteria and testing requirements.

## Repository contents

```text
RAJOS/
├── CLAUDE.md
├── RAJOS_Project_Blueprint.md
├── README.md
├── .gitignore
├── configs/
│   ├── buildroot/
│   │   └── rajos_x86_64_defconfig
│   ├── kernel/
│   │   └── x86_64_defconfig
│   └── qemu/
│       ├── disable-gpio-keys.dtso
│       └── init
├── drivers/
│   ├── hello/
│   │   ├── Makefile
│   │   └── rajos_hello.c
│   └── memdev/
│       ├── Makefile
│       ├── rajos_memdev.c
│       └── rajos_memdev.h
├── logs/
│   ├── vicharak-axon-kernel-build.log
│   ├── qemu-v6.18.66-buildroot-shell.log
│   ├── qemu-v6.18.66-hello-module.log
│   ├── qemu-v6.18.66-memdev.log
│   ├── qemu-v6.18.66-kernel-internals.log
│   ├── qemu-v6.18.66-ikconfig-proc.log
│   ├── qemu-v6.18.66-arm64.log
│   ├── qemu-v6.18.66-dt-experiment.log
│   ├── kernel-v6.18.66-arm64-build.log
│   ├── kernel-v6.18.66-x86_64-build.log
│   └── qemu-v6.18.66-initramfs-boot.log
├── scripts/
│   ├── build-initramfs.sh
│   ├── build-hello-module.sh
│   ├── build-kernel-internals-demo.sh
│   ├── build-arm64-kernel.sh
│   ├── test-arm64-qemu.sh
│   ├── test-qemu-dt-experiment.sh
│   ├── build-memdev-module.sh
│   ├── qemu-buildroot-boot.sh
│   └── qemu-boot.sh
├── patches/
│   └── vicharak-axon/
│       └── 0001-imx519-case-scope.patch
├── tests/
│   ├── memdev_test.c
│   ├── kernel_internals_demo.c
│   └── arm64_qemu_init.c
└── docs/
    └── learning-notes/
        ├── phase-0-environment.md
        ├── phase-1-linux-source.md
        ├── phase-2-kernel-build.md
        ├── phase-3-qemu-boot.md
        ├── phase-4-buildroot.md
        ├── phase-5-kernel-module.md
        ├── phase-6-character-device.md
        ├── phase-7-kernel-internals.md
        ├── phase-8-kernel-customization.md
        ├── phase-9-arm64-cross-compilation.md
        ├── phase-10-uboot-device-tree.md
        └── phase-11-vicharak-axon.md
```

Generated build trees, downloaded upstream source, binaries, and
machine-specific secrets should not be committed. Project configurations,
scripts, tests, documentation, and verified logs should be added deliberately
as their milestones are reached.
