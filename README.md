# KernelSU Next kernel for PixelExperience Reborn (mondrian)

POCO F5 Pro / Redmi K60, Linux 5.10.236 GKI, for PixelExperience Reborn v1.0 (20261230)

- KernelSU Next v3.5.0 (33808), built in
- SUSFS v2.4.0 (up to `fecbf96`) and NoMount v2.4.1
- SUSFS is built in: the SUSFS module offered by the 3.5.0 manager is not needed
- Extras: BBRv3 (default), IPSet, CAKE, connmark, WireGuard, CIFS, Baseband-guard and Re-Kernel

**Verified**
- Built with AOSP clang r614150
- The 648 vendor modules of the 20261230 ROM match this kernel (0 different CRCs, 0 missing symbols)
- Boot, SELinux hide and SUSFS path and map hiding checked in an ARM64 emulator with the ROM's SELinux policy (not on real hardware)
- Not booted on a phone yet: test build, flash at your own risk

**Install**
- Back up your boot partition first
- Flash the zip from recovery or a kernel flasher; `-checkonly` only checks your ROM and flashes nothing
- Manager: https://github.com/KernelSU-Next/KernelSU-Next/releases/tag/v3.5.0

## Source

Base: Google android12-5.10 common kernel, commit `fb24cf99ad97` (tag line android12-5.10-2025-05_r6)
Apply `patches/ksunext.patch` with `git apply`. The `KernelSU` submodule in the patch is KernelSU-Next v3.5.0. Check it out in `KernelSU/` and apply `patches/ksunext-driver.patch` inside it with `git apply` (the SUSFS support for the driver)
`build.sh` is the build script that was used (GPL-2.0)
