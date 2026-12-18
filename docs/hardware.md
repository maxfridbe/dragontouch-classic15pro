# Dragon Touch Classic 15 Pro — Hardware & Partition Reference

All measurements below were captured directly from a stock **Dragon Touch Classic 15 Pro** (`Classic15-Pro_A33.080124_V02`).

## Core Hardware

| Component | Details |
|---|---|
| SoC | Allwinner A33 (`sun8i`, ARMv7-A `armeabi-v7a`, `polaris` platform) |
| GPU | ARM Mali-400 MP (`OpenGL ES 2.0`, `EGL 1.4 Linux-r4p0-00rel0`) |
| Kernel | Linux `3.4.39` SMP PREEMPT (`Linaro GCC 4.6.3`) |
| Android | Android `4.4.2` KitKat (API level `19`), `ro.product.name=astar_ococci` |
| RAM | 1 GB (`MemTotal: 1027120 kB`) |
| Display | `1366 × 768` physical pixels, `160 dpi` |
| Touch Controller | Silead `gslX680new` |
| Wi-Fi | Realtek **RTL8189FS** (`8189fs` kernel module, 2.4 GHz 802.11 b/g/n SDIO) |
| Bluetooth | **None** (`android.hardware.bluetooth` is not present) |
| USB Ethernet | Kernel ships with `cdc_ether`, `r8152`, `rtl8150`, `mcs7830`, `qf9700`, and `asix` modules loaded — USB Ethernet adapters work out of the box |

## Onboard Sensors

Reported by `dumpsys sensorservice`:
- **`mir3da`** (`Miramems Semiconductor Inc.`, 50 Hz) — 3-axis accelerometer (hardware screen auto-rotation works).
- **`pt3r850`** — ambient light sensor (on-demand).
- **`AW.`** — internal temperature sensor (on-demand).

## USB Modes & Power Caveat

| Mode | USB VID:PID | Behavior |
|---|---|---|
| Allwinner FEL (Boot ROM) | `1f3a:efe8` | Appears for ~3 seconds every ~14 seconds if powered **only** by USB without the DC barrel adapter (brownout/reset loop), or when entering FEL recovery. |
| Android USB ADB | `1f3a:1007` | Appears once DC barrel power is connected and Android boots. Enumerates directly with **root ADB** (`uid=0(root)`). |

> **Tip:** Always plug in the **DC barrel power supply** before connecting USB to your computer, otherwise the board browns out during boot and cycles `1f3a:efe8` endlessly.

## eMMC Partition Layout (`mmcblk0` — 32 GB)

| Device | By-Name Alias | Size (1 KiB blocks) | Approx Size | Role / Mount |
|---|---|---|---|---|
| `mmcblk0p1` | `UDISK` | `28,930,048` | ~27.6 GiB | `/data` (ext4) & `/sdcard` |
| `mmcblk0p2` | `bootloader` | `65,536` | 64 MiB | Allwinner VFAT bootloader assets |
| `mmcblk0p5` | `env` | `16,384` | 16 MiB | U-Boot environment |
| `mmcblk0p6` | `boot` | `16,384` | 16 MiB | Android `boot.img` (kernel + ramdisk) |
| `mmcblk0p7` | `system` | `786,432` | 768 MiB | `/system` (ext4, ~333 MiB free) |
| `mmcblk0p8` | `misc` | `16,384` | 16 MiB | BCB / recovery commands |
| `mmcblk0p9` | `recovery` | `32,768` | 32 MiB | Android recovery image |
| `mmcblk0p10` | `cache` | `524,288` | 512 MiB | `/cache` (ext4) |
| `mmcblk0p11` | `metadata` | `16,384` | 16 MiB | Encryption / system metadata |
| `mmcblk0p12` | `private` | `16,384` | 16 MiB | Factory calibration / MAC |
| `mmcblk0p13` | `klog` | `16,384` | 16 MiB | Kernel log buffer |
| `mmcblk0p14` | `alog` | `65,536` | 64 MiB | `/logger` (ext4) |

## Boot Logos & Animation Paths

- `/system/media/bootlogo.bmp` — static boot logo
- `/system/media/initlogo.bmp` — early init splash logo
- `/system/media/bootanimation.zip` — Android boot animation (must use `ZIP_STORED` / uncompressed entries)
