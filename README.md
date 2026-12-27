# Anycubic Slicer Next (Camera) – AppImage Builder

🇬🇧 **English** | 🇩🇪 [Deutsch](README.de.md)

A lightweight Bash script for Linux (tested on Fedora) that automatically builds a standalone **Anycubic Slicer Next AppImage with integrated live camera support**.

By renaming the internal `.desktop` file, **Gear Lever** recognizes the camera-enabled build as a separate application and does not overwrite the regular original AppImage.

## Credits & Upstream Projects

This script simply connects existing open-source projects into an automated workflow. Huge thanks to the respective developers:

- **Anycubic Slicer Next Packages** – [thecalamityjoe87/anycubic-slicer-next-packages](https://github.com/thecalamityjoe87/anycubic-slicer-next-packages)  
  Provides the automated build script for the standard Anycubic Slicer Next AppImage on Linux.
- **Anycubic Linux Camera** – [stighelge/anycubic-linux-camera](https://github.com/stighelge/anycubic-linux-camera)  
  Supplies the camera add-on driver and bridge (`camera.so`, `agora.js`, `camera/bridge.py`) for live camera integration.
- **appimagetool** – [AppImage/appimagetool](https://github.com/AppImage/appimagetool)  
  Used to repack the modified `squashfs-root` directory into a standalone AppImage.
- **Gear Lever** – [mijorus/gearlever](https://github.com/mijorus/gearlever)  
  Recommended AppImage manager for cleanly integrating both versions side by side.

## What the Script Does

1. Clones or updates the community build repository (`thecalamityjoe87/anycubic-slicer-next-packages`) and builds the standard AppImage.
2. Clones or checks the camera add-on (`stighelge/anycubic-linux-camera`) for updates and recompiles it (`git pull && make`).
3. Extracts the freshly built base AppImage.
4. Integrates the camera helper files into `squashfs-root/camera-helper/`.
5. Patches `AppRun` so `bridge.py` and `LD_PRELOAD` are automatically loaded at startup.
6. Renames the internal `.desktop` file to `AnycubicSlicerCamera.desktop` (`Name=Anycubic Slicer Next (Camera)`).
7. Repacks everything with `appimagetool` into `AnycubicSlicerNext-Camera.AppImage`.

## Prerequisites

- Linux (x86_64)
- `git`, `wget`, `python3`, `make`
- Google Chrome / Chromium (used by `bridge.py` at runtime)

## Usage

1. Make the script executable:
   ```bash
   chmod +x build-anycubic-cam.sh
2. Run the script (default working directory: ~/anycubic-build):
   ./build-anycubic-cam.sh

3. Optionally specify a custom working directory:
   ANYCUBIC_BUILD_DIR=/path/to/your/build-dir ./build-anycubic-cam.sh

The finished AppImage will be located at `<BASE_DIR>/repo/AnycubicSlicerNext-Camera.AppImage` and can be directly integrated and managed via **Gear Lever**.

## Notes & Licenses

- This repository contains **no binaries** and **no third-party source code**.
- All referenced components remain under the respective licenses of their authors and are fetched from their own repositories at runtime.
