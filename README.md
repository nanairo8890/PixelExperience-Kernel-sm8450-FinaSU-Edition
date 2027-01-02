# FinaSU LKM kernel for PixelExperience Reborn (mondrian)

![FinaSU LKM for PixelExperience Reborn](banner.gif)

POCO F5 Pro / Redmi K60, Linux 5.10.236 GKI, for PixelExperience Reborn v1.0 (20261230)

- FinaSU v2.3.1 (33499) as a kernel module (LKM) in the boot ramdisk, not built in: its app can update it without a new kernel
- NoMount comes with FinaSU
- SUSFS v2.4.0 as an optional module: `SUSFS-2.4.0-PE-Reborn-FinaSU-LKM.ko`
- Built into the kernel: BBRv3 (default), IPSet, CAKE, connmark, WireGuard, CIFS, Baseband-guard and Re-Kernel

**Verified**
- Built with AOSP clang r614150
- The 648 vendor modules of the 20261230 ROM match this kernel (0 different CRCs, 0 missing symbols)
- Booted in an ARM64 emulator with the ROM's SELinux policy: FinaSU, NoMount and SUSFS load as modules, root reaches only the apps that have it, and a hidden test path and map stay hidden from 200 apps
- The zip was installed in the emulator over a copy of the ROM's boot partition, from a recovery and the way `adb sideload` does it: only `boot` changes, and a damaged zip, another device or Magisk make it stop without flashing
- The same kernel source, built for another ROM, boots on a POCO F5 Pro with FinaSU v2.3.0, modules and SUSFS working. This exact zip has only run in the emulator: test build, flash at your own risk

**Install**
- Back up your boot partition first
- Flash the zip from recovery or a kernel flasher; `-checkonly` only checks your ROM and flashes nothing
- If Magisk is installed, remove it from its app first
- Manager: https://github.com/LyraVoid/FinaSU/releases/tag/v2.3.1
- Flash it again after every ROM update

**SUSFS, only if you need it**
- FinaSU v2.3.1 already has its own path hiding, so try that first; SUSFS also hides what apps see in their memory maps, but it makes opening files slower
- In the app, turn on the automatic safe mode, then import the `.ko` in the kernel modules page and load it once before loading it at boot
- BRENE needs the `.ko`: without it, it says Not Working. With it loaded at boot, it says Active, `GKI-LKM` and 11/10 features, and that count is normal
- The `.ko` only works with this kernel: remove it in the app before you flash another one

## Source

Base: Google android12-5.10 common kernel, commit `fb24cf99ad97` (tag line android12-5.10-2025-05_r6)
Apply `patches/` in order with `git am`; `build.sh` and `build-susfs.sh` are the scripts that were used (GPL-2.0)
`kernelsu.ko` and `ksuinit` are the official android12-5.10 files of [FinaSU v2.3.1](https://github.com/LyraVoid/FinaSU/releases/tag/v2.3.1), source at commit `2348cf05ca9460cb7f071621d6f65f17b16510eb`
`susfs-lkm/` is the source of the SUSFS module: [susfs4ksu-lkm](https://github.com/inforcqb/susfs4ksu-lkm) by inforcqb, 2.4.0-r9
`installer/` has the installer script and the source of its module check; the rest is [AnyKernel3](https://github.com/osm0sis/AnyKernel3)

Credits: FinaSU by LyraVoid, KernelSU by tiann, SUSFS by simonpunk, NoMount by maxsteeel, BBRv3 by WildKernels, Baseband-guard, Re-Kernel
