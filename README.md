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

## Current status

**Planning / Phase 0.** No kernel build, QEMU boot, driver, ARM64 build, or
physical-hardware result has been verified yet. Milestones will be marked
complete only when there is reproducible evidence.

The next step is to confirm the Linux development environment, available
memory and disk space, and the required toolchain before selecting a Linux
source version.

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
└── .gitignore
```

Generated build trees, downloaded upstream source, binaries, and
machine-specific secrets should not be committed. Project configurations,
scripts, tests, documentation, and verified logs should be added deliberately
as their milestones are reached.
