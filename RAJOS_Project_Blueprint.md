# RAJOS --- Custom Embedded Linux Operating System

## Project Blueprint, Learning Roadmap, Build Requirements, and Vicharak Preparation

**Project name:** RAJOS\
**Project type:** Custom Embedded Linux distribution with a customized
Linux kernel and original kernel-space development\
**Primary career target:** Linux Kernel Developer / Embedded Linux
Developer internship or entry-level role at Vicharak\
**Development approach:** Learn while building --- understand every
concept, implement in small steps, test it, debug it, and explain it
independently.

------------------------------------------------------------------------

## 1. Project vision

RAJOS is a learning-focused custom Embedded Linux operating system built
using the upstream Linux kernel and a minimal user-space. The project
will demonstrate practical understanding of:

-   Linux kernel compilation and configuration.
-   Linux boot process and bootloader integration.
-   Kernel modules and character device drivers written in C.
-   Kernel/user-space communication.
-   Root filesystem construction using Buildroot and BusyBox.
-   QEMU-based testing before using physical hardware.
-   ARM64 cross-compilation.
-   Device Tree, U-Boot, and embedded board bring-up concepts.
-   Debugging, testing, documentation, and reproducible builds.

RAJOS is **not** an attempt to write a production-grade general-purpose
kernel from zero. It is a custom Linux-based OS that uses the existing
Linux kernel while adding original, well-understood components. A small
educational kernel written from scratch may be a separate future
learning project.

## 2. Why this project is relevant

Embedded Linux and kernel-development work commonly involves reading
existing kernel code, configuring and compiling kernels, writing or
modifying drivers, understanding bootloaders and Device Trees,
cross-compiling for target CPUs, and debugging hardware/software
interactions.

The project should therefore prioritize demonstrable engineering work
over cosmetic OS customization.

The intended portfolio evidence is:

1.  A reproducible kernel build with the exact source version and
    configuration recorded.
2.  A bootable QEMU image containing the kernel and a root filesystem.
3.  At least one original, tested C character-device driver.
4.  Tests and logs showing driver behavior.
5.  A documented kernel configuration change or small upstream-kernel
    modification.
6.  ARM64 cross-compilation evidence.
7.  A researched Vicharak-specific build/porting plan based on official
    documentation and the exact target board.
8.  Clear explanations of design decisions, failures, debugging, and
    limitations.

Do not claim hardware support or successful testing unless it was
actually tested on that hardware.

## 3. Learning-first rules --- mandatory

The most important project requirement is: **I must learn while
building. AI must teach and guide, not silently build the whole project
for me.**

For every milestone, follow this cycle:

1.  **Learn:** Explain the concept in simple language and why it
    matters.
2.  **Explore:** Identify the relevant source files, documentation,
    functions, structures, and configuration options.
3.  **Predict:** Ask me what I think a command or code change will do
    before revealing the result when useful.
4.  **Plan:** Break the task into small, reviewable steps.
5.  **Implement:** Let me attempt the change. Provide hints first;
    provide a complete example only when needed.
6.  **Explain:** Explain every important line, macro, structure,
    command, and build option.
7.  **Test:** Give exact commands and expected results. Distinguish
    expected output from output actually observed.
8.  **Debug:** Help me read errors and logs. Give hints and ask me to
    investigate before giving the full fix.
9.  **Verify:** Run or guide tests and check for regressions.
10. **Reflect:** Ask me to explain what I built in my own words and
    answer a few interview-style questions.
11. **Record:** Update documentation and create a meaningful Git commit.

### AI must not

-   Generate the entire OS or a large set of files in one response.
-   Make broad, unrelated changes without approval.
-   Hide commands or make unexplained changes.
-   Claim code compiled, booted, or passed tests unless that result was
    observed.
-   Invent build output, hardware test results, or performance
    measurements.
-   Copy code from a different kernel version without checking API
    compatibility.
-   Disable security features or weaken system protections just to make
    a build pass.
-   Flash an experimental kernel to physical hardware without verified
    recovery instructions.
-   Replace my learning with copy-paste instructions.

### Preferred teaching format

For each task, provide:

-   Goal
-   Prerequisite concepts
-   Relevant files and documentation
-   Small task for me
-   Commands with explanations
-   Expected output
-   How to verify
-   Common errors and debugging approach
-   What I should be able to explain afterward
-   Suggested Git commit message

