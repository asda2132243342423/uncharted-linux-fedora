## Install on Fedora 45

Download **Uncharted-Linux-v1.1.2-x86_64.AppImage** from the release assets and save it in **Downloads**. Use an x86-64 machine with Vulkan 1.3 and X11 or XWayland. Have your own extracted collection ready.

```bash
cd "$HOME/Downloads"
sudo dnf install podman crun zenity
chmod +x Uncharted-Linux-v1.1.2-x86_64.AppImage
./Uncharted-Linux-v1.1.2-x86_64.AppImage --appimage-extract-and-run --install
```

Open **Uncharted for Linux** from the applications menu. You can pin it to the dock and remove the downloaded installer. Run the same command with the new AppImage to update. Saves and settings are stored separately.

1. Choose the extracted folder containing `eboot.bin` when prompted or on the **Game** page. The launcher remembers the folder.
2. Select a cover under **Play** and press **Play**. Press **Insert** or **L3 + R3** to open the graphics overlay.
3. To change the folder in the installed app, right-click its icon and select **Choose game folder**.

Podman downloads Fedora packages on first launch if system libraries are unavailable. To run without installing, omit `--install`. For the alternative `tar.gz` download, extract it and run `./Play-Linux.sh` from the extracted directory.

## Launcher fixes

Text and widgets now use the same pixel scale on Linux, including under GNOME and XWayland. The banner stacks its title and subtitles using measured text heights. Settings headings wrap and the library keeps its Play and Stop controls visible.

Based on [SuperMedo’s Uncharted PC port](https://github.com/Supermedo/uncharted_pc) by Mohammed Albarghouthi. Game data is supplied separately.

Tested on Fedora 45 with Intel graphics. Arch, Ubuntu, proprietary NVIDIA drivers and controller passthrough remain unverified. Some cutscenes may need additional codecs. Startup checks do not cover full playthroughs.

Use **SHA256SUMS** to check downloads with `sha256sum --ignore-missing -c SHA256SUMS`. For a source build use **Uncharted-Linux-v1.1.2-source.tar.gz** with the submodules included. See [Linux notes](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.1.2/LINUX.md) and [test results](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.1.2/LINUX-TESTS.md).
