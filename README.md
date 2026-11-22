# RenPy-7-AppImage

Unofficial portable **AnyLinux AppImage** of the **Ren'Py 7 (Python 2.7)** SDK, built with [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages) and inspired by [pkgforge-dev/RenPy-AppImage](https://github.com/pkgforge-dev/RenPy-AppImage).

Designed for running, developing, and packaging legacy Ren'Py 7 projects on modern (or old / musl-based) Linux distributions without installing Python 2.7 or FUSE.

## What's Included

- Official Ren'Py 7 SDK (automatically resolves the latest `7.x` release from `renpy.org`, currently `7.8.7`) with SHA256 verification.
- Bundled Python 2.7 runtime (`librenpython.so`), SDL2, Mesa/OpenGL, X11/Wayland, PulseAudio/ALSA, and glibc via `quick-sharun` + `uruntime` (no FUSE required).
- Full SDK payload (launcher, offline docs, and cross-platform distribution templates so **Build Distributions** works out of the box).
- `x86_64` and `aarch64` AppImages with `.zsync` delta update metadata and built-in `self-updater.hook`.

## Usage

```sh
chmod +x RenPy7-*-anylinux-*.AppImage

# Open the Ren'Py 7 Launcher GUI
./RenPy7-*-anylinux-*.AppImage

# Launch a legacy Ren'Py 7 project directly
./RenPy7-*-anylinux-*.AppImage /path/to/your-renpy7-project

# Run Ren'Py CLI commands (lint, compile, distribute, etc.)
./RenPy7-*-anylinux-*.AppImage /path/to/your-renpy7-project lint
```

## Automatic GitHub Releases

Push this repository to GitHub (`main` branch) and GitHub Actions handles everything automatically:

1. **First push to `main`** triggers `.github/workflows/appimage.yml`, builds `x86_64` and `aarch64` AppImages, publishes a GitHub Release with `.AppImage` + `.AppImage.zsync` assets, and updates `LATEST_VERSION` (`[skip ci]`).
2. **Scheduled rebuilds** run every 21 days (`0 7 1/21 * *`) to pick up any new Ren'Py 7.x release and keep bundled Mesa/glibc/runtime libraries up to date.
3. **Manual builds** (`Actions` -> `Anylinux-AppImage` -> `Run workflow`) optionally accept a `renpy_version` input (e.g. `7.4.11`) if you ever need an older Ren'Py 7 release.