Use beginner-friendly English. Define technical terms when first
introduced. Do not assume I already understand advanced kernel
internals.

## 4. Scope and deliverables

### 4.1 Initial x86_64 learning build

Start with a generic x86_64 Linux kernel so that I can learn compilation
and booting in QEMU without needing an embedded board.

Deliverables:

-   Linux source checkout with version/tag recorded.
-   Kernel configuration saved as a project artifact.
-   Compiled kernel image.
-   QEMU boot command and logs.
-   A record of the kernel version reported by the running kernel.

### 4.2 Minimal operating system

Use Buildroot to create a minimal root filesystem and integrate it with
the kernel.

Expected components:

-   Linux kernel.
-   BusyBox user-space utilities.
-   Root filesystem.
-   Init process and basic startup scripts.
-   Console login or a documented minimal shell environment.
-   QEMU boot configuration.

A kernel image by itself is not a complete operating system. The kernel
needs a suitable root filesystem and an init process to provide a usable
system.

### 4.3 Original kernel driver

Develop a small, safe character-device driver in C, initially for QEMU
or a development Linux environment.

Learning topics and possible features:

-   Kernel module structure.
-   Module initialization and cleanup.
-   `file_operations`.
-   Device registration and deregistration.
-   `open`, `read`, `write`, and `release`.
-   Kernel logging with `pr_info` / `printk`.
-   Copying data safely between user space and kernel space.
-   Error handling and resource cleanup.
-   Device node permissions.
-   Basic `ioctl` concepts, if appropriate.

Start with a simple, bounded in-memory device. Do not access arbitrary
physical memory or hardware registers. Add concurrency protection only
after understanding the relevant race conditions and locking primitives.

### 4.4 Kernel customization

Make small, explainable changes such as:

-   Enable or disable a carefully selected kernel configuration option.
-   Add a documented boot parameter.
-   Add a small, appropriate kernel module.
-   Study and modify a suitable existing subsystem or driver in a
    separate branch.
-   Add a small tracepoint or diagnostic improvement if the task and
    kernel version support it.

Every source modification must include a reason, compatibility notes,
test evidence, and a rollback path.

### 4.5 ARM64 development

After the x86_64/QEMU learning build is stable:

-   Learn host architecture versus target architecture.
-   Install and use an AArch64 cross-compiler.
-   Configure the kernel for ARM64.
-   Cross-compile the kernel and any required modules.
-   Learn how kernel images, DTBs, modules, and root filesystems fit
    together.
-   Use an ARM64 QEMU machine only when the selected virtual machine
    model and kernel configuration are compatible.
-   Record the exact cross-compilation commands and toolchain versions.

### 4.6 Vicharak-oriented study and porting

Research Vicharak's official products, documentation, kernel source,
board-specific instructions, and current job descriptions before
selecting a target.

Potential platform topics include:

-   VAAMAN and its exact hardware revision and supported software stack.
-   AXON and its exact hardware revision and supported software stack.
-   Relevant Rockchip SoC family, such as RK3399 or RK3588, only where
    confirmed by official board documentation.
-   Vendor kernel branch and supported kernel version.
-   Device Tree source and overlays.
-   U-Boot configuration and boot flow.
-   Board-specific drivers, peripherals, power, storage, display, USB,
    UART, and networking.
-   Cross-compilation toolchain and required build dependencies.

**Important:** Do not assume every Vicharak board uses the same SoC,
kernel branch, boot image format, or instructions. Confirm the target
board and revision from official sources. Do not use generic upstream
instructions as a substitute for the board vendor's documented
procedure.

The first Vicharak-specific milestone should be a source-code and
documentation study, not flashing a board. If no physical Vicharak board
is available, document which work was tested in QEMU and which work
remains unverified on real hardware.

## 5. Proposed architecture

``` text
                         RAJOS
             Custom Embedded Linux Operating System
                              |
             +----------------+----------------+
             |                                 |
       User space                         Kernel space
             |                                 |
     +-------+-------+                 +-------+--------+
     |               |                 |                |
   BusyBox          Init          Linux Kernel     Custom Driver
     |               |                 |                |
   Shell       Startup scripts   Scheduler, MM,    Character device
                                   VFS, networking,   and later
                                   system calls      selected drivers
             |                                 |
             +----------------+----------------+
                              |
                    Virtual / physical hardware
                              |
                  QEMU first; ARM64 board later
```

