#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
iso=$(realpath "$1")
mode=$2
mkdir -p test-logs
log="$PWD/test-logs/$mode.serial.log"
monitor="$PWD/test-logs/$mode.monitor"
rm -f "$log" "$monitor"
args=()
if [[ $mode == uefi ]]; then
    cp /usr/share/OVMF/OVMF_VARS_4M.fd test-logs/vars.fd
    args+=(-drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive if=pflash,format=raw,file=test-logs/vars.fd)
elif [[ $mode != bios ]]; then
    exit 2
fi
accel=tcg
[[ ! -r /dev/kvm || ! -w /dev/kvm ]] || accel=kvm
qemu-system-x86_64 -accel "$accel" -m 4096 -smp 2 -display none -vga std -boot d -cdrom "$iso" -nic none -audiodev driver=none,id=audio0 -device intel-hda -device hda-duplex,audiodev=audio0 -smbios type=1,serial=jade-ci-smoke -serial "file:$log" -monitor "unix:$monitor,server=on,wait=off" "${args[@]}" >"test-logs/$mode.qemu.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
# Select the first (Live) boot menu entry without attaching any writable disk.
sleep 12
for i in 1 2 3; do
  printf 'sendkey ret\n' | socat - "UNIX-CONNECT:$monitor" >/dev/null || true
  sleep 4
done
for i in $(seq 1 180); do
  rc=0
  bash "$here/check-smoke-log.sh" "$log" "$mode" || rc=$?
  case "$rc" in
    0) cat "$log"; echo "Verified $mode smoke test"; exit 0 ;;
    2) ;; # Guest has not completed the test yet.
    *) cat "$log"; echo "Smoke log validation failed ($mode, status=$rc)"; exit 1 ;;
  esac
  if ! kill -0 "$pid" 2>/dev/null; then cat "$log" "test-logs/$mode.qemu.log"; exit 1; fi
  sleep 3
done
cat "$log" "test-logs/$mode.qemu.log"
exit 1
