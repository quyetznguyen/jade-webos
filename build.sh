#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
ROOT=$PWD
test "$(id -u)" = 0
. /etc/os-release
test "$VERSION_CODENAME" = trixie
mkdir -p output
# Refuse stale build work rather than reuse an old ISO.
bash packaging/build-deb.sh "$ROOT/output"
mkdir build-work
cd build-work
lb config --mode debian --distribution trixie --architectures amd64 --binary-images iso-hybrid --bootloaders 'syslinux grub-efi' --archive-areas 'main contrib non-free-firmware' --apt-recommends false --debian-installer live --security true --updates true --bootappend-live 'boot=live components username=jade hostname=jade-webos timezone=Asia/Vientiane' --iso-volume JADE_WEBOS_03
cp -a "$ROOT/overlay/config/." config/
mkdir -p config/packages.chroot
cp "$ROOT/output/jade-webos-maintenance_0.3_all.deb" config/packages.chroot/
chmod +x config/hooks/live/*.hook.chroot
lb build 2>&1 | tee "$ROOT/output/build.log"
cp live-image-amd64.hybrid.iso "$ROOT/output/Jade-WebOS-v0.3-alpha-amd64.iso"
cd "$ROOT/output"
sha256sum Jade-WebOS-v0.3-alpha-amd64.iso jade-webos-maintenance_0.3_all.deb > SHA256SUMS.txt