### Main components

  -----------------------------------------------------------------------
  Component                           Role
  ----------------------------------- -----------------------------------
  Linux kernel                        Process scheduling, memory
                                      management, system calls, drivers,
                                      and core OS services

  Buildroot                           Builds the embedded Linux system
                                      and its selected packages

  BusyBox                             Provides compact user-space
                                      commands

  Root filesystem                     Holds init, utilities,
                                      configuration, libraries if needed,
                                      and device nodes

  QEMU                                Runs and tests the system in a
                                      virtual machine

  GCC / cross-compiler                Compiles C code for host or target
                                      architecture

  GNU Make                            Drives kernel and other source
                                      builds

  Git                                 Tracks source changes and
                                      milestones

  GDB                                 Helps debug supported user-space
                                      and kernel workflows

  Device Tree                         Describes hardware to the kernel on
                                      supported embedded platforms

  U-Boot                              Bootloader used by many embedded
                                      Linux platforms; exact use depends
                                      on the board
  -----------------------------------------------------------------------

## 6. Development environment and tools

### Required or recommended tools

  -----------------------------------------------------------------------
  Tool                                Purpose
  ----------------------------------- -----------------------------------
  Ubuntu Linux or Ubuntu under WSL2   Main development environment

  Git                                 Version control

  GCC and build-essential             Host C compilation tools

  GNU Make                            Build automation

  Binutils                            Assembly and binary utilities

  Flex and Bison                      Kernel build dependencies

  OpenSSL development headers         Kernel build/configuration
                                      dependencies where required

  libelf development headers          Kernel build dependency

  ncurses development headers         `menuconfig` interface

  QEMU                                Virtual hardware and boot testing

  Buildroot                           Root filesystem and embedded system
                                      build

  BusyBox                             Minimal user-space

  AArch64 cross-compiler              ARM64 target builds

  GDB                                 Debugging

  VS Code or another editor           Source navigation and editing

  Claude Code                         Primary AI mentor and coding
                                      assistant

  Antigravity                         Optional visual IDE and diff-review
                                      assistant

  Gemini                              Optional second opinion or concept
                                      explanation
  -----------------------------------------------------------------------

Use official installation instructions for the selected Ubuntu version
and tool versions. Package names can differ between Ubuntu releases.

### Hardware and resource assumptions

Current development assumption: a laptop with 8 GB RAM, 512 GB total
storage, and no dedicated GPU.

Guidance:

-   Start with low-parallelism builds, such as `make -j2`, and increase
    only if memory use is safe.
-   Close memory-heavy applications during kernel and Buildroot builds.
-   Keep substantial free disk space; target at least 40 GB free if
    possible.
-   Keep source trees, build outputs, logs, and downloads organized.
-   Do not run several full builds simultaneously.
-   No dedicated GPU is required.
-   If using WSL2, check filesystem performance, memory limits,
    USB/device access limitations, and QEMU compatibility. A native
    Ubuntu installation may be preferable for some hardware-facing work.

## 7. Repository and directory structure

Use a clear project structure. Adjust it as the project grows; do not
create empty directories just to match a diagram.

``` text
RAJOS/
├── README.md
├── CLAUDE.md
├── LICENSE
├── .gitignore
├── docs/
│   ├── project-overview.md
│   ├── architecture.md
│   ├── learning-notes/
│   ├── build-guide.md
│   ├── troubleshooting.md
│   ├── vicharak-research.md
│   └── decisions/
├── configs/
│   ├── kernel/
│   ├── buildroot/
│   └── qemu/
├── drivers/
│   └── char/
├── scripts/
├── tests/
│   ├── driver/
│   └── boot/
├── logs/
├── patches/
└── third_party/
    ├── linux/       # cloned source; normally ignored by Git
    └── buildroot/   # cloned source; normally ignored by Git
```

Do not commit large generated build directories, downloaded toolchains,
compiled images, private keys, credentials, or personal machine-specific
files. Use `.gitignore` and publish release artifacts selectively.

