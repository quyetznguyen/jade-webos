#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
check() {
    local expect=$1 mode=$2 raw=$3 rc=0
    printf '%b' "$raw" > "$d/log"
    bash "$here/check-smoke-log.sh" "$d/log" "$mode" || rc=$?
    [[ "$rc" == "$expect" ]] || { echo "Parser returned $rc; expected $expect"; exit 1; }
}
check 0 bios 'JADE_SMOKE_START\r\nBOOT_MODE=bios\r\nJADE_SMOKE_PASS\r\n'
check 0 uefi 'firmware noise\nJADE_SMOKE_START\nBOOT_MODE=uefi\nJADE_SMOKE_PASS\n'
check 1 uefi 'JADE_SMOKE_START\r\nBOOT_MODE=bios\r\nJADE_SMOKE_PASS\r\n'
check 1 bios 'JADE_SMOKE_START\nBOOT_MODE=bios\nJADE_SMOKE_FAIL\nJADE_SMOKE_PASS\n'
check 1 bios 'BOOT_MODE=bios\nJADE_SMOKE_PASS\n'
check 2 bios 'JADE_SMOKE_START\nBOOT_MODE=bios\nNOT_JADE_SMOKE_PASS\n'
check 1 bios 'JADE_SMOKE_START\nBOOT_MODE=bios\nBOOT_MODE=uefi\nJADE_SMOKE_PASS\n'
echo 'PASS: seven serial log parser regression fixtures'
