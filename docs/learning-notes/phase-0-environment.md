# Phase 0: development environment

**Verified:** 2026-12-04

## Host and Linux environment

| Item | Observed value |
| --- | --- |
| Host OS | Windows 11 Pro Education, version 10.0.26300 |
| WSL | WSL 2.7.8.0, default version 2 |
| Linux distribution | Ubuntu 24.04.5 LTS |
| WSL kernel | 6.18.33.1-1 |
| Installed Linux account | `rajos` |
| Host memory | 7.4 GiB |
| WSL memory visible during build | 3.5 GiB |
| Host C: free space after source checkout | 61.3 GiB |
| GCC | 13.3.0 |
| GNU Make | 4.3 |
| Git in Ubuntu | 2.43.0 |
| QEMU x86_64 | 8.2.2 |

Kernel source and build output are kept in the WSL Linux filesystem rather
than under `/mnt/c`; building large source trees on the Windows-mounted
filesystem can be substantially slower. The project checkout remains on
Windows at `C:\projectss\RajOS`.

The host has less than 8 GiB of RAM, and WSL reported 3.5 GiB total while
the kernel was compiling. Use low build parallelism (`-j2`) and avoid
running multiple large builds simultaneously. The observed free disk space
exceeds the blueprint's 40 GiB target, but should be rechecked before later
build milestones.

## Installed packages

The Ubuntu environment has the kernel build essentials and dependencies
needed for the next milestones: `build-essential`, `bc`, `bison`, `flex`,
`libelf-dev`, `libncurses-dev`, `libssl-dev`, `dwarves`, `git`, `cpio`,
`rsync`, `python3`, `qemu-system-x86`, `qemu-utils`, `wget`, `curl`,
`xz-utils`, and `ca-certificates`.

Package installation was performed as WSL root. Use the regular `rajos`
account for source exploration and builds; only use root for system package
management.

## Verification

The following tools were observed in Ubuntu:

```text
gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
GNU Make 4.3
QEMU emulator version 8.2.2
git version 2.43.0
```

This confirms the development environment and tools are installed. It does
not imply that any kernel has been compiled or booted.