Record upstream repositories, exact commit IDs or release tags,
licenses, and local patches. Keep third-party source clearly separated
from original RAJOS code.

## 8. Phased implementation roadmap

The schedule is a learning roadmap, not a promise that every task will
fit a fixed number of days. Spend extra time when a concept or test is
not understood.

### Phase 0 --- Preparation

**Learn:** - What an operating system does. - Kernel versus user
space. - Linux distribution versus Linux kernel. - Host versus target
architecture. - Compilation, linking, booting, and root filesystem
basics. - Git basics and safe source management.

**Do:** - Confirm Ubuntu/WSL setup, RAM, and free storage. - Install
essential development tools. - Create the RAJOS repository. - Add
`README.md`, `CLAUDE.md`, and `.gitignore`.

**Exit criteria:** - I can explain the difference between a kernel and a
complete OS. - I can use Git to inspect and commit a small change.

### Phase 1 --- Explore Linux source

**Learn:** - Major Linux source directories. - Kernel release and
versioning. - Kconfig and kernel configuration. - Build system basics.

**Explore:** - `arch/` - `drivers/` - `fs/` - `include/` - `init/` -
`kernel/` - `mm/` - `net/` - `scripts/`

**Do:** - Clone an official Linux source repository. - Record the exact
tag or commit. - Inspect the source tree. - Generate a suitable x86_64
default configuration. - Save a copy of the resulting configuration.

**Exit criteria:** - I can identify where architecture code, drivers,
memory management, and initialization code live.

### Phase 2 --- Compile a kernel

**Learn:** - Configuration and build dependencies. - Object files,
linking, and kernel image formats. - Build parallelism and memory
limits. - How to identify the output image.

**Do:** - Configure the kernel for x86_64. - Inspect options using
`menuconfig`. - Build with conservative parallelism. - Record the build
log and compiler version. - Verify the generated kernel image exists.

**Exit criteria:** - Build completes successfully and I can identify the
image and configuration used.

### Phase 3 --- Boot in QEMU

**Learn:** - Firmware/bootloader role. - Kernel command line. - Init
process. - Root filesystem and mounting. - Kernel boot messages.

**Do:** - Prepare a compatible minimal root filesystem. - Boot the
kernel in QEMU. - Capture serial/console output. - Verify the running
kernel version. - Save a reproducible boot command.

**Exit criteria:** - The kernel boots in QEMU and reaches the intended
user-space environment.

### Phase 4 --- Build a minimal OS with Buildroot

**Learn:** - Buildroot configuration. - BusyBox. - Root filesystem
formats. - Init systems and startup scripts. - Package selection and
cross-compilation basics.

**Do:** - Build a minimal Buildroot system. - Configure a simple console
environment. - Integrate a compatible kernel. - Boot the generated
system in QEMU. - Save Buildroot configuration and build instructions.

**Exit criteria:** - RAJOS boots into a usable minimal shell in QEMU.

### Phase 5 --- First kernel module

**Learn:** - Kernel module lifecycle. - Kernel logging. - Module
metadata and licensing. - Difference between built-in code and loadable
modules.

**Do:** - Build a minimal hello-world module against the exact running
kernel's build tree. - Load and unload it in a safe test environment. -
Inspect kernel logs. - Handle errors and cleanup correctly.

**Exit criteria:** - I can explain module initialization, cleanup,
loading, unloading, and log inspection.

### Phase 6 --- Character device driver

**Learn:** - Major and minor device numbers. - Character devices. -
`struct file_operations`. - User/kernel memory boundary. -
`copy_to_user` and `copy_from_user`. - Error handling and
synchronization.

**Do:** - Implement a small in-memory character device. - Add open,
read, write, and release behavior. - Test from a small user-space C
program or shell utilities where appropriate. - Add bounded buffers and
safe error handling. - Add tests for normal and invalid inputs. -
Consider `ioctl` only after the core driver works.

**Exit criteria:** - I can explain the path from a user-space read/write
call to the driver's callback.

### Phase 7 --- Kernel internals and debugging

**Learn and demonstrate:** - Process lifecycle and scheduling
concepts. - Virtual memory and page allocation concepts. - System
calls. - Interrupt handling. - Concurrency and race conditions. -
Mutexes, spinlocks, and atomic operations at an introductory level. -
Kernel logging and available tracing/debugging tools.

