# Phase 10: U-Boot and Device Tree

## Boot flow and U-Boot

On ARM64, a bootloader such as U-Boot initializes enough platform state to
load the Linux `Image`, optional initramfs, and the board's Device Tree Blob
(DTB) into memory. It then transfers control to the kernel with the DTB
address. The DTB describes the hardware the kernel should discover; it is
not a substitute for initializing that hardware.

U-Boot's `booti` command boots an AArch64 flat `Image`. Environment
variables can hold values such as kernel, initramfs, and DTB addresses:
`env set` changes the in-memory environment, while `env save` asks U-Boot
to persist it to the configured environment storage. These commands and
boot flow were studied from the official documentation; this phase did not
run U-Boot or write persistent bootloader settings.

## Device Tree and driver trace

A DTS is a human-readable hardware description; the compiled DTB is the
binary form passed to the kernel. Nodes group devices and their properties.
For example, `compatible` identifies a device type, `reg` describes its
address range, and `interrupts` describes interrupt wiring. The kernel uses
these descriptions to populate devices and bind drivers.

For this phase, QEMU 8.2.2 generated the Device Tree for its generic ARM64
`virt` machine using `-machine virt,dumpdtb=...`. The generated tree is not
a physical-board DTS. The kernel under test is Linux v6.18.66 at commit
`2c7bb1d0212c23234a9f85123eb7a36eecc76776`. The `/chosen` node sets
`stdout-path` to `/pl011@9000000`, identifying the PL011 serial console.
The PL011 binding and Linux source are in
`Documentation/devicetree/bindings/serial/pl011.yaml` and
`drivers/tty/serial/amba-pl011.c`; the early console matches
`arm,pl011`, while the regular driver registers on the AMBA bus.

The tested peripheral-to-driver trace uses the virtual power key:

1. The root `/gpio-keys` node has `compatible = "gpio-keys"`. Its `poweroff`
   child describes a GPIO through a phandle to QEMU's PL061 controller and
   sets the Linux key code and label.
2. The Linux binding is
   `Documentation/devicetree/bindings/input/gpio-keys.yaml`.
3. `drivers/input/keyboard/gpio_keys.c` matches `"gpio-keys"` in
   `gpio_keys_of_match`; the platform driver's probe reads the child node
   and registers the input device.
4. The baseline QEMU boot log confirms registration as `input: gpio-keys`.

## Safe emulator experiment

The overlay in `configs/qemu/disable-gpio-keys.dtso` sets
`status = "disabled"` on `/gpio-keys`. The test script dumps a fresh QEMU
`virt` DTB, compiles and applies the overlay with the kernel build's
`dtc`/`fdtoverlay`, then boots once with the generated baseline DTB and once
with the modified DTB:

```sh
ARM64_OUTPUT="$HOME/build-linux-arm64" \
  bash scripts/test-qemu-dt-experiment.sh
```

The test verifies that baseline boot registers `gpio-keys`, the overlay
boot does not, and the PL011 console and ARM64 init test still work. Both
boots report the expected Linux 6.18.66 ARM64 identity and power QEMU off
cleanly. The captured comparison is in
[`../../logs/qemu-v6.18.66-dt-experiment.log`](../../logs/qemu-v6.18.66-dt-experiment.log).
Generated DTBs, overlay binaries, and intermediate logs stay in the
build-output directory.

## Limits and references

This validates a Device Tree change only on QEMU's generic `virt` machine;
it does not validate U-Boot, a Vicharak board, physical hardware, or any
board-specific boot chain. The overlay changes only the disposable
emulator-generated DTB and does not modify the kernel or host hardware.

- [U-Boot `booti` command](https://docs.u-boot.org/en/latest/usage/cmd/booti.html)
- [U-Boot environment](https://docs.u-boot.org/en/latest/usage/environment.html)
- [Linux Device Tree usage model](https://docs.kernel.org/devicetree/usage-model.html)
- [Linux ARM64 boot protocol](https://docs.kernel.org/arch/arm64/booting.html)
- [QEMU ARM `virt` machine](https://www.qemu.org/docs/master/system/arm/virt.html)
