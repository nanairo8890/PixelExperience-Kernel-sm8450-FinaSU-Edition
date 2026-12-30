# KernelSU Multi kernel for PixelExperience Reborn (mondrian)

POCO F5 Pro / Redmi K60, Linux 5.10.236 GKI, for PixelExperience Reborn v1.0 (20261230)

- KernelSU Multi v3.3.2 (32780) by MasMasBertelur, built in
- SUSFS v2.4.0 (up to `fecbf96`) and NoMount v2.4.1
- Extras: BBRv3 (default), IPSet, CAKE, connmark, WireGuard, CIFS, Baseband-guard and Re-Kernel

**Verified**
- Built with AOSP clang r614150
- The 648 vendor modules of the 20261230 ROM match this kernel (0 different CRCs, 0 missing symbols)
- Not booted on a phone yet: test build, flash at your own risk

**Install**
- Back up your boot partition first
- Flash the zip from recovery or a kernel flasher; `-checkonly` only checks your ROM and flashes nothing
- Manager: the app of KernelSU, KernelSU-Next, BakaSU, FinaSU or SukiSU

## Source

Base: Google android12-5.10 common kernel, commit `fb24cf99ad97` (tag line android12-5.10-2025-05_r6)
Apply `patches/multiksu.patch` with `git apply`. The root driver sources are included in `KernelSU/`, with the changes used in this build
`build.sh` is the build script that was used (GPL-2.0)