**Do:** - Use small experiments and existing documentation. - Read
relevant source code. - Document observations and limitations. - Avoid
changing core scheduler or memory-management code until the concepts are
understood.

**Exit criteria:** - I can explain the basic purpose and flow of each
topic and show at least one safe experiment or trace.

### Phase 8 --- A documented kernel customization

**Do:** - Choose one small configuration or source change. - Explain why
it is useful. - Implement it on a separate Git branch. - Build and test
before/after behavior. - Record the exact diff and test evidence.

**Exit criteria:** - The change is reproducible, reviewed, and
explained.

### Phase 9 --- ARM64 cross-compilation

**Learn:** - ARM64 architecture basics. - Cross-compilation and
toolchain prefixes. - `ARCH` and `CROSS_COMPILE`. - Kernel image and DTB
outputs. - Modules for a target kernel.

**Do:** - Install a suitable AArch64 toolchain. - Configure an ARM64
kernel. - Cross-compile it. - Record outputs and build logs. - Use a
compatible emulator or board-specific process for testing.

**Exit criteria:** - ARM64 build completes and I can explain host versus
target compiler roles. A successful compile alone does not prove the
kernel boots on a real board.

### Phase 10 --- U-Boot and Device Tree

**Learn:** - Embedded boot flow. - U-Boot environment and boot
commands. - Device Tree source and compiled blobs. - Nodes, properties,
compatible strings, addresses, and interrupts. - How drivers match
hardware descriptions.

**Do:** - Study official documentation and a supported board's DTS. -
Trace one peripheral from Device Tree to its driver. - Make a small,
justified Device Tree experiment only in an emulator or supported test
setup.

**Exit criteria:** - I can explain how the bootloader loads the kernel
and how Device Tree describes hardware.

### Phase 11 --- Vicharak-specific study

**Do:** - Select a specific Vicharak board and hardware revision. - Read
its official build instructions completely. - Identify the vendor kernel
repository, branch, commit, and configuration. - Identify toolchain,
bootloader, DTB, image packaging, and flashing/recovery requirements. -
Compare vendor kernel changes with upstream Linux where practical. -
Build using the vendor-supported instructions. - Test in QEMU only if
the platform is supported by the chosen emulator; otherwise use the
vendor's documented hardware process.

**Exit criteria:** - A documented, reproducible board-specific build.
State clearly whether it was compiled only, booted in an emulator, or
tested on physical hardware.

### Phase 12 --- Portfolio release

**Deliverables:** - Professional README with project status and scope. -
Architecture diagram. - Build and boot guide. - Kernel version,
configuration, and toolchain information. - Driver source and tests. -
Logs or screenshots of real test results. - ARM64 build evidence. -
Vicharak research and compatibility notes. - Troubleshooting guide. -
Short demo video. - Resume-ready project description with honest claims.

**Exit criteria:** - Another developer can follow the documented steps
and reproduce the supported build.

## 9. Testing and quality requirements

Every milestone should have a verification checklist.

### Kernel build

-   Record source tag/commit.
-   Record configuration file.
-   Record compiler/toolchain version.
-   Preserve build logs.
-   Verify expected output files.

### QEMU boot

-   Record QEMU version and command.
-   Capture console output.
-   Verify kernel version.
-   Verify root filesystem and init startup.
-   Record any warnings or known limitations.

### Driver

-   Build against the exact target kernel headers/build tree.
-   Check module load and unload.
-   Test expected read/write behavior.
-   Test invalid input and buffer boundaries.
-   Check kernel logs for errors.
-   Ensure resources are released.
-   Never test unsafe driver code on a critical machine.

### Reproducibility

-   Keep commands in documentation or scripts.
-   Avoid unexplained manual steps.
-   Record environment assumptions.
-   Test from a clean checkout when feasible.
-   Do not report a test as passed unless it was run.

## 10. Git workflow

Use small, meaningful commits. Suggested examples:

-   `docs: add RAJOS project blueprint`
-   `build: add initial x86_64 kernel configuration`
-   `kernel: document first successful kernel build`
-   `qemu: add reproducible boot instructions`
-   `buildroot: add minimal root filesystem configuration`
-   `driver: add initial character device module`
-   `tests: add character device read-write tests`
-   `arm64: document cross-compilation setup`
-   `docs: add Vicharak platform research`

