# RAJOS architecture

RAJOS is a learning project built around existing Linux kernels and a small
Buildroot-generated user space. It does not implement a kernel from scratch.

```mermaid
flowchart LR
    Repo["RAJOS repository<br/>configs, drivers, tests, scripts"]
    Host["Ubuntu 24.04 / WSL2<br/>build host"]

    subgraph X86["Primary supported system: x86_64 QEMU"]
        BR["Buildroot 2026.11<br/>Linux 6.18.66 + BusyBox"]
        Toolchain["Bootlin x86_64<br/>glibc toolchain"]
        Artifacts["bzImage + ext2 rootfs"]
        QEMU["QEMU pc / TCG<br/>serial console, no network"]
        Guest["Buildroot BusyBox shell"]
        Modules["RAJOS modules and tests<br/>attached as optional virtio disk"]
        Toolchain --> BR
        BR --> Artifacts --> QEMU --> Guest
        Modules --> QEMU
    end

    subgraph ARM["ARM64 learning path"]
        ARMKernel["Linux 6.18.66<br/>AArch64 cross-build"]
        ARMToolchain["GCC 13.3.0<br/>aarch64-linux-gnu"]
        ARMQEMU["QEMU virt<br/>Cortex-A57"]
        ARMToolchain --> ARMKernel --> ARMQEMU
    end

    subgraph AXON["Vicharak Axon compile-only path"]
        Vendor["Vicharak Linux 6.1<br/>rk3588_axon.mk + tracked patch"]
        AxonArtifacts["Image + Axon DTB<br/>modules + FAT/extlinux image"]
        Vendor --> AxonArtifacts
    end

    Host --> Repo
    Repo --> BR
    Repo --> ARMKernel
    Repo --> Vendor
    ARMKernel --> ARMQEMU
```

## What is verified

- The x86_64 Buildroot guest boots in QEMU and provides a serial login shell.
- The `rajos_hello` module and bounded `rajos_memdev` character device are
  tested inside that disposable guest. User-space process, memory, and
  mutex experiments are also run there.
- An upstream ARM64 kernel boots under QEMU's generic `virt` machine. This
  is not an Axon board emulation.
- The Vicharak Axon vendor profile produces kernel and board artifacts.
  The selected DTS says `VO.2`, while current vendor downloads include
  V0.3 files. No physical board revision was verified, and the Axon image
  has not been booted.

Build outputs and third-party source remain outside the repository. The
architecture separates the tested QEMU paths from the compile-only board
work so that no emulator or hardware result is overstated.
