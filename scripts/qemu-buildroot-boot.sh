#!/usr/bin/env bash
set -euo pipefail

buildroot_output=${BUILDROOT_OUTPUT:-"$HOME/buildroot-output/rajos-qemu-external"}
kernel="$buildroot_output/images/bzImage"
rootfs="$buildroot_output/images/rootfs.ext2"

if [[ ! -s "$kernel" ]]; then
    printf 'Kernel image not found: %s\n' "$kernel" >&2
    exit 1
fi
if [[ ! -s "$rootfs" ]]; then
    printf 'Root filesystem image not found: %s\n' "$rootfs" >&2
    exit 1
fi

qemu_args=(
    -machine pc,accel=tcg
    -m 512M
    -smp 1
    -nic none
    -kernel "$kernel"
    -drive "file=$rootfs,if=virtio,format=raw"
    -append 'rootwait root=/dev/vda console=ttyS0,115200'
    -display none
    -monitor none
    -serial stdio
    -snapshot
    -no-reboot
)

if [[ -n "${MODULE_DISK:-}" ]]; then
    if [[ ! -s "$MODULE_DISK" ]]; then
        printf 'Module disk image not found: %s\n' "$MODULE_DISK" >&2
        exit 1
    fi
    qemu_args+=(-drive "file=$MODULE_DISK,if=virtio,format=raw")
fi

exec qemu-system-x86_64 "${qemu_args[@]}"
