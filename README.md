# RAJOS

**A learning-focused Embedded Linux project built with Linux, Buildroot,
and QEMU.**

RAJOS documents the full path from kernel configuration and compilation to
a minimal user space, safe kernel-module experiments, ARM64 cross-builds,
and vendor-board build research. It uses existing Linux kernels; it is not
a kernel written from scratch or a production-ready distribution.

## Status

The Phase 12 documentation and reproducibility work is complete. A
[58-second demo video](docs/media/rajos-qemu-demo.mp4) is available; it is
a silent terminal-style rendering of a live QEMU serial session and
recorded test evidence, not a GUI screen capture.

| Area | Verified result |
| --- | --- |
| x86_64 system | Linux 6.18.66 and Buildroot 2026.11 booted to a BusyBox shell in QEMU 8.2.2. |
| Kernel drivers | A log-only module and bounded, mutex-protected character device were built and tested in the disposable QEMU guest. |
| ARM64 | Linux 6.18.66 was cross-compiled and booted on QEMU's generic `virt` machine. |
| Device Tree | A QEMU `virt` overlay disabled `gpio-keys`; the serial console and init test continued to pass. |
| Vicharak Axon | The Linux 6.1 vendor profile built kernel, DTB, modules, and a FAT/extlinux image with a tracked IMX519 syntax patch. Compile/package only; no board boot. |

The Axon DTS says `VO.2`, while current vendor downloads include V0.3
hardware files. No physical board revision was verified. No physical board
was flashed or tested.

## Quick start

The primary reproducible path is an Ubuntu 24.04 / WSL2 Buildroot build and
QEMU boot. Follow [`docs/BUILD_AND_BOOT.md`](docs/BUILD_AND_BOOT.md) for
dependencies, pinned source, toolchain, build commands, and test steps.

With the Buildroot output already built:

```sh
BUILDROOT_OUTPUT="$HOME/buildroot-output/rajos-qemu-external" \
  bash scripts/qemu-buildroot-boot.sh
```

The guest runs with TCG, no network device, and snapshot mode. At the serial
login prompt, use `root` with an empty password, check `uname -r` and `id`,
then run `poweroff`.

## Architecture

See the [architecture diagram](docs/ARCHITECTURE.md) for the x86_64 QEMU,
ARM64 QEMU, and compile-only Axon paths. Detailed commands and observed
results are linked below.

## What this project demonstrates

- Building Linux 6.18.66 for x86_64 and ARM64 with recorded configurations
  and toolchains.
- Creating and booting a minimal Buildroot/BusyBox system.
- Implementing a log-only module and a bounded character device using
  kernel-managed device numbers, `copy_to_user`/`copy_from_user`, and a
  mutex.
- Testing modules and user-space process, memory, and concurrency
  experiments in isolated QEMU guests.
- Tracing a QEMU peripheral from its Device Tree node to its Linux driver,
  then applying a Device Tree overlay in the emulator.
- Reproducing a Vicharak Axon vendor-kernel profile while documenting a
  required compatibility patch and unresolved hardware-revision details.

## Reproducibility and evidence

| Guide or evidence | Purpose |
| --- | --- |
| [`docs/BUILD_AND_BOOT.md`](docs/BUILD_AND_BOOT.md) | End-to-end Buildroot build, QEMU boot, and optional ARM64 workflow. |
| [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) | Common build, module, QEMU, and board-scope issues. |
| [`docs/media/rajos-qemu-demo.mp4`](docs/media/rajos-qemu-demo.mp4) | Silent 58-second terminal-style demo assembled from a live QEMU serial capture and recorded test logs. |
| [`docs/PORTFOLIO.md`](docs/PORTFOLIO.md) | Resume-ready project description, demo details, and optional narrated recording outline. |
| [`RAJOS_Project_Blueprint.md`](RAJOS_Project_Blueprint.md) | Scope, roadmap, safety guidance, and phase status. |
| [`CLAUDE.md`](CLAUDE.md) | Learning-first assistant workflow. |
| [`docs/learning-notes/`](docs/learning-notes/) | Phase-by-phase commands, concepts, results, and limitations. |
| [`logs/`](logs/) | Sanitized build and QEMU serial evidence. |

Generated kernels, module binaries, filesystem images, and downloaded
third-party source are intentionally kept outside Git.

## Safety and limitations

- QEMU tests use disposable guests; the supported boot path disables
  networking and uses `-snapshot`.
- The ARM64 `virt` machine is not a Rockchip or Vicharak board.
- The Axon artifact set was compiled and packaged but never booted. Verify
  the exact board revision, vendor firmware, bootloader, and recovery
  procedure before any hardware use.
- Logs and compiled images are evidence of the exact recorded build only;
  they do not prove physical-hardware compatibility.

## Repository layout

```text
configs/                  Kernel, Buildroot, and QEMU configuration
drivers/                  Safe hello and bounded character-device modules
tests/                    User-space module and kernel-behavior tests
scripts/                  Reproducible build and QEMU test commands
patches/vicharak-axon/    Minimal vendor-source compatibility patch
docs/                     Architecture, build guide, troubleshooting, notes
logs/                     Sanitized build and QEMU evidence
```
