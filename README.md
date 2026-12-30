# KernelSU Next kernel for PixelExperience Reborn (mondrian)

POCO F5 Pro / Redmi K60, Linux 5.10.236 GKI, for PixelExperience Reborn v1.0 (20261230)

- KernelSU Next v3.4.2 (33355), built in
- NoMount v2.4.1; SUSFS is not built into this kernel
- Extras: BBRv3 (default), IPSet, CAKE, connmark, WireGuard, CIFS, Baseband-guard and Re-Kernel

**Verified**
- Built with AOSP clang r614150
- The 648 vendor modules of the 20261230 ROM match this kernel (0 different CRCs, 0 missing symbols)
- Not booted on a phone yet: test build, flash at your own risk

**Install**
- Back up your boot partition first
- Flash the zip from recovery or a kernel flasher; `-checkonly` only checks your ROM and flashes nothing
- Manager: https://github.com/KernelSU-Next/KernelSU-Next/releases/tag/v3.4.2

## Source

Base: Google android12-5.10 common kernel, commit `fb24cf99ad97` (tag line android12-5.10-2025-05_r6)
Apply `patches/ksunext.patch` with `git apply`. The `KernelSU` submodule in the patch is KernelSU-Next v3.4.2
`build.sh` is the build script that was used (GPL-2.0)