Use branches for experiments. Review `git diff` before committing. Never
commit secrets or machine-specific credentials.

## 11. AI assistant roles

### Claude Code --- primary mentor

Use Claude Code as the main repository-aware assistant for: - Explaining
source code. - Planning small changes. - Reviewing diffs. - Helping
understand build errors. - Suggesting tests. - Explaining kernel APIs
and version compatibility. - Maintaining project documentation.

Use Plan mode or a read-only exploration step before significant edits.
Review every proposed change. Keep permission settings restrictive and
approve commands deliberately.

### Antigravity --- optional visual IDE

Use Antigravity for: - Navigating source files. - Reviewing multi-file
diffs. - Visual planning. - Comparing code changes. - Organizing project
work.

Do not allow two agents to edit the same files at the same time. Use Git
commits and inspect diffs between tools.

### Gemini --- optional second mentor

Use Gemini to: - Ask for another explanation of difficult concepts. -
Compare alternative approaches. - Generate practice questions. - Review
a concept after I have attempted to explain it.

Do not accept generated kernel code without checking the exact kernel
version, API, documentation, and test results.

## 12. Suggested AI session prompt

Use this at the beginning of each RAJOS development session:

> Continue the RAJOS project using the learning-first rules in
> CLAUDE.md. First inspect the current repository state, recent commits,
> and completed milestones. Do not assume a task is complete unless the
> evidence is present. Tell me the next smallest useful task. Explain
> the concept, why it matters, and which files are relevant before
> suggesting changes. Let me attempt the work. Give hints before full
> solutions. Explain every command and important code section. Do not
> make broad changes. After implementation, help me test, debug,
> document, and commit the work. End with questions that check whether I
> understood the task.

## 13. Safety and recovery

Kernel and bootloader experiments can make a system unbootable. Follow
these rules:

-   Start with QEMU, not the laptop's production kernel.
-   Keep a known-good boot option and recovery media.
-   Back up important data.
-   Never overwrite bootloader, partition, or firmware data without
    understanding the exact procedure.
-   Never flash an image unless it is verified for the exact board and
    hardware revision.
-   Read vendor recovery instructions before physical-board experiments.
-   Check image checksums where provided.
-   Keep power stable during firmware or bootloader updates.
-   Do not run untrusted scripts as root.
-   Understand every privileged command before executing it.

## 14. What success looks like

A successful RAJOS portfolio is not judged by a fancy desktop or by the
number of files AI generated.

It is successful when I can independently:

-   Explain the Linux boot process.
-   Configure and compile a kernel.
-   Boot a kernel with a root filesystem in QEMU.
-   Explain kernel space versus user space.
-   Write, build, load, test, and debug a basic character driver.
-   Explain the driver callbacks and user/kernel data transfer.
-   Read relevant Linux source code and documentation.
-   Cross-compile for ARM64.
-   Explain the purpose of U-Boot and Device Tree.
-   Follow and explain a board-specific vendor kernel build.
-   Show honest, reproducible evidence of what works.

## 15. Official learning references

Use current official documentation and verify version-specific
instructions.

-   Linux Kernel documentation: https://docs.kernel.org/
-   Linux Driver API: https://docs.kernel.org/driver-api/
-   Linux kernel source: https://github.com/torvalds/linux
-   Buildroot: https://buildroot.org/
-   Buildroot manual: https://buildroot.org/docs.html
-   BusyBox: https://busybox.net/
-   QEMU documentation: https://www.qemu.org/docs/master/
-   U-Boot documentation: https://docs.u-boot.org/
-   Vicharak official website: https://vicharak.in/
-   Vicharak GitHub organization: https://github.com/vicharak-in
-   Claude Code documentation: https://code.claude.com/docs/en/overview
-   Antigravity documentation:
    https://antigravity.google/docs/ide/overview

For Vicharak-specific work, use the exact official board documentation
and repository branch for the selected hardware. Reconfirm current
kernel versions, board specifications, and build steps before starting;
they can change.

------------------------------------------------------------------------

## Current project status

Update this section as work progresses.

