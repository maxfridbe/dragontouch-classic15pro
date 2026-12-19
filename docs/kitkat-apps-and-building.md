# Running Modern Apps on Android 4.4.2 KitKat (API 19)

Because the Classic 15 Pro runs **Android 4.4.2 KitKat (API 19)**, most modern Android APKs fail with `INSTALL_FAILED_OLDER_SDK` (requiring API 21–26+). However, its **Mali-400 MP** GPU has full **OpenGL ES 2.0** support, which is enough to run hardware-accelerated native apps once built properly for API 19.

## Key KitKat Native Linking Pitfalls (Solved)

If you compile Rust or C/C++ native libraries (`NativeActivity`) for Android 4.4.2 with modern toolchains, you will hit four specific roadblocks:

1. **NDK 26+ dropped API 19:**
   - Install **Android NDK r25c (`25.2.9519653`)** via `sdkmanager "ndk;25.2.9519653"` — it is the final NDK shipping `armv7a-linux-androideabi19-clang` and API-19 sysroot libraries.
2. **KitKat's dynamic linker rejects `GNU_HASH`-only `.so` files:**
   - Android's dynamic linker did not support `DT_GNU_HASH` until Android 6.0 (API 23). Modern `lld` defaults to `--hash-style=gnu`, causing `NativeActivity` to crash immediately with `IllegalArgumentException: Unable to load native library`.
   - **Fix:** Link with `-Wl,--hash-style=both` (e.g., `RUSTFLAGS="-C link-arg=-Wl,--hash-style=both"`).
3. **`NativeActivity` does not resolve sibling `DT_NEEDED` libraries (`libc++_shared.so`) on KitKat:**
   - On Android 4.4, `dlopen` on `/data/app-lib/<pkg>/libapp.so` does not search `/data/app-lib/<pkg>/` for `libc++_shared.so` (fixed in Android 5.0 Lollipop).
   - **Fix:** Avoid `libc++_shared.so` (link static C++ or disable optional C++ crates like `openh264`), and avoid hard-linking `libmediandk.so` (added in API 21).
4. **Missing Bionic API 21+ / 23+ symbols & Linux 3.4 quirks:**
   - Rust's `armv7-linux-androideabi` stdlib targets API 21+ and references 4 strong symbols absent from KitKat's `libc.so`:
     - `epoll_create1` → forward directly to Linux ARM syscall `357` (`SYS_epoll_create1`, supported by Linux 3.4.39)
     - `stderr` → initialize in `.init_array` to `&__sF[2]` (`sizeof(FILE) == 84`, offset `168` in KitKat Bionic)
     - `__register_atfork` → no-op stub returning `0`
     - `dl_iterate_phdr` → no-op stub returning `0` (safe with `panic = "abort"`)
   - **Quick Share / mDNS (`SO_REUSEPORT`):** Linux 3.4.39 predates `SO_REUSEPORT` (added in Linux 3.9), returning `ENOPROTOOPT` (92) and causing `mdns_sd` to skip interfaces. Intercepting `setsockopt(fd, SOL_SOCKET, SO_REUSEPORT, ...)` to return `0` (and forwarding all other options via `SYS_setsockopt = 294`) restores LAN Quick Share mDNS discovery.
   - **Audio (`libaaudio.so`):** AAudio was introduced in Android 8.0 (API 26). Falling back to `dlopen("libOpenSLES.so")` (`SLAndroidSimpleBufferQueueItf`) gives working Internet Radio and alarm audio on Android 4.4.
   - **Memory telemetry (`/proc/meminfo`):** `MemAvailable:` was added in Linux 3.14; fall back to `MemFree + Buffers + Cached` on Linux 3.4.

## Building `PictureFrame` for KitKat (API 19)

[PictureFrame](https://github.com/maxfridbe/PictureFrame) includes `src/kitkat_compat.rs` and an optional `kitkat` Cargo feature that handles all four items above automatically.

Use the included helper script:

```bash
./scripts/build-pictureframe-kitkat.sh /path/to/PictureFrame
```

Verified on Dragon Touch Classic 15 Pro (`1366 × 768`, Mali-400 MP GLES 2.0):
- Cold launch to first GLES2 frame: ~411 ms
- Working: Slideshow, Web Upload Portal (`:8080`), Quick Share LAN receiver (mDNS), Google Drive sync, SNTP clock, NWS weather, GOES East satellite, alarm/timer widgets, night mode.
- Disabled in `kitkat` feature: Motion Photo H.264/HEVC video playback (omits `libmediandk.so` and `openh264` / `libc++_shared.so`).

## Building / Installing `SSLauncher` (API 19+)

[SSLauncher](https://github.com/maxfridbe/SSLauncher) (`26.1218.01` and later) supports **`minSdk = 19`** out of the box (API-21 `letterSpacing` calls are guarded behind `Build.VERSION.SDK_INT >= 21`).

Download the latest `SSLauncher-*-armv7.apk` from GitHub Releases and install:

```bash
adb install -r SSLauncher-*-armv7.apk
```

## Verified KitKat-Compatible Companion APKs

| App | Verified Version | `minSdk` | Notes |
|---|---|---|---|
| **PictureFrame** | `--features kitkat` build | 19 | Native Rust + Mali-400 GLES 2.0 |
| **SSLauncher** | `26.1218.01+` | 19 | Full-screen home launcher & floating bar |
| **VLC for Android** | `3.7.2` (`armeabi-v7a`) | 17 | Works out of the box |
| **NewPipe Legacy** | `v0.20.8` (`TeamNewPipe/NewPipe-legacy`) | 19 | Last official KitKat build (`org.schabi.newpipelegacy`) |
| **Amaze File Manager** | `v3.8.4` (`TeamAmaze/AmazeFileManager`) | 14 | Last official KitKat build (`com.amaze.filemanager`) |

### Apps That Require Android 5.0+ (Not Compatible with KitKat)
- **Obtainium** (`minSdk 26`) — update apps via `adb install -r` over Wi-Fi instead.
- **Modern Firefox** (`minSdk 21`) — use built-in AOSP Browser, Via Browser, or Firefox 68 ESR (`minSdk 16`).
- **Material Files** (`minSdk 23`) — use Amaze File Manager `v3.8.4` instead.
