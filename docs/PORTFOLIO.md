# Portfolio summary and demo outline

## Project summary

RAJOS is a learning-focused Embedded Linux portfolio built on upstream
Linux, Buildroot, and QEMU. It demonstrates kernel configuration and
cross-compilation, a minimal BusyBox system, safe loadable-module and
character-device work, and board-specific build research. It is not a
kernel written from scratch or a production-ready distribution.

## Resume-ready description

**RAJOS — Embedded Linux learning project**

- Built and booted a Linux 6.18.66 / Buildroot 2026.11 BusyBox system in
  QEMU; recorded the configuration, toolchains, commands, and serial
  evidence for reproduction.
- Implemented and tested a log-only kernel module and a bounded,
  mutex-protected character device; verified module load/unload, user-copy
  handling, capacity limits, and error cases in an isolated QEMU guest.
- Cross-compiled Linux for ARM64 and verified a generic QEMU `virt` boot;
  separately reproduced the Vicharak Axon Linux profile through
  compile/package only, with an explicit compatibility patch.

**Honest scope:** No physical Vicharak board was tested. The Axon DTS
revision label and current V0.3 hardware downloads do not establish the
revision of a physical board. No bootloader was built and no hardware was
flashed.

## Short demo recording outline

This is a recording plan, not a video file. Record a 2–3 minute screen
capture only after confirming the commands work on the recording machine.

1. **Project and architecture (20–30 seconds):** show the README, the
   architecture diagram, and the tested x86_64 QEMU path.
2. **Boot (30–45 seconds):** run
   `bash scripts/qemu-buildroot-boot.sh`; at the guest prompt run `uname -r`
   and `id`, then `poweroff`.
3. **Driver evidence (45–60 seconds):** show the Phase 5 or Phase 6
   recorded QEMU log. If rerunning the test, build and attach the matching
   module disk, then show `insmod`, the PASS output, `rmmod`, and cleanup.
4. **ARM64 and board scope (30–45 seconds):** show the ARM64 QEMU PASS
   record, then the Axon build summary. State that `virt` is not Axon and
   that the Axon artifacts were not booted on hardware.

Do not show credentials, private paths, or claims of physical-board
validation. The console logs in `logs/` are test evidence; they are not a
substitute for recording a live demonstration.
