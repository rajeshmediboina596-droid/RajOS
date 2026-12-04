#!/usr/bin/env bash
set -euo pipefail

linux_dir=${LINUX_DIR:-"$HOME/src/linux"}
initramfs=${INITRAMFS:-"$HOME/rajOS-initramfs.cpio.gz"}
kernel="$linux_dir/arch/x86/boot/bzImage"

if [[ ! -s "$kernel" ]]; then
    printf 'Kernel image not found: %s\n' "$kernel" >&2
    exit 1
fi
if [[ ! -s "$initramfs" ]]; then
    printf 'Initramfs not found: %s\n' "$initramfs" >&2
    exit 1
fi

exec qemu-system-x86_64 \
    -machine pc,accel=tcg \
    -m 512M \
    -smp 1 \
    -nic none \
    -kernel "$kernel" \
    -initrd "$initramfs" \
    -append 'console=ttyS0,115200 rdinit=/init panic=1' \
    -display none \
    -monitor none \
    -serial stdio \
    -no-reboot
