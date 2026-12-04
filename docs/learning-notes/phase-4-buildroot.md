# Phase 4: Buildroot system and QEMU shell

## Build configuration

Buildroot constructs a Linux system from selected packages. It builds the
kernel, BusyBox user space, startup files, and a root filesystem image.
The committed configuration is
[`../../configs/buildroot/rajos_x86_64_defconfig`](../../configs/buildroot/rajos_x86_64_defconfig).

The build used Buildroot 2026.11 at commit
`fdd5941e9753447802dc5fdcd67da3fc31f86659` and the stable Bootlin x86_64
glibc external toolchain 2026.08-1 (GCC 15.3.0). Using the prebuilt
toolchain avoids compiling another GCC inside the memory-limited WSL
environment. The Buildroot download hash checks are enabled. The target
kernel is Linux 6.18.66, and the root filesystem is a 60 MiB ext2 image.

To reproduce from Ubuntu WSL, with the project at
`/mnt/c/projectss/RajOS`:

```sh
git clone --branch 2026.11 --depth 1 \
  https://github.com/buildroot/buildroot.git "$HOME/src/buildroot"

export BUILDROOT_DIR="$HOME/src/buildroot"
export BUILDROOT_OUTPUT="$HOME/buildroot-output/rajos-qemu-external"
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

cd "$BUILDROOT_DIR"
make O="$BUILDROOT_OUTPUT" \
  BR2_DEFCONFIG=/mnt/c/projectss/RajOS/configs/buildroot/rajos_x86_64_defconfig \
  defconfig
make O="$BUILDROOT_OUTPUT" -j1
```

The Linux-only `PATH` avoids Buildroot's dependency check rejecting
Windows paths imported into WSL. `-j1` keeps the build within the available
memory. The first build downloads the pinned external toolchain and package
sources.

## Boot and use the shell

Run the tested QEMU configuration from the project root:

```sh
bash scripts/qemu-buildroot-boot.sh
```

The script uses QEMU's `pc` machine with TCG, 512 MiB of RAM, one CPU, a
virtio root disk, and a serial console. Networking is disabled. `-snapshot`
keeps writes made by the guest from changing the generated root filesystem
image. At the `buildroot login:` prompt, enter `root`; the default root
password is empty. Type `poweroff` to shut down.

The kernel mounts `/dev/vda` as root and starts Buildroot's BusyBox init.
The serial console getty provides an interactive login shell. With the
verified image, `uname -r` printed `6.18.66` and `id` reported `uid=0(root)`.
The guest's network startup completed with only loopback configured.

## Observed result

| Item | Observed value |
| --- | --- |
| Buildroot | 2026.11 |
| External toolchain | Bootlin x86_64 glibc stable 2026.08-1, GCC 15.3.0 |
| Kernel | Linux 6.18.66 |
| QEMU | 8.2.2 |
| Kernel image | `bzImage`, 6.5 MiB; SHA-256 `8abbca06b9bcc53fa77d4cc5b564af53c8113d2b70e3498a248be5abe0b61787` |
| Root filesystem | ext2, 60 MiB; SHA-256 `a2317445e832302504988b4808d30b587becec1599a8c098ff0d978518517b83` |
| Console log | [`../../logs/qemu-v6.18.66-buildroot-shell.log`](../../logs/qemu-v6.18.66-buildroot-shell.log) |

The captured session reached the root login prompt, ran `uname -r`, `id`,
and a smoke-test marker command, then requested poweroff. QEMU used TCG,
with no NIC or external network access. This verifies a shell boot in
QEMU; it does not verify physical hardware or later driver milestones.
