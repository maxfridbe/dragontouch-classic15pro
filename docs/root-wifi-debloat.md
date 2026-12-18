# Root Access, Wi-Fi Setup & Debloating

Unlike locked-down RK3326 Frameo units, the stock **Dragon Touch Classic 15 Pro** (`Classic15-Pro_A33.080124_V02`) ships with:
- `ro.debuggable=1`
- `ro.secure=0`
- `/system/xbin/su` (`-rwsr-sr-x`)
- USB ADB enabled by default (`1f3a:1007`) directly as `uid=0(root)`

No bootloader unlock or FEL exploit is required to gain root shell access.

## 1. Connect Over USB ADB & Back Up First

1. Plug in the **DC barrel power adapter**.
2. Connect the frame's USB data port to your computer.
3. Verify root ADB access:

```bash
adb devices -l
./scripts/probe-classic15pro.sh
```

Before deleting anything from `/system`, back up `boot` and `bootloader` (and optionally `system`) while connected over USB:

```bash
mkdir -p backups
adb shell dd if=/dev/block/by-name/boot of=/sdcard/boot_stock.img
adb shell dd if=/dev/block/by-name/bootloader of=/sdcard/bootloader_stock.img
adb pull /sdcard/boot_stock.img backups/
adb pull /sdcard/bootloader_stock.img backups/
adb shell rm -f /sdcard/boot_stock.img /sdcard/bootloader_stock.img
```

## 2. Configure Wi-Fi Over ADB (Optional)

You can connect the frame to Wi-Fi either via Android Settings or directly over USB ADB without touching the screen:

```bash
./scripts/setup-wifi.sh <DEVICE_SERIAL> "<YOUR_WIFI_SSID>" "<YOUR_WIFI_PASSWORD>"
```

On Android 4.4.2, `wpa_cli` without an explicit socket path returns `UNKNOWN COMMAND`, so `setup-wifi.sh` writes `/data/misc/wifi/wpa_supplicant.conf` cleanly (`chown wifi:wifi`, `chmod 660`) and bounces `svc wifi disable` / `svc wifi enable`.

## 3. Debloat & Enable Persistent Wi-Fi ADB

Run the included script:

```bash
./scripts/debloat-classic15pro.sh <DEVICE_SERIAL>
```

What it removes:
- `/system/app/FotaUpdate.apk` — **Adups FOTA** (well-known preinstalled adware/spyware OTA agent)
- `/system/app/Update.apk` — vendor OTA updater
- `/system/priv-app/CloudPhotoFrame.apk` (`com.waophoto.smartframe`) — stock cloud-tethered WaoPhoto/Dragon Touch app
- `/system/priv-app/test.apk` — factory QA test app
- `com.softwinner.dragonphone`, `com.softwinner.dragonfire`, `com.softwinner.videotest` — Allwinner factory burn-in / hardware test apps

What it configures:
- Appends `service.adb.tcp.port=5555` to `/system/build.prop` so ADB over Wi-Fi persists across reboots (`adb connect <FRAME_IP>:5555`)
- Sets `screen_off_timeout` to `2147483647` (stay awake)
- Enables `accelerometer_rotation=1` (auto-rotate via `mir3da`)

Reboot after debloating so Android's `PackageManager` clears the removed `/system` APKs:

```bash
adb reboot
```

After reboot, verify wireless ADB:

```bash
adb connect <FRAME_IP>:5555
```
