## Schnellstart für Fedora 45

1. [AppImage herunterladen](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/latest/download/Uncharted-Linux-v1.0.1-x86_64.AppImage) und in **Downloads** speichern. Die Quellcode-Archive brauchst du zum Spielen nicht.
2. Öffne ein Terminal und führe diese Befehle aus.

```bash
cd "$HOME/Downloads"
sudo dnf install podman crun zenity
chmod +x Uncharted-Linux-v1.0.1-x86_64.AppImage
./Uncharted-Linux-v1.0.1-x86_64.AppImage --appimage-extract-and-run
```

3. Beim ersten Start kann Podman einige Minuten lang Fedora-Pakete herunterladen. Wähle im Ordnerdialog oder unter **Game** deinen eigenen entpackten Spielordner mit `eboot.bin`. Eine einzelne PKG-Datei lässt sich hier nicht auswählen.
4. Unter **Play** das Cover auswählen und **Play** drücken. **Einfügen** öffnet im Spiel das Grafikmenü.

**Ab dem zweiten Start** kannst du das ausführbare AppImage per Doppelklick öffnen, sofern dein Dateimanager und FUSE das unterstützen. Der Launcher merkt sich deinen Ordner. Wenn du ihn verschiebst, fragt Podman erneut. Mit `--choose-game` kannst du die Auswahl ändern. Der Build ist für Linux-PCs mit x86-64, Vulkan 1.3 und X11 oder XWayland. Er enthält keine Spieldaten.

Unofficial Linux x86-64 build based on [SuperMedo’s Uncharted PC port](https://github.com/Supermedo/uncharted_pc/tree/8b6877be074c27a594eaa5172e98d4992d516759) by Mohammed Albarghouthi. Bring your own extracted collection. No game, update or saves are included.

### Launch on Fedora 45

Download **Uncharted-Linux-v1.0.1-x86_64.AppImage** below. Use an X11 or XWayland session with Vulkan 1.3. For automatic dependency setup install Podman, crun and a folder picker first.

```bash
sudo dnf install podman crun zenity
chmod +x Uncharted-Linux-v1.0.1-x86_64.AppImage
./Uncharted-Linux-v1.0.1-x86_64.AppImage
```

The AppImage tries installed libraries first. Otherwise Podman downloads Fedora packages on first use. Select your folder containing `eboot.bin` when prompted or on **Game**, then choose a cover on **Play**. Press **Insert** for graphics settings.

If FUSE is unavailable, add `--appimage-extract-and-run` or extract the **x86_64.tar.gz** and run `./Play-Linux.sh` inside `uncharted-linux` with Podman. The Podman picker remembers your selection across launches and updates. Use `--choose-game` to change it or `BB_GAME_DIR` for a one-time override. Native mode saves your selection on the **Game** page.

Tested on Fedora 45 with Intel graphics. Arch, Ubuntu, proprietary NVIDIA drivers and controller passthrough remain unverified. Some cutscenes may need additional codecs. Startup checks do not cover full playthroughs.

Use **SHA256SUMS** to check downloads with `sha256sum --ignore-missing -c SHA256SUMS`. For a source build use **Uncharted-Linux-v1.0.1-source.tar.gz** with the submodules included. See [Linux notes](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.0.1/LINUX.md) and [test results](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.0.1/LINUX-TESTS.md).
