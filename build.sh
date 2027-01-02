#!/bin/sh
# Build every driver and package, run the host tests, and lay out the
# release in dist/ - what goes on the USB stick:
#
#   dist/WIN98PC/SETUP.EXE   the setup: every driver and program is a
#                               check box in its Select Components page.
#                               It installs from the two folders below.
#   dist/WIN98PC/Programs/       one folder per program, with its DLL / VxD
#   dist/WIN98PC/Drivers/        one folder per device: driver and INF
#   dist/WIN98PC/README.TXT
#
# and the same as one archive: release/win98pc-<version>.zip
#
# Intermediate files go to build/.
#
# Needs: clang, python3, perl, openssl, zip,
#        i686-w64-mingw32-gcc (brew install mingw-w64).
set -eu
root=$(cd "$(dirname "$0")" && pwd)
version=$(cat "$root/VERSION")
b=$root/build
dist=$root/dist
for t in clang python3 perl openssl zip i686-w64-mingw32-gcc; do
    command -v "$t" >/dev/null 2>&1 || { echo "missing tool: $t" >&2; exit 1; }
done
rm -rf "$b" "$dist"
mkdir -p "$b/sys"
crlf() { perl -pe 's/\r?\n/\r\n/' "$1" > "$2"; }

# machines/<model>/: what is kept here for one computer model (audio-hda,
# display-velocity9x, system-inf). MACHINE picks the model; there is one.
# win98-drivers/ and win98-apps/: our drivers and programs, as git submodules:
# each is fixed to one commit, and is built here from its source.
machine=${MACHINE:-sony-vaio-vpcw11s1e}
D=$root/machines/$machine
[ -d "$D" ] || { echo "no machines/$machine" >&2; exit 1; }
for r in win98-drivers win98-apps; do
    [ -f "$root/$r/build.sh" ] || { echo "$r/ is empty. Run: git submodule update --init" >&2; exit 1; }
    echo "== $r $(git -C "$root/$r" log -1 --format='%h %s')"
    rm -rf "$root/$r/build"
done
DRV=$root/win98-drivers/build
APP=$root/win98-apps/build
# only the folders Setup installs from; they do not depend on each other, so
# they are built at the same time
jobs=
part() {
    (cd "$root/$1" && ./build.sh "$2") > "$b/$1-$2.log" 2>&1 &
    jobs="$jobs $!:$1-$2"
}
for p in cards camera laptop network bluetooth video; do part win98-drivers $p; done
for p in camera laptop network bluetooth; do part win98-apps $p; done
bad=0
for j in $jobs; do
    if wait "${j%%:*}"; then
        echo "   built ${j#*:}"
    else
        echo "${j#*:} did not build:" >&2
        tail -30 "$b/${j#*:}.log" >&2
        bad=1
    fi
done
[ $bad = 0 ] || exit 1
# Network Tray and its VxD come from two repositories and must fit
NETVXD=W98WIFI.VXD
grep -aq "$NETVXD" "$APP/network/NETTRAY.EXE" || {
    echo "NETTRAY.EXE in win98-apps does not use $NETVXD: see \"Taking newer drivers and programs\" in README.md" >&2
    exit 1
}

echo "== System"
s=$b/sys
crlf "$D/system-inf/SYSNUL98.INF" "$s/SYSNUL98.INF"
crlf "$D/system-inf/VAIOLCD.INF" "$s/VAIOLCD.INF"

S=$dist/WIN98PC
R=$S/Drivers
G=$S/Programs
mkdir -p "$G" "$R/System-Devices" "$R/Ricoh-SD" "$R/Webcam" "$R/Memory-Stick" \
         "$R/Ethernet" "$R/Wi-Fi-Atheros-AR9285" "$R/Bluetooth" "$R/Audio-HDA" "$R/Display-Velocity9x" \
         "$R/Video-Crystal-HD"
