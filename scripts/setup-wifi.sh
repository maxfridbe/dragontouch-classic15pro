#!/usr/bin/env bash
# Configure WPA-PSK Wi-Fi on a Dragon Touch Classic 15 Pro (Android 4.4.2) over USB ADB.
# Usage: ./setup-wifi.sh <ADB_SERIAL> <SSID> <WPA_PASSWORD>
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "Usage: $0 <ADB_SERIAL> <SSID> <WPA_PASSWORD>" >&2
  exit 1
fi

SERIAL="$1"
SSID="$2"
PSK="$3"

TMP_CONF="$(mktemp)"
trap 'rm -f "$TMP_CONF"' EXIT

cat > "$TMP_CONF" <<EOF
update_config=1
ctrl_interface=wlan0
eapol_version=1
ap_scan=1
fast_reauth=1

network={
	ssid="${SSID}"
	psk="${PSK}"
	key_mgmt=WPA-PSK
	priority=1
}
EOF

adb -s "$SERIAL" shell 'svc wifi disable'
sleep 1
adb -s "$SERIAL" push "$TMP_CONF" /data/misc/wifi/wpa_supplicant.conf
adb -s "$SERIAL" shell 'chown wifi:wifi /data/misc/wifi/wpa_supplicant.conf && chmod 660 /data/misc/wifi/wpa_supplicant.conf && svc wifi enable'
sleep 6
adb -s "$SERIAL" shell 'ip addr show wlan0'
