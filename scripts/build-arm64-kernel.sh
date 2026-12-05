#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
linux_dir=${LINUX_DIR:-"$HOME/src/linux-arm64"}
output=${ARM64_OUTPUT:-"$HOME/build-linux-arm64"}
cross_compile=${CROSS_COMPILE:-aarch64-linux-gnu-}
jobs=${JOBS:-2}
log_file=${BUILD_LOG:-"$repo_dir/logs/kernel-v6.18.66-arm64-build.log"}

if [[ ! -f "$linux_dir/Makefile" ]]; then
    printf 'Linux source tree not found: %s\n' "$linux_dir" >&2
    exit 1
fi
if [[ -e "$linux_dir/.config" || -e "$linux_dir/include/config/auto.conf" ]]; then
    printf 'Source tree already has in-tree build artifacts: %s\n' "$linux_dir" >&2
    printf 'Use a clean source worktree with the separate ARM64 output directory.\n' >&2
    exit 1
fi
if [[ "$(make -s -C "$linux_dir" kernelversion)" != "6.18.66" ]]; then
    printf 'Expected Linux 6.18.66 source tree: %s\n' "$linux_dir" >&2
    exit 1
fi
if ! command -v "${cross_compile}gcc" >/dev/null 2>&1; then
    printf 'AArch64 cross-compiler not found: %sgcc\n' "$cross_compile" >&2
    exit 1
fi
if [[ ! "$jobs" =~ ^[1-9][0-9]*$ ]]; then
    printf 'JOBS must be a positive integer: %s\n' "$jobs" >&2
    exit 1
fi

mkdir -p "$output" "$(dirname "$log_file")"
{
    printf 'Linux source: %s\n' "$linux_dir"
    printf 'Linux version: %s\n' "$(make -s -C "$linux_dir" kernelversion)"
    printf 'Architecture: arm64\n'
    printf 'Cross-compiler: %s\n' "$("${cross_compile}gcc" --version | head -n 1)"
    printf 'Cross-compiler prefix: %s\n' "$cross_compile"
    printf 'Build jobs: %s\n' "$jobs"
    printf '\n== Configure arm64_defconfig ==\n'
    make -C "$linux_dir" O="$output" ARCH=arm64 \
        CROSS_COMPILE="$cross_compile" \
        KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=host defconfig
    printf '\n== Build Image and device trees ==\n'
    make -C "$linux_dir" O="$output" ARCH=arm64 \
        CROSS_COMPILE="$cross_compile" \
        KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=host \
        -j"$jobs" Image dtbs
    test -s "$output/arch/arm64/boot/Image"
    test -s "$output/vmlinux"
    dtb=$(find "$output/arch/arm64/boot/dts" -type f -name '*.dtb' -print -quit)
    if [[ -z "$dtb" ]]; then
        printf 'No ARM64 device-tree blobs were produced\n' >&2
        exit 1
    fi
    printf '\n== Verified outputs ==\n'
    file "$output/arch/arm64/boot/Image" "$output/vmlinux" "$dtb"
    sha256sum "$output/arch/arm64/boot/Image"
    printf 'Representative DTB: %s\n' "$dtb"
} 2>&1 | sed -E 's|/home/[^/ ]+|<HOME>|g' | tee "$log_file"
