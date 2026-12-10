#!/bin/bash
# 0=pass, 1=explicit failure or wrong mode, 2=not finished yet.
set -euo pipefail
log=$1
mode=$2
case "$mode" in bios|uefi) ;; *) exit 1 ;; esac
[[ -f "$log" ]] || exit 2
normalized=$(tr -d '\r' < "$log")
if grep -qx JADE_SMOKE_FAIL <<< "$normalized"; then exit 1; fi
if ! grep -qx JADE_SMOKE_PASS <<< "$normalized"; then exit 2; fi
grep -qx JADE_SMOKE_START <<< "$normalized" || exit 1
grep -qx "BOOT_MODE=$mode" <<< "$normalized" || exit 1
other=bios
[[ "$mode" == bios ]] && other=uefi
if grep -qx "BOOT_MODE=$other" <<< "$normalized"; then exit 1; fi
exit 0
