# Anycubic Slicer Next (Kamera) – AppImage Builder

🇬🇧 [English](README.md) | 🇩🇪 **Deutsch**

Ein schlankes Bash-Skript für Linux (getestet unter Fedora), das automatisch ein eigenständiges **Anycubic Slicer Next AppImage mit integrierter Live-Kamera-Unterstützung** baut.

Durch das Umbenennen der internen `.desktop`-Datei wird das Kamera-AppImage von **Gear Lever** als eigenständige Anwendung erkannt und überschreibt das reguläre Original-AppImage nicht.

## Danksagung & verwendete Projekte

Dieses Skript verknüpft lediglich bestehende Open-Source-Projekte zu einem automatisierten Workflow. Vielen Dank an die jeweiligen Entwickler:

- **Anycubic Slicer Next Packages** – [thecalamityjoe87/anycubic-slicer-next-packages](https://github.com/thecalamityjoe87/anycubic-slicer-next-packages)  
  Stellt das automatisierte Build-Skript für das reguläre Anycubic Slicer Next AppImage unter Linux bereit.
- **Anycubic Linux Camera** – [stighelge/anycubic-linux-camera](https://github.com/stighelge/anycubic-linux-camera)  
  Liefert den Kamera-Addon-Treiber und die Bridge (`camera.so`, `agora.js`, `camera/bridge.py`) für die Live-Kamera-Integration.
- **appimagetool** – [AppImage/appimagetool](https://github.com/AppImage/appimagetool)  
  Wird genutzt, um das angepasste `squashfs-root`-Verzeichnis wieder zu einem eigenständigen AppImage zu packen.
- **Gear Lever** – [mijorus/gearlever](https://github.com/mijorus/gearlever)  
  Empfohlener AppImage-Manager zur sauberen Desktop-Integration beider Versionen nebeneinander.

## Was das Skript macht

1. Klont bzw. aktualisiert das Community-Build-Repository (`thecalamityjoe87/anycubic-slicer-next-packages`) und baut das reguläre AppImage.
2. Klont bzw. prüft das Kamera-Addon (`stighelge/anycubic-linux-camera`) auf Updates und kompiliert es neu (`git pull && make`).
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

1. Skript ausführbar machen:
   ```bash
   chmod +x build-anycubic-cam.sh
2. Skript ausführen (Standard-Arbeitsverzeichnis: ~/anycubic-build):
   ./build-anycubic-cam.sh

3. Optional mit eigenem Arbeitsverzeichnis starten:
   ANYCUBIC_BUILD_DIR=/pfad/zum/wunschordner ./build-anycubic-cam.sh

Das fertige AppImage liegt anschließend unter `<BASE_DIR>/repo/AnycubicSlicerNext-Camera.AppImage` und kann direkt über **Gear Lever** eingebunden und verwaltet werden.

## Hinweise & Lizenzen

- Dieses Repository enthält **keine Binärdateien** und **keinen fremden Quellcode**.
- Alle genannten Komponenten verbleiben unter den jeweiligen Lizenzen ihrer Autoren und werden zur Laufzeit aus ihren eigenen Repositories bezogen.
