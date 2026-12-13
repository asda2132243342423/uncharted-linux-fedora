## Fedora 45 · Einmal installieren

**[Uncharted-Linux-v1.1.0-x86_64.AppImage herunterladen](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/download/v1.1.0/Uncharted-Linux-v1.1.0-x86_64.AppImage)** und in **Downloads** speichern. Das ist die einzige Datei aus dem Release, die du zum Starten brauchst. Du benötigst außerdem deine eigene entpackte Spielesammlung, einen x86-64-PC mit Vulkan 1.3 und X11 oder XWayland.

Öffne das Terminal und führe diese Befehle einmal aus.

```bash
cd "$HOME/Downloads"
sudo dnf install podman crun zenity
chmod +x Uncharted-Linux-v1.1.0-x86_64.AppImage
./Uncharted-Linux-v1.1.0-x86_64.AppImage --appimage-extract-and-run --install
```

**Ab jetzt starten** · Drücke die Super-Taste, suche **Uncharted for Linux** und öffne die App. Du kannst sie an die Favoriten anheften und die heruntergeladene AppImage-Datei löschen.

- Beim ersten Start lädt Podman bei Bedarf Fedora-Pakete herunter. Das kann einige Minuten dauern.
- Wähle im Dialog oder unter **Game** den entpackten Ordner mit `eboot.bin`. Einzelne PKG-Dateien funktionieren hier nicht. Der Launcher merkt sich den Ordner.
- Unter **Play** wählst du ein Cover und drückst **Play**. Mit **Einfügen** oder **L3 + R3** öffnest du das Grafikmenü. **Display** enthält Auflösung und FPS, **Quality** die Bildqualität und **Effects** die Effekte.
- Zum Wechseln des Ordners wählst du per Rechtsklick auf das App-Symbol **Spielordner wechseln**. Updates installierst du mit dem neuen AppImage genauso wie oben. Spielstände bleiben erhalten.

### Launch on Fedora 45

Run the four commands above once after downloading the AppImage. Open **Uncharted for Linux** from the applications menu. Pick your own extracted collection containing `eboot.bin`, select a cover on **Play** and press **Play**. Press **Insert** for the three graphics tabs. The installer copies the AppImage to your user account and adds a menu shortcut. The original download can then be removed.

The AppImage tries installed libraries first. Otherwise Podman downloads Fedora packages on first use. To run without installing, omit `--install`. For the alternative Podman archive, extract it and run `./Play-Linux.sh`. Pass `--choose-game` to change folders. Set `BB_GAME_DIR` for a one-time Podman override.

Unofficial Linux build based on [SuperMedo’s Uncharted PC port](https://github.com/Supermedo/uncharted_pc/tree/8b6877be074c27a594eaa5172e98d4992d516759) by Mohammed Albarghouthi. No game files or updates are included.

Tested on Fedora 45 with Intel graphics. Arch, Ubuntu, proprietary NVIDIA drivers and controller passthrough remain unverified. Some cutscenes may need additional codecs. Startup checks do not cover full playthroughs.

Use **SHA256SUMS** to check downloads with `sha256sum --ignore-missing -c SHA256SUMS`. For a source build use **Uncharted-Linux-v1.1.0-source.tar.gz** with the submodules included. See [Linux notes](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.1.0/LINUX.md) and [test results](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.1.0/LINUX-TESTS.md).
