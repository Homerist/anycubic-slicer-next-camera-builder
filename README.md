# Anycubic Slicer Next (Kamera) – AppImage Builder

Ein schlankes Bash-Skript für Linux (getestet unter Fedora), das automatisch ein eigenständiges **Anycubic Slicer Next AppImage mit integrierter Live-Kamera-Unterstützung** baut.

Durch das Umbenennen der internen `.desktop`-Datei wird das Kamera-AppImage von **Gear Lever** als eigenständige Anwendung erkannt und überschreibt das reguläre Original-AppImage nicht.

## Danksagung & verwendete Projekte

- **Anycubic Slicer Next Packages** – [thecalamityjoe87/anycubic-slicer-next-packages](https://github.com/thecalamityjoe87/anycubic-slicer-next-packages)
- **Anycubic Linux Camera** – [stighelge/anycubic-linux-camera](https://github.com/stighelge/anycubic-linux-camera)
- **appimagetool** – [AppImage/appimagetool](https://github.com/AppImage/appimagetool)
- **Gear Lever** – [mijorus/gearlever](https://github.com/mijorus/gearlever)

## Was das Skript macht

1. Klont bzw. aktualisiert das Community-Build-Repository und baut das reguläre AppImage.
2. Klont bzw. prüft das Kamera-Addon auf Updates und kompiliert es neu (`git pull && make`).
3. Entpackt das frisch gebaute Basis-AppImage.
4. Integriert die Kamera-Dateien in `squashfs-root/camera-helper/`.
5. Patched `AppRun`, sodass `bridge.py` und `LD_PRELOAD` beim Start automatisch geladen werden.
6. Benennt die interne `.desktop`-Datei in `AnycubicSlicerCamera.desktop` um (`Name=Anycubic Slicer Next (Kamera)`).
7. Packt alles mit `appimagetool` zu `AnycubicSlicerNext-Camera.AppImage`.

## Voraussetzungen

- Linux (x86_64)
- `git`, `wget`, `python3`, `make`
- Google Chrome / Chromium (wird von `bridge.py` zur Laufzeit genutzt)

## Nutzung

1. Skript ausführbar machen: `chmod +x build-anycubic-cam.sh`
2. Skript ausführen (Standard: `~/anycubic-build`): `./build-anycubic-cam.sh`
3. Mit eigenem Arbeitsverzeichnis starten: `ANYCUBIC_BUILD_DIR=/daten/anycubic-build ./build-anycubic-cam.sh`

Das fertige AppImage liegt anschließend unter `<BASE_DIR>/repo/AnycubicSlicerNext-Camera.AppImage` und kann direkt über **Gear Lever** eingebunden werden.

## Hinweise & Lizenzen

- Dieses Repository enthält **keine Binärdateien** und **keinen fremden Quellcode**.
- Alle genannten Komponenten verbleiben unter den jeweiligen Lizenzen ihrer Autoren.
