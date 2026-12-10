#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
out=$(realpath -m "${1:-output}")
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -a packaging/root/. "$tmp/"
cp -a packaging/DEBIAN "$tmp/"
# Keep the update and ISO on the same session implementation.
install -D -m 0755 overlay/config/includes.chroot/usr/local/bin/jade-session-start "$tmp/usr/local/bin/jade-session-start"
dpkg-deb --root-owner-group --build "$tmp" "$out/jade-webos-maintenance_0.3_all.deb"
