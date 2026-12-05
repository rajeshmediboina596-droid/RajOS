#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output=${ARM64_OUTPUT:-"$HOME/build-linux-arm64"}
cross_compile=${CROSS_COMPILE:-aarch64-linux-gnu-}
qemu=${QEMU_SYSTEM_AARCH64:-qemu-system-aarch64}
qemu_timeout=${QEMU_TIMEOUT:-90s}
dtb_file=${DTB_FILE:-}
test_dir="$output/rajos-arm64-qemu-test"
init_binary="$test_dir/init"
init_list="$test_dir/initramfs.list"
initramfs="$test_dir/initramfs.cpio.gz"
kernel="$output/arch/arm64/boot/Image"
init_cpio="$output/usr/gen_init_cpio"
log_file=${QEMU_LOG:-"$repo_dir/logs/qemu-v6.18.66-arm64.log"}

if [[ ! -s "$kernel" ]]; then
    printf 'ARM64 kernel image not found: %s\n' "$kernel" >&2
    exit 1
fi
if [[ ! -x "$init_cpio" ]]; then
    printf 'Kernel initramfs generator not found: %s\n' "$init_cpio" >&2
    exit 1
fi
if ! command -v "${cross_compile}gcc" >/dev/null 2>&1; then
    printf 'AArch64 cross-compiler not found: %sgcc\n' "$cross_compile" >&2
    exit 1
fi
if ! command -v "$qemu" >/dev/null 2>&1; then
    printf 'AArch64 QEMU executable not found: %s\n' "$qemu" >&2
    exit 1
fi
if [[ -n "$dtb_file" && ! -s "$dtb_file" ]]; then
    printf 'Device Tree file not found: %s\n' "$dtb_file" >&2
    exit 1
fi

mkdir -p "$test_dir" "$(dirname "$log_file")"
"${cross_compile}gcc" -static -O2 -Wall -Wextra -Werror \
    "$repo_dir/tests/arm64_qemu_init.c" -o "$init_binary"
{
    printf 'dir /dev 0755 0 0\n'
    printf 'nod /dev/console 0600 0 0 c 5 1\n'
    printf 'file /init %s 0755 0 0\n' "$init_binary"
} > "$init_list"
"$init_cpio" "$init_list" | gzip -n > "$initramfs"

qemu_args=(
    -machine virt
    -cpu cortex-a57
    -m 512M
    -nic none
    -kernel "$kernel"
    -initrd "$initramfs"
    -append 'console=ttyAMA0 rdinit=/init panic=1'
    -display none
    -monitor none
    -serial stdio
    -no-reboot
)
dtb_description="QEMU-generated"
if [[ -n "$dtb_file" ]]; then
    qemu_args+=(-dtb "$dtb_file")
    dtb_description="custom override"
fi

{
    printf 'QEMU: %s\n' "$("$qemu" --version | head -n 1)"
    printf 'Machine: virt; CPU: cortex-a57; memory: 512 MiB\n'
    printf 'Device Tree: %s\n' "$dtb_description"
    printf 'Kernel: arch/arm64/boot/Image\n'
    printf 'Initramfs: generated test initramfs\n\n'
} > "$log_file"

if ! timeout "$qemu_timeout" "$qemu" "${qemu_args[@]}" </dev/null 2>&1 |
    sed -E 's|\([^() ]+@[^() ]+\)|(builder@host)|g' >> "$log_file"; then
    cat "$log_file" >&2
    exit 1
fi

if ! grep -Fq '[RAJOS] PASS: machine=aarch64 release=6.18.66' "$log_file"; then
    cat "$log_file" >&2
    printf 'ARM64 QEMU init did not report the expected kernel identity\n' >&2
    exit 1
fi
if ! grep -Fq 'reboot: Power down' "$log_file"; then
    cat "$log_file" >&2
    printf 'ARM64 QEMU guest did not power off cleanly\n' >&2
    exit 1
fi

printf 'ARM64 QEMU test passed; log: %s\n' "$log_file"
