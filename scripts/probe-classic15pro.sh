#!/usr/bin/env bash
# Read-only hardware and software probe for a Dragon Touch Classic 15 Pro over ADB.
# Usage: ./probe-classic15pro.sh [ADB_SERIAL_OR_IP:5555]
set -euo pipefail

ADB_ARGS=()
if [ $# -ge 1 ]; then
  ADB_ARGS=(-s "$1")
fi

echo "=== Identity & Root ==="
adb "${ADB_ARGS[@]}" shell 'id; ls -la /system/xbin/su /system/bin/su 2>/dev/null || true'

echo "=== Build & Hardware ==="
adb "${ADB_ARGS[@]}" shell '
for p in ro.product.model ro.product.name ro.board.platform ro.hardware ro.build.display.id ro.build.version.release ro.build.version.sdk ro.product.cpu.abi ro.debuggable ro.secure; do
  echo "$p=$(getprop $p)"
done
cat /proc/version
wm size
wm density
'

echo "=== Storage & Memory ==="
adb "${ADB_ARGS[@]}" shell 'grep -E "MemTotal|MemFree" /proc/meminfo; df -h /data /sdcard /system 2>/dev/null || df /data /sdcard /system'

echo "=== Wi-Fi & Kernel Modules ==="
adb "${ADB_ARGS[@]}" shell 'ip addr show wlan0 2>/dev/null || true; lsmod 2>/dev/null || true'

echo "=== Bloat / Preinstalled Check ==="
adb "${ADB_ARGS[@]}" shell 'ls -la /system/app/FotaUpdate* /system/app/Update* /system/priv-app/CloudPhotoFrame* /system/priv-app/test* 2>/dev/null || echo "No stock bloat APKs found in /system"'
adb "${ADB_ARGS[@]}" shell 'pm list packages -3'
