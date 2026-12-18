#!/usr/bin/env bash
# Remove preinstalled Adups FOTA spyware, stock WaoPhoto frame app, and factory
# test packages from a Dragon Touch Classic 15 Pro, and enable persistent Wi-Fi ADB.
#
# Usage: ./debloat-classic15pro.sh [ADB_SERIAL_OR_IP:5555]
set -euo pipefail

ADB_ARGS=()
if [ $# -ge 1 ]; then
  ADB_ARGS=(-s "$1")
fi

echo "=== Verifying root ADB access ==="
adb "${ADB_ARGS[@]}" shell 'id' | grep -q 'uid=0(root)' || {
  echo "Error: ADB shell is not running as uid=0(root)." >&2
  exit 1
}

echo "=== Removing Adups FOTA spyware, stock CloudPhotoFrame, and factory test APKs ==="
adb "${ADB_ARGS[@]}" shell '
mount -o rw,remount /system
rm -f \
  /system/app/FotaUpdate.apk /system/app/FotaUpdate.odex \
  /system/app/Update.apk /system/app/Update.odex \
  /system/priv-app/CloudPhotoFrame.apk /system/priv-app/CloudPhotoFrame.odex \
  /system/priv-app/test.apk /system/priv-app/test.odex

for pkg in \
  com.softwinner.dragonphone \
  com.softwinner.dragonfire \
  com.softwinner.videotest \
  com.waophoto.smartframe \
  com.adups.fota; do
  pm uninstall "$pkg" 2>/dev/null || pm disable "$pkg" 2>/dev/null || true
done

echo "=== Enabling persistent TCP ADB on port 5555 ==="
grep -q "service.adb.tcp.port" /system/build.prop || echo "service.adb.tcp.port=5555" >> /system/build.prop

echo "=== Configuring stay-awake and hardware accelerometer auto-rotate ==="
settings put system screen_off_timeout 2147483647
settings put system accelerometer_rotation 1

sync
mount -o ro,remount /system 2>/dev/null || true
'

echo "Debloat complete! Reboot the frame (adb reboot) so PackageManager clears removed system APKs."
