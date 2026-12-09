#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
ROOT=$PWD
test "$(id -u)" = 0
. /etc/os-release
test "$VERSION_CODENAME" = trixie
mkdir -p output build-work
cd build-work
lb config --mode debian --distribution trixie --architectures amd64 --binary-images iso-hybrid --bootloaders 'syslinux grub-efi' --archive-areas 'main contrib non-free-firmware' --apt-recommends false --debian-installer none --security true --updates true --bootappend-live 'boot=live components username=jade hostname=jade-webos' --iso-volume JADE_WEBOS_ALPHA
cp -a "$ROOT/overlay/config/." config/
chmod +x config/hooks/live/*.hook.chroot
lb build 2>&1 | tee "$ROOT/output/build.log"
cp live-image-amd64.hybrid.iso "$ROOT/output/Jade-WebOS-v0.1-alpha-amd64.iso"
cd "$ROOT/output"
sha256sum *.iso > SHA256SUMS
