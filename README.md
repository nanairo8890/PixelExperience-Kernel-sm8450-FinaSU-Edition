# FinaSU Plus kernel for PixelExperience Reborn (mondrian)

POCO F5 Pro / Redmi K60, Linux 5.10.236 GKI, for PixelExperience Reborn v1.0 (20261230)

- FinaSU v2.3.0 (33493), built in
- SUSFS v2.4.0 (up to `fecbf96`) and NoMount v2.4.1
- Extras: BBRv3 (default), IPSet, CAKE, connmark, WireGuard, CIFS, Baseband-guard and Re-Kernel

**Verified**
- Built with AOSP clang r614150
- The 648 vendor modules of the 20261230 ROM match this kernel (0 different CRCs, 0 missing symbols)
- Boot, SELinux hide and SUSFS path and map hiding checked in an ARM64 emulator with the ROM's SELinux policy (not on real hardware)
- Not booted on a phone yet: test build, flash at your own risk

**Install**
- Back up your boot partition first
- Flash the zip from recovery or a kernel flasher; `-checkonly` only checks your ROM and flashes nothing
- Manager: https://github.com/LyraVoid/FinaSU/releases/tag/v2.3.0

## Source

Base: Google android12-5.10 common kernel, commit `fb24cf99ad97` (tag line android12-5.10-2025-05_r6)
Apply `patches/` in order with `git am`, then check out the `KernelSU` submodule at `34e9932bf49b947e40475aea4b28d512b0a89777`
`build.sh` is the build script that was used (GPL-2.0)
