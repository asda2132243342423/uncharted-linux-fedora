# Native launcher for Linux

This fork is based on [Supermedo/uncharted_pc](https://github.com/Supermedo/uncharted_pc) at `8b6877b`. It uses the project's Python/Tk interface, SDL3 and Vulkan runtime on x86-64 Linux. The game data is separate.

## AppImage

Run `./Uncharted-Linux-v1.1.1-x86_64.AppImage --appimage-extract-and-run --install` once. Open **Uncharted for Linux** from the desktop applications menu. The installer copies the executable under `$XDG_DATA_HOME/uncharted-linux/`, installs `applications/uncharted-linux.desktop` and `icons/hicolor/256x256/apps/uncharted-linux.png` under the same data root (default `~/.local/share`). To uninstall, remove these installed files. Saves and settings are separate. Rerun the installer with a new release to update.

Make the download executable and run it from a terminal. See [the release](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/tag/v1.1.1) for commands. The AppImage uses system libraries when available. Set `UC_USE_PODMAN=1` to force the portable mode. Install zenity or kdialog for its folder picker, or set `BB_GAME_DIR`. Both AppImage modes default to `~/.local/share/uncharted-native` for saves. Native mode uses the host launcher settings. Podman keeps a separate configuration in the data directory. Desktop shortcut creation is available in the source installation.

## Start after building on Fedora 45

Run `./Uncharted.sh` from the directory containing this file. In **Game**, choose your own extracted collection folder with `eboot.bin`, `big2-ps4_Shipping.elf`, `big3-ps4_Shipping.elf`, `sce_sys` and the game data folders. Individual game folders can also be selected. Return to **Play**, choose a cover and press **Play**. Use **Desktop shortcut** to create a desktop entry. Some desktops require marking it trusted.

The launcher reads settings from `$XDG_CONFIG_HOME/uncharted-launcher/settings.json` (normally `~/.config/uncharted-launcher/settings.json`). Saves, shader caches and `last_run.log` default to `user/`. Keep the installation directory writable. With a saved game selection, `./Uncharted.sh --play` starts it directly. The older `run.sh` is separate from this launcher.

The Linux interface excludes the Windows updater, Steam integration, Windows priority setting and DLSS. Drag and drop needs the optional tkinterdnd2 package. Use the file picker without it. A working Vulkan 1.3 driver and an X11 or XWayland display are needed. Fedora's FFmpeg build may lack codecs for some cutscenes.

## Build from source on Fedora 45

Use a recursive checkout of this fork. The package list includes the virtual display used by the window test.

```bash
sudo dnf install $(cat fedora-packages.txt)
if [ -d .git ]; then git submodule update --init --recursive; fi
BB_JOBS=6 BB_LTO=OFF bash build.sh
./Uncharted.sh
```

The build produces `out/bb-probe`, `out/gpu/libbbgpu.so` and `out/bb-gpu-capabilities`. The source build uses system libraries. The optional local directory `out/fedora` is excluded from Git.

## Verify without game data

```bash
./Uncharted.sh --vulkan-only
./Uncharted.sh --controller-info
python3 -m unittest discover -s tests -p 'test_launcher*.py'
python3 -m unittest discover -s tests -p 'test_linux_launcher.py'
python3 tests/linux_window.py
```

The window test needs a display. The Linux switching test uses a stand-in executable. Neither check verifies gameplay. A Vulkan result naming llvmpipe or lavapipe indicates software rendering.

## Portable launch on Fedora, Arch Linux and Ubuntu

Build the archive locally with `bash packaging/linux/package.sh` after compiling on Fedora 45. The x86-64 archive uses a rootless Podman container for shared libraries. It runs the native executable with Mesa and requires a working Vulkan GPU, X11 or XWayland, Podman with crun and user namespaces. The Fedora host was tested. Arch and Ubuntu are targets for the same wrapper. Proprietary NVIDIA drivers and controller passthrough are untested. The image is built locally on the first run, which downloads Fedora packages. No game files are included in the archive or container.

Extract the archive into a writable directory and run these commands from inside `uncharted-linux` after installing Podman with the distribution's package manager.

```bash
./Play-Linux.sh --vulkan-only
BB_GAME_DIR="/path/to/the/extracted/collection" ./Play-Linux.sh
```

The Podman picker stores the absolute folder path in `$XDG_CONFIG_HOME/uncharted-launcher/podman-game-dir` (normally under `~/.config`). It checks for `eboot.bin` on each launch. A missing folder triggers a new prompt. Cancelling leaves the previous choice intact. Pass `--choose-game` to select another folder or set `BB_GAME_DIR` for one run only. The unpacked archive also checks `../games/CUSA02320` on first use. Native mode stores the selection in its existing settings and `--choose-game` opens the Game page. The wrapper mounts that directory read-only and stores portable settings and saves in `~/.local/share/uncharted-native` by default. Set `UC_STATE_DIR` to an absolute path for separate test saves. The container has no network access at run time. It shares the X display and the audio socket. Only use trusted game files. Use the normal Fedora launcher for desktop shortcuts and access to host folders.

Use **Display → Open graphics panel at launch** or press **Insert** during play. The gamepad shortcut is L3 + R3. The displayed FPS setting is the target rate. Actual rates are available in the in-game counter.

Run `bash packaging/linux/package.sh` after a Fedora 45 source build to recreate the portable archive and checksum in `dist/`.

For AppImage packaging, place the executable [appimagetool-x86_64.AppImage](https://github.com/AppImage/appimagetool/releases/tag/continuous) and [runtime-x86_64](https://github.com/AppImage/type2-runtime/releases/tag/continuous) in `out/release-tools/`. The script checks the pinned hashes in `packaging/linux/tools.sha256`. From a recursive Git checkout run `bash packaging/linux/package.sh --appimage` then `bash packaging/linux/source.sh` to include source and refresh checksums.
