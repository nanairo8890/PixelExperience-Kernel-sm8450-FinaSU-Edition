#!/bin/bash
# bash build_pe1230.sh finasu|finasuplus|bakasu  -> ~/pe/out-pe1230-<edicion>
set -euo pipefail
E=$1; P=$HOME/pe; OUT=$P/out-pe1230-$E
case $E in
 finasu) K=$P/wt-pe1230-finasu; FR=(rom-finasu) ;;
 finasuplus) K=$P/wt-pe1230-finasu; FR=(rom-finasu rom-extras) ;;
 bakasu) K=$P/wt-pe1230-bakasu; FR=(rom-bakasu rom-extras) ;;
esac
export PATH="$HOME/clang-r614150/bin:$HOME/bin:$PATH" HOSTCFLAGS="-DOPENSSL_IS_BORINGSSL -DOPENSSL_NO_ENGINE"
export KBUILD_BUILD_USER=Nanairo KBUILD_BUILD_HOST=PixelExperience
MAKE=(make -C "$K" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- PYTHON=python3)
[ $E = bakasu ] || MAKE+=(KSU_REQUIRE_PREINIT=1 KSU_EXPECTED_SIZE2=0x02cc KSU_EXPECTED_HASH2=2d89b50aaf1db013c2b6738f973f48b62ea21a3a8d7216bfec3521065d448458 KSU_SECOND_SIGNATURE_RELEASE=1)
: > "$K/.scmversion"; rm -rf "$OUT"; mkdir -p "$OUT"
"${MAKE[@]}" -s gki_defconfig >/dev/null 2>&1 || true
"${MAKE[@]}" -s gki_defconfig
(cd "$K" && scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" $(printf "scripts/nanairo/configs/%s.config " "${FR[@]}") >/dev/null)
"$K/scripts/config" --file "$OUT/.config" -d LTO_CLANG_FULL -e LTO_CLANG_THIN
[ $E != finasu ] || "$K/scripts/config" --file "$OUT/.config" -d BBG -d REKERNEL --set-str LOCALVERSION "-Nanairo-FinaSU"
"${MAKE[@]}" -s olddefconfig
req="KSU KSU_SUSFS NOMOUNT CFI_CLANG MODVERSIONS"; [ $E = finasu ] || req="$req BBG REKERNEL TCP_CONG_BBR3 IP_SET NET_SCH_CAKE CIFS"
for o in $req; do grep -q "^CONFIG_$o=y" "$OUT/.config" || { echo "[!] falta CONFIG_$o"; exit 1; }; done
"${MAKE[@]}" -s prepare; "${MAKE[@]}" -s headers
"${MAKE[@]}" -j16 Image KCFLAGS="-Wno-error"
echo "release: $("${MAKE[@]}" -s kernelrelease)"
