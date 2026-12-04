# Phase 1: explore Linux source

## Selected source

Linux **v6.18.66** was selected from the upstream stable repository. At
selection time, kernel.org listed it as the latest long-term release.

| Item | Value |
| --- | --- |
| Repository | `https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git` |
| Tag | `v6.18.66` |
| Commit | `2c7bb1d0212c23234a9f85123eb7a36eecc76776` |
| Kernel version reported by the source | `6.18.66` |
| WSL checkout | `/home/rajos/src/linux` |
| Saved project configuration | `configs/kernel/x86_64_defconfig` |

The checkout is a shallow clone in detached-HEAD state at the release tag.
It is third-party source and is not part of the RAJOS Git repository.

## Source layout explored

| Directory | What it contains |
| --- | --- |
| `arch/` | Architecture-specific code, including x86 |
| `drivers/` | Device drivers |
| `fs/` | Filesystem implementations |
| `include/` | Kernel headers |
| `init/` | Early boot and init code |
| `kernel/` | Core kernel facilities |
| `mm/` | Memory-management code |
| `net/` | Networking code |
| `scripts/` | Build and configuration tools |

These are broad starting points, not complete explanations of each
subsystem. Later work should follow specific code paths and documentation
relevant to the task.

## Configuration generated

The kernel's `x86_64_defconfig` target generated `.config`. This is a
baseline configuration: it selects a suitable set of options for a generic
64-bit x86 build, but it does not compile a kernel. The project copy is
stored as `configs/kernel/x86_64_defconfig` so the starting configuration
is reviewable and reproducible.

The generated file identifies the target architecture with
`CONFIG_X86_64=y` and `CONFIG_64BIT=y`. Its compiler metadata records the
GCC version used to generate it; regenerate or update the configuration
intentionally if the toolchain changes.

## Reproduction commands

Run these commands in the Ubuntu WSL distribution:

```sh
git clone --depth 1 --branch v6.18.66 \
  https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git \
  ~/src/linux
cd ~/src/linux
make x86_64_defconfig
```

To confirm the checked-out release and configuration:

```sh
git describe --tags --exact-match
git rev-parse HEAD
make -s kernelversion
grep -E '^CONFIG_(X86_64|64BIT)=y$' .config
```

The expected version is `6.18.66` and the saved commit is
`2c7bb1d0212c23234a9f85123eb7a36eecc76776`. Phase 2 will inspect this
baseline before compiling.

## References

- [Linux releases on kernel.org](https://www.kernel.org/releases.json)
- [Linux stable source repository](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git)
- [Linux kernel documentation](https://docs.kernel.org/)
