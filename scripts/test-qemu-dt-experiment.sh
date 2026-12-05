#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output=${ARM64_OUTPUT:-"$HOME/build-linux-arm64"}
qemu=${QEMU_SYSTEM_AARCH64:-qemu-system-aarch64}
dtc="$output/scripts/dtc/dtc"
fdtoverlay="$output/scripts/dtc/fdtoverlay"
test_dir="$output/rajos-dt-experiment"
base_dtb="$test_dir/virt.dtb"
base_dts="$test_dir/virt.dts"
overlay="$test_dir/disable-gpio-keys.dtbo"
changed_dtb="$test_dir/virt-disabled-gpio-keys.dtb"
changed_dts="$test_dir/virt-disabled-gpio-keys.dts"
baseline_log="$test_dir/qemu-baseline.log"
overlay_log="$test_dir/qemu-overlay.log"
log_file=${DT_EXPERIMENT_LOG:-"$repo_dir/logs/qemu-v6.18.66-dt-experiment.log"}

if [[ ! -s "$output/arch/arm64/boot/Image" ]]; then
    printf 'ARM64 kernel image not found: %s\n' \
        "$output/arch/arm64/boot/Image" >&2
    exit 1
fi
if [[ ! -x "$dtc" || ! -x "$fdtoverlay" ]]; then
    printf 'Device Tree tools are missing from the ARM64 kernel build output\n' >&2
    exit 1
fi
if ! command -v "$qemu" >/dev/null 2>&1; then
    printf 'AArch64 QEMU executable not found: %s\n' "$qemu" >&2
    exit 1
fi

mkdir -p "$test_dir" "$(dirname "$log_file")"
"$qemu" \
    -machine "virt,dumpdtb=$base_dtb" \
    -cpu cortex-a57 \
    -m 512M \
    -display none \
    -monitor none \
    -serial none \
    -nic none

"$dtc" -I dtb -O dts -o "$base_dts" "$base_dtb"
if ! grep -Fq 'gpio-keys {' "$base_dts"; then
    printf 'QEMU virt Device Tree has no /gpio-keys node\n' >&2
    exit 1
fi

"$dtc" -@ -I dts -O dtb -o "$overlay" \
    "$repo_dir/configs/qemu/disable-gpio-keys.dtso"
"$fdtoverlay" -i "$base_dtb" -o "$changed_dtb" "$overlay"
"$dtc" -I dtb -O dts -o "$changed_dts" "$changed_dtb"
if ! grep -A5 -F 'gpio-keys {' "$changed_dts" |
    grep -Fq 'status = "disabled";'; then
    printf 'Applied DT overlay did not disable /gpio-keys\n' >&2
    exit 1
fi

QEMU_LOG="$baseline_log" \
    bash "$repo_dir/scripts/test-arm64-qemu.sh"
if ! grep -Fq 'input: gpio-keys' "$baseline_log"; then
    printf 'Baseline QEMU boot did not register gpio-keys\n' >&2
    exit 1
fi

DTB_FILE="$changed_dtb" QEMU_LOG="$overlay_log" \
    bash "$repo_dir/scripts/test-arm64-qemu.sh"
if grep -Fq 'input: gpio-keys' "$overlay_log"; then
    printf 'gpio-keys unexpectedly registered with status=disabled\n' >&2
    exit 1
fi
if ! grep -Fq 'console [ttyAMA0] enabled' "$overlay_log"; then
    printf 'Serial console did not remain available after the DT overlay\n' >&2
    exit 1
fi

{
    printf 'QEMU virt Device Tree experiment: disable /gpio-keys\n'
    printf 'Change: set status = "disabled" in a local DT overlay.\n'
    printf 'Kernel: Linux v6.18.66 ARM64; machine virt; CPU cortex-a57; memory 512 MiB\n'
    printf 'QEMU: %s\n' "$("$qemu" --version | head -n 1)"
    printf 'DTC: %s\n' "$("$dtc" --version | head -n 1)"
    printf 'Overlay: configs/qemu/disable-gpio-keys.dtso\n'
    printf 'Baseline: gpio-keys was registered; serial init test passed.\n'
    grep -E '^Device Tree:|input: gpio-keys|\[RAJOS\] PASS:|reboot: Power down' \
        "$baseline_log"
    printf '\nOverlay: gpio-keys registration absent; serial console remained active.\n'
    grep -E '^Device Tree:|console \[ttyAMA0\] enabled|\[RAJOS\] PASS:|reboot: Power down' \
        "$overlay_log"
} > "$log_file"

printf 'QEMU Device Tree experiment passed; log: %s\n' "$log_file"
