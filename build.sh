#!/bin/bash
# bash build_pe1230_new.sh multiksu|sukisu-nova  -> ~/pe/out-pe1230-<edicion>
set -euo pipefail
E=$1; P=$HOME/pe; OUT=$P/out-pe1230-$E
case $E in multiksu) K=$P/new/multiksu-src; N=MultiKSU ;; sukisu-nova) K=$P/new/nova-src; N=SukiSU-Nova ;; ksunext) K=$P/wt-pe1230-next; N=KernelSU-Next ;; *) exit 2 ;; esac
export PATH="$HOME/clang-r614150/bin:$HOME/bin:$PATH"
M=(make -C "$K" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu- LOCALVERSION= PYTHON=python3
   HOSTCFLAGS="-DOPENSSL_IS_BORINGSSL -DOPENSSL_NO_ENGINE" KCFLAGS=-Wno-error KBUILD_BUILD_USER=Nanairo KBUILD_BUILD_HOST=PixelExperience)
: > "$K/.scmversion"; rm -rf "$OUT"; mkdir -p "$OUT"
"${M[@]}" -s gki_defconfig
(cd "$K" && scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" scripts/nanairo/configs/rom-extras.config >/dev/null)
O=(--disable LTO_CLANG_FULL --enable LTO_CLANG_THIN --set-str LOCALVERSION "-Nanairo-$N" --enable KSU --disable KSU_DEBUG --enable NOMOUNT)
[ $E = ksunext ] || for x in '' _SUS_PATH _SUS_MOUNT _SUS_KSTAT _SUS_MAP _SPOOF_UNAME _ENABLE_LOG _HIDE_KSU_SUSFS_SYMBOLS _SPOOF_CMDLINE_OR_BOOTCONFIG _OPEN_REDIRECT _PRIORITY_UID_FILTER; do O+=(--enable KSU_SUSFS$x); done
if [ $E = multiksu ]; then
  O+=(--disable KSU_TAMPER_SYSCALL_TABLE --disable KSU_HACK_ARM64_BRANCH_LINK --disable KSU_LSM_SECURITY_HOOKS --enable KSU_FEATURE_ADBROOT
      --disable KSU_HOSTSREDIRECT --enable KSU_ENABLE_FULL_UID_CHECKS --disable KSU_NOPRINTK --disable KSU_SHELL_HAS_SU_ALWAYS)
elif [ $E = sukisu-nova ]; then
  O+=(--enable KSU_MANUAL_SU)
fi
"$K/scripts/config" --file "$OUT/.config" "${O[@]}"
"${M[@]}" -s olddefconfig
req="KSU NOMOUNT MODVERSIONS CFI_CLANG BBG REKERNEL TCP_CONG_BBR3 IP_SET NET_SCH_CAKE CIFS KPROBES KALLSYMS_ALL"
[ $E = ksunext ] || req="$req KSU_SUSFS"
[ $E != multiksu ] || req="$req KSU_ENABLE_FULL_UID_CHECKS"
for o in $req; do grep -q "^CONFIG_$o=y" "$OUT/.config" || { echo "[!] falta CONFIG_$o"; exit 1; }; done
"${M[@]}" -s prepare; "${M[@]}" -s headers
"${M[@]}" -j16 Image
echo "release: $("${M[@]}" -s kernelrelease)"
