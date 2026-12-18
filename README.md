# Dragon Touch Classic 15 Pro — Hardware Notes, Debloating & DIY Picture Frame Guide

Community documentation, debloating scripts, and Android 4.4.2 (KitKat / API 19) build notes for turning a **Dragon Touch Classic 15 Pro** (`astar_ococci` / Allwinner A33) digital photo frame into a private, local-first picture frame with zero cloud lock-in or preinstalled spyware.

> **Disclaimer:** Modifying system partitions carries risk of bricking your device. Always back up your partitions before modifying `/system` or `/dev/block/*`. No proprietary firmware images, vendor APKs, or personal data are distributed in this repository.

## Hardware at a Glance

| Spec | Observed Value |
|---|---|
| Model / Product | `Classic15 Pro` (`astar_ococci`, board `exdroid`, platform `polaris`) |
| Build ID | `Classic15-Pro_A33.080124_V02` |
| SoC | Allwinner A33 (`sun8i`, ARMv7 `armeabi-v7a`, Cortex-A7) |
| GPU | ARM Mali-400 MP (**OpenGL ES 2.0**, EGL 1.4) |
| OS / Kernel | **Android 4.4.2 KitKat (API 19)** / Linux `3.4.39` SMP PREEMPT |
| RAM | 1 GB (`1,027,120 kB`) |
| Storage | 32 GB eMMC (`mmcblk0`, ~27.2 GB usable `/data` & `/sdcard`) |
| Display | `1366 × 768` @ 160 dpi, Silead `gslX680new` touchscreen |
| Wi-Fi / Bluetooth | Realtek **RTL8189FS** (`8189fs`, 2.4 GHz Wi-Fi only) — **No Bluetooth** |
| Sensors | `mir3da` 3-axis accelerometer (50 Hz), `pt3r850` light sensor, `AW.` temperature sensor |
| USB ADB / Root | **Rooted out of the box!** USB ADB (`1f3a:1007`) drops directly into `uid=0(root)` (`ro.debuggable=1`, `ro.secure=0`, `/system/xbin/su` preinstalled) |
| USB Power Note | **Requires DC barrel power** while plugged into USB; USB power alone causes an Allwinner FEL (`1f3a:efe8`) reboot loop every ~14 s |

## Documentation

- [docs/hardware.md](docs/hardware.md) — Hardware teardown, kernel modules, sensors, partition table, and USB modes (`1f3a:efe8` vs `1f3a:1007`).
- [docs/root-wifi-debloat.md](docs/root-wifi-debloat.md) — Root ADB access, persistent Wi-Fi ADB (`:5555`), CLI Wi-Fi setup, removing Adups FOTA spyware & WaoPhoto stock app, and boot logo/animation paths.
- [docs/kitkat-apps-and-building.md](docs/kitkat-apps-and-building.md) — Overcoming Android 4.4.2 (API 19) compatibility limits (SysV `DT_HASH`, Bionic API-21 shims, NDK r25c) to run modern Rust/GLES2 `PictureFrame`, `SSLauncher`, and verified KitKat companion apps.

## Scripts

| Script | Purpose |
|---|---|
| [scripts/probe-classic15pro.sh](scripts/probe-classic15pro.sh) | Read-only check of model, Android API, root, Wi-Fi, partitions, and installed bloat. |
| [scripts/debloat-classic15pro.sh](scripts/debloat-classic15pro.sh) | Removes Adups FOTA (`FotaUpdate.apk`), stock WaoPhoto (`CloudPhotoFrame.apk`), and factory test apps; enables persistent TCP ADB (`5555`), stay-awake, and auto-rotate. |
| [scripts/setup-wifi.sh](scripts/setup-wifi.sh) | Configures WPA-PSK Wi-Fi over USB ADB via `/data/misc/wifi/wpa_supplicant.conf`. |
| [scripts/build-pictureframe-kitkat.sh](scripts/build-pictureframe-kitkat.sh) | Builds the standalone ARMv7 API-19 KitKat `PictureFrame` APK using Android NDK r25c. |

## Related Projects

- **[PictureFrame](https://github.com/maxfridbe/PictureFrame)** — Native Rust + OpenGL ES 2.0 slideshow viewer with Quick Share LAN receiver, built-in web upload portal (`:8080`), Google Drive sync, weather/clock/calendar/radio/alarm widgets, night mode, and optional `--features kitkat` support for Android 4.4.2.
- **[SSLauncher](https://github.com/maxfridbe/SSLauncher)** — Lightweight full-screen home launcher with floating taskbar (`minSdk = 19`, works natively on KitKat and Android 8.1+).
- **[frameo-159k](https://github.com/maxfridbe/frameo-159k)** — Companion guide for RK3326 Frameo 159K hardware variants.

## License

MIT — see [LICENSE](LICENSE).
