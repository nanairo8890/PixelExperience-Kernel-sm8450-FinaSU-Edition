#!/bin/bash
# build.sh: the build script that was used (GPL-2.0)
set -euo pipefail
L=thin; P=$HOME/finasu-lkm; K=$P/kernel; OUT=$P/out
# $K is the Google kernel with patches/ applied
git -C $K log -1 --format='source: %h %s'
export PATH="$HOME/clang-r614150/bin:$HOME/bin:$PATH" HOSTCFLAGS="-DOPENSSL_IS_BORINGSSL -DOPENSSL_NO_ENGINE" KBUILD_BUILD_USER=Nanairo KBUILD_BUILD_HOST=PixelExperience
MAKE=(make -C "$K" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- PYTHON=python3)
: > "$K/.scmversion"; mkdir -p "$OUT"
"${MAKE[@]}" -s gki_defconfig > /dev/null 2>&1 || true; "${MAKE[@]}" -s gki_defconfig
(cd "$K" && scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" scripts/nanairo/configs/rom-extras.config > /dev/null)
C=("$K/scripts/config" --file "$OUT/.config"); "${C[@]}" -d KSU -d KSU_SUSFS -d NOMOUNT --set-str LOCALVERSION "-android12-9-Nanairo-FinaSU-LKM" -d LOCALVERSION_AUTO
[ $L = full ] || "${C[@]}" -d LTO_CLANG_FULL -e LTO_CLANG_THIN
"${MAKE[@]}" -s olddefconfig
for o in KSU KSU_SUSFS NOMOUNT; do ! grep -q "^CONFIG_$o=y" "$OUT/.config" || { echo "[!] CONFIG_$o is still built in"; exit 1; }; done
for o in CFI_CLANG MODVERSIONS KPROBES KALLSYMS_ALL BBG REKERNEL TCP_CONG_BBR3 IP_SET NET_SCH_CAKE CIFS WIREGUARD; do grep -q "^CONFIG_$o=y" "$OUT/.config" || { echo "[!] missing CONFIG_$o"; exit 1; }; done
"${MAKE[@]}" -s prepare; "${MAKE[@]}" -s headers
nice -n 15 "${MAKE[@]}" -j10 Image KCFLAGS="-Wno-error"
echo "release: $("${MAKE[@]}" -s kernelrelease)"; ls -l "$OUT/arch/arm64/boot/Image" | awk '{print $5,$9}'
