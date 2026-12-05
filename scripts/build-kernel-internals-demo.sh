#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
buildroot_output=${BUILDROOT_OUTPUT:-"$HOME/buildroot-output/rajos-qemu-external"}
cross_compile=${CROSS_COMPILE:-"$buildroot_output/host/bin/x86_64-linux-"}
mkfs_ext2=${MKFS_EXT2:-"$buildroot_output/host/sbin/mkfs.ext2"}
test_build="$buildroot_output/build/rajos-internals-demo"
test_stage="$buildroot_output/build/rajos-internals-stage"
test_disk="$buildroot_output/images/rajos-internals.ext2"
test_binary="$test_build/kernel_internals_demo"

if [[ ! -x "$buildroot_output/target/usr/bin/strace" ]]; then
    printf 'Buildroot strace package is missing; enable BR2_PACKAGE_STRACE\n' >&2
    exit 1
fi
if [[ ! -x "${cross_compile}gcc" ]]; then
    printf 'Cross-compiler not found: %sgcc\n' "$cross_compile" >&2
    exit 1
fi
if [[ ! -x "$mkfs_ext2" ]]; then
    printf 'ext2 image tool not found: %s\n' "$mkfs_ext2" >&2
    exit 1
fi

mkdir -p "$test_build" "$test_stage" "$buildroot_output/images"
"${cross_compile}gcc" -O2 -Wall -Wextra -Werror -pthread \
    "$repo_dir/tests/kernel_internals_demo.c" -o "$test_binary"
cp "$test_binary" "$test_stage/"
"$mkfs_ext2" -F -d "$test_stage" -L rajosinternals -O '^64bit' \
    "$test_disk" 16M

printf 'Demo binary: %s\n' "$test_binary"
printf 'QEMU test disk: %s\n' "$test_disk"
