## Schnellstart für Fedora 45

1. [AppImage herunterladen](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/latest/download/Uncharted-Linux-v1.0.0-beta-x86_64.AppImage) und in **Downloads** speichern. Die Quellcode-Archive brauchst du zum Spielen nicht.
2. Öffne ein Terminal und führe diese Befehle aus.

```bash
cd "$HOME/Downloads"
sudo dnf install podman crun zenity
chmod +x Uncharted-Linux-v1.0.0-beta-x86_64.AppImage
./Uncharted-Linux-v1.0.0-beta-x86_64.AppImage --appimage-extract-and-run
```

3. Beim ersten Start kann Podman einige Minuten lang Fedora-Pakete herunterladen. Wähle im Ordnerdialog oder unter **Game** deinen eigenen entpackten Spielordner mit `eboot.bin`. Eine einzelne PKG-Datei lässt sich hier nicht auswählen.
4. Unter **Play** das Cover auswählen und **Play** drücken. **Einfügen** öffnet im Spiel das Grafikmenü.

Für spätere Starts reichen der erste und der letzte Befehl. Der Build ist für Linux-PCs mit x86-64, Vulkan 1.3 und X11 oder XWayland. Er enthält keine Spieldaten. Der Dateiname behält die ursprüngliche Beta-Kennung.

Unofficial Linux x86-64 beta based on [SuperMedo’s Uncharted PC port](https://github.com/Supermedo/uncharted_pc/tree/8b6877be074c27a594eaa5172e98d4992d516759) by Mohammed Albarghouthi. Bring your own extracted collection. No game, update or saves are included.

### Launch on Fedora 45

Download **Uncharted-Linux-v1.0.0-beta-x86_64.AppImage** below. Use an X11 or XWayland session with Vulkan 1.3. For automatic dependency setup install Podman, crun and a folder picker first.

```bash
sudo dnf install podman crun zenity
chmod +x Uncharted-Linux-v1.0.0-beta-x86_64.AppImage
./Uncharted-Linux-v1.0.0-beta-x86_64.AppImage
```

The AppImage tries installed libraries first. Otherwise Podman downloads Fedora packages on first use. Select your folder containing `eboot.bin` when prompted or on **Game**, then choose a cover on **Play**. Press **Insert** for graphics settings.

If FUSE is unavailable, add `--appimage-extract-and-run` or extract the **x86_64.tar.gz** and run `./Play-Linux.sh` inside `uncharted-linux` with Podman. Set `BB_GAME_DIR` to the collection folder to skip the Podman picker.

Tested on Fedora 45 with Intel graphics. Arch, Ubuntu, proprietary NVIDIA drivers and controller passthrough remain unverified. Some cutscenes may need additional codecs. Startup checks do not cover full playthroughs.

Use **SHA256SUMS** to check downloads with `sha256sum --ignore-missing -c SHA256SUMS`. For a source build use **Uncharted-Linux-v1.0.0-beta-source.tar.gz** with the submodules included. See [Linux notes](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.0.0-beta/LINUX.md) and [test results](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.0.0-beta/LINUX-TESTS.md).
