### AnyKernel3 Ramdisk Mod Script
## FinaSU LKM kernel for PixelExperience Reborn mondrian (Linux 5.10.236 GKI), by Nanairo8890.
## Root goes in the ramdisk as a kernel module (LKM), so the FinaSU app can update it. Test build.
## FinaSU by LyraVoid, based on KernelSU by tiann; NoMount by maxsteeel, kernel source by Google (GPL-2.0).

properties() { '
kernel.string=FinaSU LKM Kernel 5.10.236-android12-9-Nanairo-FinaSU-LKM by Nanairo8890
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=mondrian
device.name2=mondrianin
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; }

BLOCK=boot
IS_SLOT_DEVICE=1
RAMDISK_COMPRESSION=auto
PATCH_VBMETA_FLAG=auto

. tools/ak3-core.sh

case "$SLOT" in
    _a) active_slot="A" ;;
    _b) active_slot="B" ;;
    *) abort "Unable to determine active A/B slot. Aborting..." ;;
esac

KMIDIR=$AKHOME/kmicheck

kmi_unmount() {
    [ "$kmi_mounted" ] && umount $KMIDIR/vendor_dlkm 2>/dev/null
    kmi_mounted=
    cd $AKHOME
}

kmi_check() {
    local dirs= sources= img rd comp name dev line ret

    case "$(basename "$ZIPFILE")" in
        *nocheck*)
            ui_print " Vendor module check: skipped (nocheck in the zip name)"
            return
            ;;
    esac
    mkdir -p $KMIDIR
    chmod 755 $BIN/kmicheck

    # vendor_boot: the first-stage modules, in one of the vendor ramdisks
    img=/dev/block/bootdevice/by-name/vendor_boot$SLOT
    if [ -e $img ] && dd if=$img of=$KMIDIR/vendor_boot.img bs=1048576 2>/dev/null; then
        mkdir -p $KMIDIR/vendor_boot
        cd $KMIDIR/vendor_boot
        # exits with 3 for a vendor_boot image; the ramdisks it wrote are what count
        magiskboot unpack $KMIDIR/vendor_boot.img >/dev/null 2>&1
        for rd in vendor_ramdisk/*.cpio ramdisk.cpio; do
            [ -f $rd ] || continue
            comp=$(magiskboot decompress $rd 2>&1 | grep -v 'raw' | sed -n 's;.*\[\(.*\)\];\1;p')
            if [ "$comp" ]; then
                mv -f $rd $rd.$comp
                magiskboot decompress $rd.$comp $rd >/dev/null 2>&1 || continue
            fi
            name=$KMIDIR/ramdisk-$(basename $rd .cpio)
            mkdir -p $name
            (cd $name && EXTRACT_UNSAFE_SYMLINKS=1 cpio -d -F $KMIDIR/vendor_boot/$rd -i 2>/dev/null)
            if ls $name/lib/modules/*.ko >/dev/null 2>&1; then
                dirs="$dirs $name/lib/modules"
                sources=vendor_boot
            fi
        done
        cd $AKHOME
        rm -rf $KMIDIR/vendor_boot $KMIDIR/vendor_boot.img
    fi

    # vendor_dlkm: the second-stage modules; mounted already when the ROM is running
    if [ "$SLOT" = "$(getprop ro.boot.slot_suffix 2>/dev/null)" ] && ls /vendor_dlkm/lib/modules/*.ko >/dev/null 2>&1; then
        dirs="$dirs /vendor_dlkm/lib/modules"
        sources="$sources vendor_dlkm"
    else
        for dev in /dev/block/mapper/vendor_dlkm$SLOT /dev/block/mapper/vendor_dlkm; do
            [ -e $dev ] || continue
            mkdir -p $KMIDIR/vendor_dlkm
            mount -o ro $dev $KMIDIR/vendor_dlkm 2>/dev/null || continue
            kmi_mounted=1
            if ls $KMIDIR/vendor_dlkm/lib/modules/*.ko >/dev/null 2>&1; then
                dirs="$dirs $KMIDIR/vendor_dlkm/lib/modules"
                sources="$sources vendor_dlkm"
            fi
            break
        done
    fi

    if [ ! "$dirs" ]; then
        kmi_unmount
        ui_print " Vendor module check: the ROM's modules could not be read; not checked"
        return
    fi
    ui_print " Checking the ROM's vendor modules ($(echo $sources | sed 's/ / + /'))..."

    # every symbol a module needs can only be checked when all modules are there
    case "$sources" in
        "vendor_boot vendor_dlkm") $BIN/kmicheck -u -m "$(cat $AKHOME/kmi.vermagic)" $AKHOME/kmi.symvers $dirs > $KMIDIR/report 2>&1 ;;
        *) $BIN/kmicheck -m "$(cat $AKHOME/kmi.vermagic)" $AKHOME/kmi.symvers $dirs > $KMIDIR/report 2>&1 ;;
    esac
    ret=$?
    kmi_unmount

    case $ret in
        0)
            ui_print " $(tail -n 1 $KMIDIR/report)"
            ;;
        1)
            while IFS= read -r line; do
                ui_print " $line"
            done < $KMIDIR/report
            abort " This ROM's vendor modules were built for a different kernel" \
                " (another KMI). With this kernel they would not load: no touch," \
                " Wi-Fi, audio or display, or no boot. Nothing was flashed." \
                " Use a build of the kernel made for this ROM's kernel version."
            ;;
        *)
            while IFS= read -r line; do
                ui_print " $line"
            done < $KMIDIR/report
            ui_print " Vendor module check: could not run; not checked"
            ;;
    esac
}

ui_print " "
ui_print " FinaSU LKM Kernel"
ui_print "   for PixelExperience Reborn (mondrian)"
ui_print "        by Nanairo8890"
ui_print " ==================================="
ui_print " Device   : POCO F5 Pro / Redmi K60"
ui_print " Codename : mondrian"
ui_print " Kernel   : 5.10.236-android12-9"
ui_print "            -Nanairo-FinaSU-LKM"
ui_print " Root     : FinaSU v2.3.0 (33493)"
ui_print "            as a module, in the ramdisk"
ui_print " App      : FinaSU v2.3.0"
ui_print " NoMount  : comes with FinaSU"
ui_print " SUSFS    : separate module (.ko)"
ui_print " Network  : BBRv3, IPSet, CAKE, connmark,"
ui_print "            WireGuard, CIFS"
ui_print " Security : Baseband-guard"
ui_print " Extras   : Re-Kernel"
ui_print " Slot     : ${active_slot}"
ui_print " Target   : ${BLOCK}"
ui_print " -----------------------------------"
ui_print " Test build"
ui_print " FinaSU by LyraVoid"
ui_print " KernelSU by tiann"
ui_print " NoMount by maxsteeel"
ui_print " ==================================="
ui_print " "

cd $AKHOME
sha256sum -c sumas >/dev/null 2>&1 || abort " The zip is damaged: download it again." \
    " Nothing was flashed."

kmi_check

# adb sideload hands every zip over as /sideload/package.zip, so the name alone is not enough
case "$(basename "$ZIPFILE")" in
    *checkonly*) check_only=1 ;;
esac
[ -f $AKHOME/solo-revisa ] && check_only=1
if [ "$check_only" ]; then
    ui_print " " " Check only: nothing was flashed."
    exit 0
fi

ui_print " "
ui_print " Replacing kernel Image and adding FinaSU..."
ui_print " "

split_boot

# FinaSU as a module: its init loads kernelsu.ko and then starts the real one, as its app does
cd $SPLITIMG
[ -f ramdisk.cpio ] || abort " This boot image has no ramdisk. Nothing was flashed."
magiskboot cpio ramdisk.cpio test
[ $? = 1 ] && abort " Magisk is installed. Remove it from its app first." " Nothing was flashed."
if ! magiskboot cpio ramdisk.cpio "exists kernelsu.ko"; then
    magiskboot cpio ramdisk.cpio "exists init" && ! magiskboot cpio ramdisk.cpio "exists init.real" \
        || abort " The ramdisk is not the one of a clean ROM. Nothing was flashed."
    magiskboot cpio ramdisk.cpio "mv init init.real" || abort " Patching the ramdisk failed. Nothing was flashed."
fi
magiskboot cpio ramdisk.cpio "add 0755 init $AKHOME/lkm/ksuinit" "add 0755 kernelsu.ko $AKHOME/lkm/kernelsu.ko" \
    || abort " Patching the ramdisk failed. Nothing was flashed."
cd $AKHOME

flash_boot

ui_print " "
ui_print " Installation complete."
ui_print " "
