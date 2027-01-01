#!/bin/bash
# build-susfs.sh: builds the SUSFS module against that kernel (GPL-2.0)
set -euo pipefail
L=${1:-thin}; P=$HOME/finasu-lkm; K=$P/kernel; OUT=$P/out; S=$P/susfs-out; F=${2:-$P/susfs-lkm/kernel}
rm -rf "$S"; cp -r "$F" "$S"
[ -f "$OUT/Module.symvers" ] || cp "$OUT/vmlinux.symvers" "$OUT/Module.symvers"
export PATH="$HOME/clang-r614150/bin:$HOME/bin:$PATH" KBUILD_BUILD_USER=Nanairo KBUILD_BUILD_HOST=PixelExperience
MAKE=(nice -n 15 make -C "$K" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- PYTHON=python3)
[ -f "$OUT/scripts/module.lds" ] || "${MAKE[@]}" -s modules_prepare
"${MAKE[@]}" M="$S" -j6 KCFLAGS="-Wno-error -fmacro-prefix-map=$S/=" KBUILD_MODPOST_WARN=1 modules
ls -l "$S"/*.ko | awk '{print $5,$9}'