"$root/setup/build.sh" "$S"
# one folder per program, with the DLL and VxD it uses
mkdir -p "$G/Network-Tray" "$G/BtTray" "$G/Camera" "$G/Laptop-Manager/Samsung-N150" "$G/FnKeys"
cp "$APP/network/NETTRAY.EXE" "$DRV/network/$NETVXD" "$G/Network-Tray/"
cp "$APP/bluetooth/BTTRAY.EXE" "$G/BtTray/"
cp "$APP/camera/CAMERA.EXE" "$G/Camera/"
cp "$APP/laptop/LAPMGR.EXE" "$DRV/laptop/W98CPU.VXD" "$G/Laptop-Manager/"
cp "$APP/laptop/samsung-n150/LAPMGR.EXE" "$DRV/laptop/samsung-n150/W98KEYS.VXD" "$G/Laptop-Manager/Samsung-N150/"
cp "$APP/laptop/FNKEYS.EXE" "$APP/laptop/FNHOOK.DLL" "$DRV/laptop/W98KEYS.VXD" "$G/FnKeys/"
cp "$s/SYSNUL98.INF" "$s/VAIOLCD.INF" "$R/System-Devices/"
cp "$DRV/cards/sd/RICOHSD.MPD" "$DRV/cards/sd/RICOHSD.INF" "$R/Ricoh-SD/"
cp "$DRV/cards/memstick/RICOHMS.MPD" "$DRV/cards/memstick/RICOHMS.INF" "$R/Memory-Stick/"
cp "$DRV/camera/W98CAM.SYS" "$DRV/camera/W98CAM.INF" "$DRV/camera/README.TXT" "$R/Webcam/"
# the two network drivers, each with its viewer: a program that shows how the
# driver's start went (Setup does not install the viewers)
cp "$DRV/network/ethernet/W98ALC.SYS" "$DRV/network/ethernet/W98ALC.INF" "$DRV/network/ethernet/ALCLOOK.EXE" "$R/Ethernet/"
# WDMHDA by Andrew Hoffman (MIT), unchanged: see machines/<model>/audio-hda/README.md
hda=$D/audio-hda/vendor/WDMHDA-0.26
cp "$hda/HDA.sys" "$R/Audio-HDA/HDA.SYS"
cp "$hda/HDA.inf" "$R/Audio-HDA/HDA.INF"
crlf "$hda/LICENSE" "$R/Audio-HDA/LICENSE.TXT"
# Velocity9x by Michael Dale (GPL 3), the release's files unchanged: see
# machines/<model>/display-velocity9x/README.md
v9x=$D/display-velocity9x
cp "$v9x"/vendor/velocity9x-1.2.0-intel-gma/* "$R/Display-Velocity9x/"
mv "$R/Display-Velocity9x/LICENSE" "$R/Display-Velocity9x/LICENSE.TXT"
crlf "$v9x/SOURCE.TXT" "$R/Display-Velocity9x/SOURCE.TXT"
cp "$DRV/network/wifi/W98ATH.SYS" "$DRV/network/wifi/W98ATH.INF" "$DRV/network/wifi/ATHLOOK.EXE" "$R/Wi-Fi-Atheros-AR9285/"
cp "$DRV/bluetooth/W98BT.SYS" "$DRV/bluetooth/W98BT.INF" "$R/Bluetooth/"
# the video decoder (GPL 2) with Broadcom's firmware for the chip, and a small
# player to try it (Setup does not install the player): see firmware/crystal-hd/README.md
chd=$R/Video-Crystal-HD
fw=$root/firmware/crystal-hd
cp "$DRV/video/W98CHD.AX" "$DRV/video/W98FILE.AX" "$DRV/video/W98CHD.VXD" "$DRV/video/CHDPLAY.EXE" "$chd/"
cp "$fw/bcm70015fw.bin" "$chd/BCM70015.FW"
crlf "$fw/LICENSE" "$chd/BCM70015.TXT"
crlf "$root/win98-drivers/video/LICENSE" "$chd/LICENSE.TXT"
crlf "$root/win98-drivers/video/splitter/ffmpeg/COPYING.LGPLv2.1" "$chd/LGPL.TXT"
sed "s/@COMMIT@/$(git -C "$root/win98-drivers" rev-parse HEAD)/" "$fw/SOURCE.TXT" > "$b/chd-source.txt"
crlf "$b/chd-source.txt" "$chd/SOURCE.TXT"
crlf "$root/setup/README.TXT" "$S/README.TXT"
crlf "$root/LICENSE" "$S/LICENSE.TXT"

echo "== Archive"
mkdir -p "$root/release"
zipf=$root/release/win98pc-$version.zip
rm -f "$zipf"
# The same commit gives the same archives, byte for byte: every file gets the
# commit's time (SOURCE_DATE_EPOCH overrides it) and goes in in sorted order.
stamp=${SOURCE_DATE_EPOCH:-$(git -C "$root" log -1 --format=%ct 2>/dev/null || echo 946684800)}
find "$dist" -name .DS_Store -delete
python3 -c 'import os, sys
t = int(sys.argv[2])
for d, dirs, files in os.walk(sys.argv[1]):
    for n in dirs + files:
        os.utime(os.path.join(d, n), (t, t))' "$dist" "$stamp"
pack() { (cd "$dist" && find "$2" | LC_ALL=C sort | TZ=UTC zip -q -X "$1" -@); }
pack "$zipf" WIN98PC
echo "done: $dist"
(cd "$dist" && find . -type f | sort | xargs ls -l)
ls -l "$zipf"
