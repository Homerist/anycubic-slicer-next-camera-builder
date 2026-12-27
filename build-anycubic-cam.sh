#!/usr/bin/env bash
set -euo pipefail

# Konfigurierbares Arbeitsverzeichnis (Standard: ~/anycubic-build)
# Kann über ANYCUBIC_BUILD_DIR überschrieben werden, z. B.:
# ANYCUBIC_BUILD_DIR=/daten/anycubic-build ./build-anycubic-cam.sh
BASE_DIR="${ANYCUBIC_BUILD_DIR:-$HOME/anycubic-build}"
REPO_DIR="$BASE_DIR/repo"
EXTRACT_DIR="$BASE_DIR/AppImages/anycubic-extracted"
SQUASHFS_DIR="$EXTRACT_DIR/squashfs-root"
CAM_REPO="$BASE_DIR/camera"
APPIMAGETOOL="$BASE_DIR/appimagetool"
OUT_APPIMAGE="$REPO_DIR/AnycubicSlicerNext-Camera.AppImage"

# Externe Repositories
SLICER_REPO_URL="https://github.com/thecalamityjoe87/anycubic-slicer-next-packages.git"
CAM_REPO_URL="${ANYCUBIC_CAM_REPO_URL:-https://github.com/stighelge/anycubic-linux-camera.git}"
APPIMAGETOOL_URL="https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"

echo "=== Anycubic Slicer Next (Kamera) AppImage Builder ==="
echo "Arbeitsverzeichnis: $BASE_DIR"
mkdir -p "$BASE_DIR"

# 1. Reguläres Build-Repo klonen oder aktualisieren & bauen
if [ ! -d "$REPO_DIR/.git" ]; then
  echo "📦 Klone Build-Repository nach $REPO_DIR ..."
  git clone --recurse-submodules "$SLICER_REPO_URL" "$REPO_DIR"
else
  echo "🔄 Aktualisiere Build-Repository ..."
  (cd "$REPO_DIR" && git pull --recurse-submodules)
fi

echo "🛠️ Baue reguläres Anycubic Slicer Next AppImage ..."
(cd "$REPO_DIR" && ./build-appimage.sh --download)

# 2. Neuestes reguläres AppImage finden (Kamera-AppImage selbst ignorieren)
NEWEST_APPIMAGE="$(find "$REPO_DIR" -maxdepth 2 -type f -iname "*.AppImage" \
  ! -name "AnycubicSlicerNext-Camera.AppImage" \
  -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -n 1 | cut -d' ' -f2-)"

if [ -z "$NEWEST_APPIMAGE" ]; then
  echo "❌ Kein frisch gebautes AppImage in $REPO_DIR gefunden!"
  exit 1
fi
echo "✅ Gefundenes Basis-AppImage: $NEWEST_APPIMAGE"

# 3. Kamera-Repo klonen oder aktualisieren
if [ ! -d "$CAM_REPO" ]; then
  echo "📦 Klone Kamera-Repository nach $CAM_REPO ..."
  git clone "$CAM_REPO_URL" "$CAM_REPO"
  (cd "$CAM_REPO" && make)
elif [ -d "$CAM_REPO/.git" ]; then
  echo "🔄 Prüfe Kamera-Repository auf Updates ..."
  (cd "$CAM_REPO" && git pull && make) || echo "⚠️ Hinweis: Kamera-Repo-Update übersprungen."
fi

# 4. Basis-AppImage frisch entpacken
echo "📂 Entpacke $NEWEST_APPIMAGE nach$EXTRACT_DIR ..."
mkdir -p "$EXTRACT_DIR"
rm -rf "$SQUASHFS_DIR"
chmod +x "$NEWEST_APPIMAGE"
(cd "$EXTRACT_DIR" && "$NEWEST_APPIMAGE" --appimage-extract >/dev/null)

# 5. Kamera-Helper integrieren
echo "📦 Integriere Kamera-Komponenten ..."
mkdir -p "$SQUASHFS_DIR/camera-helper"
cp -r "$CAM_REPO/camera.so" "$CAM_REPO/agora.js" "$CAM_REPO/camera" "$SQUASHFS_DIR/camera-helper/"

# 6. AppRun mit bridge.py & LD_PRELOAD neu schreiben
cat << 'APPRUN' > "$SQUASHFS_DIR/AppRun"
#!/bin/bash
set -eu
APPDIR="$(dirname "$(readlink -f "$0")")"
here="$APPDIR/camera-helper"

cache="${XDG_CACHE_HOME:-$HOME/.cache}/acnext-camera"
install -d -m 700 "$cache"

export PATH="$PATH:/usr/bin:/usr/local/bin"

exec 3< <(exec python3 -I "$here/camera/bridge.py" $$ "$here/agora.js" 2>"$cache/events.log")
if read -r -t 5 -u 3 AC2_ENDPOINT; then
  export AC2_ENDPOINT
  export AC2_SCRIPT="$here/camera/camera.js"
  export LD_PRELOAD="$here/camera.so"
fi
exec 3<&-

if [ -x "$APPDIR/bin/AnycubicSlicerNext" ]; then
  export LD_LIBRARY_PATH="$APPDIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  exec "$APPDIR/bin/AnycubicSlicerNext" "$@"
else
  export LD_LIBRARY_PATH="$APPDIR/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  exec "$APPDIR/usr/bin/AnycubicSlicerNext" "$@"
fi
APPRUN
chmod +x "$SQUASHFS_DIR/AppRun"

# 7. Interne .desktop-Datei umbenennen (damit Gear Lever das Original nicht überschreibt)
OLD_DESKTOP="$(find "$SQUASHFS_DIR" -maxdepth 1 -name "*.desktop" | head -n 1)"
if [ -n "$OLD_DESKTOP" ]; then
  mv "$OLD_DESKTOP" "$SQUASHFS_DIR/AnycubicSlicerCamera.desktop"
  sed -i 's|^Name=.*|Name=Anycubic Slicer Next (Kamera)|' "$SQUASHFS_DIR/AnycubicSlicerCamera.desktop"
  sed -i 's|^Comment=.*|Comment=Anycubic Slicer Next mit Agora Cloud-Kamera|' "$SQUASHFS_DIR/AnycubicSlicerCamera.desktop"
fi

# 8. appimagetool herunterladen, falls nicht vorhanden
if [ ! -x "$APPIMAGETOOL" ]; then
  echo "⬇️ Lade appimagetool herunter ..."
  wget -q "$APPIMAGETOOL_URL" -O "$APPIMAGETOOL"
  chmod +x "$APPIMAGETOOL"
fi

# 9. Eigenständiges AppImage packen
echo "🛠️ Packe $OUT_APPIMAGE ..."
ARCH=x86_64 "$APPIMAGETOOL" "$SQUASHFS_DIR" "$OUT_APPIMAGE"

echo "✅ Fertig! Dein eigenständiges Kamera-AppImage liegt bereit unter:"
echo "   $OUT_APPIMAGE"
