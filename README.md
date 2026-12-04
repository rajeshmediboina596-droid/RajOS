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

## Current status

**Phase 1 complete.** The development environment is ready, Linux v6.18.66
has been checked out, and the x86_64 default configuration is saved. The
kernel has not yet been compiled; no QEMU boot, driver, ARM64 build, or
physical-hardware result has been verified.

The next step is Phase 2: review the configuration and compile the kernel
with conservative parallelism.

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
7. Document kernel customization, ARM64 cross-compilation, and embedded
   boot concepts.
8. Research and reproduce a build for a specifically verified Vicharak
   board and hardware revision.

See the blueprint for detailed exit criteria and testing requirements.

## Repository contents

```text
RAJOS/
├── CLAUDE.md
├── RAJOS_Project_Blueprint.md
├── README.md
├── .gitignore
├── configs/
│   └── kernel/
│       └── x86_64_defconfig
└── docs/
    └── learning-notes/
        ├── phase-0-environment.md
        └── phase-1-linux-source.md
```

Generated build trees, downloaded upstream source, binaries, and
machine-specific secrets should not be committed. Project configurations,
scripts, tests, documentation, and verified logs should be added deliberately
as their milestones are reached.
