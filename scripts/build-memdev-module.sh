#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
buildroot_output=${BUILDROOT_OUTPUT:-"$HOME/buildroot-output/rajos-qemu-external"}
kernel_dir=${LINUX_DIR:-"$buildroot_output/build/linux-6.18.66"}
cross_compile=${CROSS_COMPILE:-"$buildroot_output/host/bin/x86_64-linux-"}
mkfs_ext2=${MKFS_EXT2:-"$buildroot_output/host/sbin/mkfs.ext2"}
module_source="$repo_dir/drivers/memdev"
module_build="$buildroot_output/build/rajos-memdev-module"
test_build="$buildroot_output/build/rajos-memdev-test"
module_stage="$buildroot_output/build/rajos-memdev-stage"
module_disk="$buildroot_output/images/rajos-memdev.ext2"
module="$module_build/rajos_memdev.ko"
test_binary="$test_build/memdev_test"

if [[ ! -f "$kernel_dir/.config" ]]; then
    printf 'Kernel build configuration not found: %s\n' "$kernel_dir/.config" >&2
    exit 1
fi
if ! grep -q '^CONFIG_MODULES=y$' "$kernel_dir/.config"; then
    printf 'Kernel module support is disabled in %s\n' "$kernel_dir" >&2
    exit 1
fi
if ! grep -q '^CONFIG_MODULE_UNLOAD=y$' "$kernel_dir/.config"; then
    printf 'Kernel module unloading is disabled in %s\n' "$kernel_dir" >&2
    exit 1
fi
if ! grep -q '^CONFIG_DEVTMPFS=y$' "$kernel_dir/.config"; then
    printf 'devtmpfs support is disabled in %s\n' "$kernel_dir" >&2
    exit 1
fi
if [[ ! -s "$kernel_dir/Module.symvers" ]]; then
    printf 'Kernel symbol versions not found: %s/Module.symvers\n' "$kernel_dir" >&2
    exit 1
fi
if [[ "$(make -s -C "$kernel_dir" kernelrelease)" != "6.18.66" ]]; then
    printf 'Expected Linux 6.18.66 build tree: %s\n' "$kernel_dir" >&2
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

mkdir -p "$module_build" "$test_build" "$module_stage" "$buildroot_output/images"
cp "$module_source/Makefile" "$module_source/rajos_memdev.c" \
    "$module_source/rajos_memdev.h" "$module_build/"

make -C "$kernel_dir" \
    M="$module_build" \
    ARCH=x86 \
    CROSS_COMPILE="$cross_compile" \
    modules

"${cross_compile}gcc" -O2 -Wall -Wextra -Werror \
    "$repo_dir/tests/memdev_test.c" -o "$test_binary"

cp "$module" "$test_binary" "$module_stage/"
"$mkfs_ext2" -F -d "$module_stage" -L rajosmem -O '^64bit' \
    "$module_disk" 16M

printf 'Module: %s\n' "$module"
printf 'Test binary: %s\n' "$test_binary"
printf 'QEMU test disk: %s\n' "$module_disk"
