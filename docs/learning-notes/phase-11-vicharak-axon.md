# Phase 11: Vicharak Axon board-specific build

## Board and revision scope

The selected target is Vicharak Axon (Rockchip RK3588), using the vendor's
`rk3588_axon.mk` Linux profile. The profile builds the vendor DTB
`rk3588-axon-linux`. Its DTS model string is
`Vicharak RK3588 AXON VO.2 LINUX` (the literal spelling uses the letter
`O`). The same kernel tree contains Axon V0.3
camera and display overlays, while Vicharak's current downloads include
V0.3 pinout and mechanical files. This is a revision mismatch in the
published software/hardware material, not proof of the revision of any
physical board. No physical unit was available to identify.

The build therefore demonstrates the vendor's Axon Linux profile only.
It does not establish that the generated image is suitable for a particular
board revision. No bootloader or board storage was written.

## Vendor source and build profile

Vicharak's build documentation points to its Linux 6.1 kernel branch. The
documented `rockchip-linux-kernel` repository URL now resolves to
`vicharak-in/vicharak-linux-kernel`. The source used for this build is pinned
to commit `28ff91f0fae0a894625a58ff8f9d82fec3abd553`; the kernel Makefile
identifies it as Linux `6.1.75`. Its build-script submodule is pinned to
`7d860c9806b26640e824be82656c0df9fbe69565`.

The selected profile specifies:

- `rockchip_linux_defconfig` plus the `rk3588_axon.config` fragment.
- ARM64, standalone Clang 17, and loadable modules.
- DTB target `rk3588-axon-linux`.
- FAT/extlinux boot-image packaging.

The vendor build script obtains its specified Clang 17 toolchain. On this
WSL host, `nproc --all` reported 12 CPUs but only 3.5 GiB RAM was available.
The build was limited to two jobs to reduce memory pressure; this changes
only the build's reported job count and does not modify vendor source.

The unmodified vendor source did not compile with its selected Clang 17:
`drivers/media/i2c/imx519.c` places a declaration directly after two
`case` labels, which Clang rejects. The tracked patch
[`0001-imx519-case-scope.patch`](../../patches/vicharak-axon/0001-imx519-case-scope.patch)
adds a compound scope around that case body without changing its logic.
The successful build uses this explicit downstream patch; it is not a
claim that the pinned vendor source builds unmodified.

## Reproducing the build

On a Linux host with the vendor-documented dependencies installed:

```sh
git clone --branch 6.1 --recurse-submodules \
  https://github.com/vicharak-in/vicharak-linux-kernel.git
cd vicharak-linux-kernel
git checkout 28ff91f0fae0a894625a58ff8f9d82fec3abd553
git submodule update --init --recursive
git apply /path/to/RAJOS/patches/vicharak-axon/0001-imx519-case-scope.patch
./vicharak/build.sh lunch
```

Select option `3` (`rk3588_axon.mk`) at the interactive profile menu, then
verify the selection and run the kernel build:

```sh
./vicharak/build.sh info
nproc() { printf '2\n'; }
export -f nproc
./vicharak/build.sh kernel
```

The `nproc` override is optional and is specific to the memory-constrained
WSL environment used for this build. The vendor script handles the
cross-compiler and packaging steps.

## Upstream comparison

At upstream Linux v6.1, the queried `rk3588.dtsi` and Axon DTS paths are
absent. The vendor's 6.1 tree supplies the RK3588 platform files and its
`rk3588-axon-linux.dts` board target. Current upstream Linux has since
included RK3588 support and an Axon board DTS named
`rk3588-vicharak-axon.dts`, listed in the Rockchip DTB Makefile. That file
uses the model `Vicharak Axon` and is not the same filename or revision
label as the vendor 6.1 target. This is a path-level comparison, not a
driver-by-driver review or an assertion that the vendor image and current
upstream are interchangeable.

- [Vendor kernel branch](https://github.com/vicharak-in/vicharak-linux-kernel/tree/6.1)
- [Vendor Axon Linux DTS](https://github.com/vicharak-in/vicharak-linux-kernel/blob/28ff91f0fae0a894625a58ff8f9d82fec3abd553/arch/arm64/boot/dts/rockchip/rk3588-axon-linux.dts)
- [Upstream Linux v6.1 Rockchip DTS directory](https://github.com/torvalds/linux/tree/v6.1/arch/arm64/boot/dts/rockchip)
- [Current upstream Axon DTS](https://github.com/torvalds/linux/blob/28a23309c8e40d651faf4cc3cc9b71458a11b987/arch/arm64/boot/dts/rockchip/rk3588-vicharak-axon.dts)
- [Current upstream Rockchip DTB Makefile](https://github.com/torvalds/linux/blob/28a23309c8e40d651faf4cc3cc9b71458a11b987/arch/arm64/boot/dts/rockchip/Makefile)

## Build result and boot limitations

The vendor build script completed successfully with the tracked patch.
`kernelrelease` reports `6.1.75+`; the `+` suffix indicates the source tree
was modified. The standalone compiler was Clang 17.0.3. Verified outputs:

- `Image`: 42,328,576 bytes.
- `rk3588-axon-linux.dtb`: 279,117 bytes; compiled model string is
  `Vicharak RK3588 AXON VO.2 LINUX`.
- `modules_rk3588_axon.tar.gz`: 5,528,501 bytes; the installed module tree
  contains 475 `.ko` files.
- `boot-05.12.26.img`: 52,428,800 bytes, confirmed as a FAT16 boot
  partition. Its extlinux configuration references the matching
  `Image-6.1.75+` and Axon DTB.

Artifact SHA-256 values and the concise build record are in
[`../../logs/vicharak-axon-kernel-build.log`](../../logs/vicharak-axon-kernel-build.log).
The build emitted 47 warning lines, mainly Kconfig override notices, plus
an unused IMX519 variable warning, a vendor Mali pragma warning, and a FAT
label warning. It completed with no compiler errors after the patch.

The build creates kernel and board DT artifacts; it does not demonstrate a
boot. QEMU's available ARM64 machine list has no RK3588 board model, so
QEMU's generic `virt` machine is not valid evidence for an Axon boot. The
vendor's U-Boot guide links to
`vicharak-in/rockchip-linux-u-boot`, which returned 404 during this research.
The available `u-boot-scripts` repository contains build helpers, not the
bootloader source. U-Boot was not built.

No flashing, `dd`, recovery, or physical-board testing was performed. The
board's published revision discrepancy and the unavailable bootloader source
must be resolved before attempting a hardware boot.

## References

- [Vicharak Axon getting-started guide](https://docs.vicharak.in/vicharak_sbcs/axon/axon-getting-started/)
- [Vicharak Axon Linux kernel build instructions](https://docs.vicharak.in/vicharak_sbcs/axon/axon-linux/linux-development-guide/linux-kernel/)
- [Vicharak Axon downloads and V0.3 hardware files](https://docs.vicharak.in/vicharak_sbcs/axon/axon-downloads/)
- [Vicharak Axon U-Boot build and recovery guide](https://docs.vicharak.in/vicharak_sbcs/axon/axon-linux/linux-development-guide/u-boot/build-u-boot/)
- [Linux ARM64 boot protocol](https://docs.kernel.org/arch/arm64/booting.html)