-   [x] Development environment confirmed
-   [x] Git repository initialized
-   [x] Linux source version selected
-   [x] First x86_64 kernel compiled
-   [x] Kernel booted in QEMU
-   [x] Minimal Buildroot system built
-   [x] RAJOS shell booted
-   [x] First kernel module loaded and tested
-   [x] Character device driver implemented and tested
-   [x] Kernel internals and debugging explored with safe QEMU experiments
-   [x] Kernel customization documented and tested
-   [x] ARM64 cross-compilation completed
-   [x] U-Boot and Device Tree concepts documented
-   [x] Vicharak Axon target and vendor DTS revision selected (`VO.2`);
    physical board revision remains unverified
-   [x] Vendor Axon profile built with a tracked Clang compatibility patch
-   [x] Portfolio README, architecture, build/boot, troubleshooting, and
    resume-ready documentation completed
-   [x] Short silent terminal-style demo video exported from QEMU serial
    output and recorded test evidence (not a GUI screen capture)

**Current status:** Phase 12 documentation, reproducibility work, and the
short demo video are complete. The 58-second silent terminal-style video
uses a live QEMU serial capture and recorded test evidence; it is not a GUI
screen capture or physical-hardware demonstration. The supported build is
documented in `docs/BUILD_AND_BOOT.md`, with architecture and troubleshooting
guides linked from `README.md`. Ubuntu 24.04 under WSL2 is configured,
Linux v6.18.66 is checked out and compiled, and Buildroot
2026.11 produced a BusyBox root filesystem with an interactive root shell.
The `rajos_hello` module was built against that kernel, loaded and unloaded
in QEMU, and verified through `/proc/modules` and `dmesg`. See
`docs/learning-notes/phase-5-kernel-module.md` for the commands and evidence.
The bounded `rajos_memdev` character device was also tested in QEMU with a
cross-compiled user-space program. Physical-hardware milestones remain
incomplete. Phase 7 added a fork/copy-on-write and pthread-mutex
experiment plus `strace` syscall evidence in QEMU; ftrace/debugfs remain
disabled and no core scheduler or memory-management code was modified. See
`docs/learning-notes/phase-7-kernel-internals.md` for results and limitations.
Phase 8 enables `CONFIG_IKCONFIG` and `CONFIG_IKCONFIG_PROC` in the
x86_64 kernel configuration. The QEMU initramfs reports `/proc/config.gz`
absent on the baseline and verifies its presence and contents after the
rebuild; see `docs/learning-notes/phase-8-kernel-customization.md`.
Phase 9 cross-compiled Linux v6.18.66 for ARM64 with GCC 13.3.0 and booted
the image on QEMU's generic `virt` machine. This is emulator evidence only;
no Vicharak board or other physical hardware has been tested. See
`docs/learning-notes/phase-9-arm64-cross-compilation.md`. Phase 10 traced
the QEMU `virt` GPIO key from its Device Tree node to Linux's `gpio-keys`
driver, then disabled it using an overlay on the generated DTB. Baseline
and modified ARM64 QEMU boots were verified; the PL011 console remained
available. U-Boot behavior was studied from its documentation but not
executed, and no physical hardware was tested. See
`docs/learning-notes/phase-10-uboot-device-tree.md`.

Phase 11 selected Vicharak Axon (RK3588) and the vendor's Linux 6.1
`rk3588_axon.mk` profile at source commit
`28ff91f0fae0a894625a58ff8f9d82fec3abd553`. The vendor build completed
with Clang 17.0.3 after applying the tracked IMX519 case-scope patch; the
unmodified source fails to compile at a declaration immediately following
case labels. The resulting kernel release is `6.1.75+`, and the verified
artifacts include the kernel Image, matching Axon DTB, 475 loadable modules,
and a FAT16/extlinux boot partition. The DTS model string labels the software
target `VO.2`; the same tree contains V0.3 overlays and Vicharak's current
download page publishes V0.3 hardware files, so the revision of any physical
board remains unverified. This phase is compile/package evidence only: no
U-Boot build, QEMU Axon boot, physical boot, flashing, or recovery test was
performed. See `docs/learning-notes/phase-11-vicharak-axon.md` and
`logs/vicharak-axon-kernel-build.log`.

**Guiding principle:** Learn every layer, build in small steps, test
every change, and be able to explain the result without AI.
