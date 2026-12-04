#!/usr/bin/env bash
set -euo pipefail

repo_root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
busybox=${BUSYBOX:-/bin/busybox}
output=${1:-"$HOME/rajOS-initramfs.cpio.gz"}

if [[ ! -x "$busybox" ]]; then
    printf 'Static BusyBox not found or not executable: %s\n' "$busybox" >&2
    exit 1
fi

applets=$("$busybox" --list)
for applet in sh mount uname poweroff; do
    if ! grep -Fxq "$applet" <<< "$applets"; then
        printf 'Required BusyBox applet is missing: %s\n' "$applet" >&2
        exit 1
    fi
done

rootfs=$(mktemp -d)
trap 'rm -rf "$rootfs"' EXIT

mkdir -p "$rootfs"/{bin,dev,proc,sys}
cp "$busybox" "$rootfs/bin/busybox"
for applet in sh mount uname poweroff; do
    ln -s busybox "$rootfs/bin/$applet"
done
install -m 0755 "$repo_root/configs/qemu/init" "$rootfs/init"

mkdir -p "$(dirname "$output")"
(
    cd "$rootfs"
    find . -print0 | cpio --null --create --format=newc --quiet | gzip -9
) > "$output"

printf 'Created initramfs: %s\n' "$output"
ls -lh "$output"
