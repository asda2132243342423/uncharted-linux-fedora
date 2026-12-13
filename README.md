# Uncharted for Linux · Fedora edition

This unofficial fork is based on [SuperMedo’s Uncharted PC port](https://github.com/Supermedo/uncharted_pc/tree/8b6877be074c27a594eaa5172e98d4992d516759) by Mohammed Albarghouthi. It reuses the upstream launcher, original launcher artwork, Vulkan renderer and existing Linux code.

## [Download the latest Linux release](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/latest)

[AppImage for x86-64](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/download/v1.1.0/Uncharted-Linux-v1.1.0-x86_64.AppImage) · [Podman archive](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/download/v1.1.0/Uncharted-Linux-v1.1.0-x86_64.tar.gz) · [Checksums](https://github.com/asda2132243342423/uncharted-linux-fedora/releases/download/v1.1.0/SHA256SUMS)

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

### In-game graphics menu

![Display, Quality and Effects in the new overlay](docs/linux/overlay.png)

The three views above were rendered separately at 720p in a layout test. Only the selected tab appears during play. The controls scroll independently of the bottom buttons.

| Play | Display |
| --- | --- |
| ![Game selection](docs/linux/play.png) | ![Graphics settings](docs/linux/display.png) |

### Build from source on Fedora 45

```bash
git clone --recurse-submodules https://github.com/asda2132243342423/uncharted-linux-fedora.git
cd uncharted-linux-fedora
sudo dnf install $(cat fedora-packages.txt)
BB_JOBS=6 BB_LTO=OFF bash build.sh
./Uncharted.sh
```

Choose the collection folder on **Game**, then select a cover on **Play**. Press **Insert** for graphics settings. The **Display** page offers 720p and 900p alongside the original resolutions. Start at 1080p and compare on your hardware.

### Changes made on 13 December 2026

- Fedora build fixes and Linux process management for Play, Stop and restart.
- Updated graphics overlay, desktop shortcuts and a cache for cover images.
- Faster preparation of cached trophy and content data.
- Optional Podman launcher tested on Fedora. Arch Linux and Ubuntu hosts remain unverified.

See the [Linux setup guide](LINUX.md) and [Fedora test results](LINUX-TESTS.md). Game files and updates are not included. This project is independent of Sony and Naughty Dog.

The port follows [GPL v2 or later](LICENSE). Third-party components retain their own licenses. The original README and credits follow. The download link in that section is for Windows.

---

# Uncharted: The Nathan Drake Collection for Windows

**Uncharted 1, 2 and 3 from the PS4 collection running natively on Windows 10 and 11, by [SuperMedo](https://github.com/Supermedo).** Mohammed Albarghouthi

Same idea as my [Bloodborne port](https://github.com/Supermedo/bloodborne_pc): the original PS4 game
code runs directly on your PC and the graphics are translated to Vulkan. Unpack the zip, start
`Uncharted.exe`, pick your game folder, choose a game and press **PLAY**.

**[Download the latest version](https://github.com/Supermedo/uncharted_pc/releases/latest)** · **[Join the Discord](https://discord.gg/s3RgH6cRfJ)**

> **No game files are included.** You need your own decrypted dump of the collection
> (CUSA02343, CUSA02320, ...: the folder with eboot.bin, big2-ps4_Shipping.elf,
> big3-ps4_Shipping.elf, sce_sys, u1data, u2data and u3data).
> This project is not affiliated with Sony Interactive Entertainment or Naughty Dog.

## Features

- All three games from one launcher: Drake's Fortune, Among Thieves and Drake's Deception.
- 60 FPS like on PS4, or 120 FPS (higher rates are experimental).
- Render resolution above 1080p (up to 3200x1800) and ultrawide aspect ratios: the games draw a real larger or wider picture, set in the launcher.
- Anti-aliasing with TAA, AMD FSR 3.1, AMD FSR 4 or NVIDIA DLSS (DLAA).
- Frame generation: AMD FSR 3 (any GPU) or NVIDIA DLSS (RTX 40 2x, RTX 50 up to 4x).
- Keyboard, mouse and controller together, all remappable. Mouse look in U3.
- Stereo, 5.1 or 7.1 sound: the games are told the real speaker layout (it follows the Windows setting, or pick it in the launcher).
- Trophies: the games' own trophy lists in the launcher, and a notice in the game when you earn one.
- Button prompts for keyboard and mouse, Xbox or PlayStation controllers; controller vibration settings.
- Cheats page (infinite health and ammo per game), launcher languages, your own covers and Steam art.
- A Fixes page for fixes that cost speed: Automatic turns each one on only where it helps.
- Add to Steam and desktop shortcuts from the launcher, automatic updates.

## Requirements

- Windows 10 (1903 or later) or Windows 11, 64-bit.
- An Intel Core 3rd generation (Ivy Bridge) or newer, an AMD Ryzen, or an AMD FX. Older Intel CPUs
  with AVX (Core 2nd and 3rd generation, Xeon E3 v1/v2): experimental, see Known problems.
- A graphics card with Vulkan 1.3 and a current driver, with **6 GB of video memory or more**.
  4 GB cards (GTX 1650, RX 570) run out of video memory and crash after a while; on those, keep
  Anti-aliasing and Frame generation off.
- About 8 GB of free memory (RAM + page file).

## Known problems

- **Uncharted 3, Cartagena square (chapter 2):** at high frame rates (240 Hz setting, ~80 FPS)
  the game could freeze and close with "GPU crash: the graphics device was lost". It came from
  the speed fix for that area and is fixed in 0.3. If it still happens to you, set Frame rate to
  60 on the Display page and open an issue with your `user\last_run.log`.
- **Uncharted 3:** green or black shapes flashing on Sully's shirt in Cartagena: the cloth
  solvers raced on NVIDIA's 32-lane groups. Fixed in 0.3.9 with BilalReloaded's fix.
- **Crash with "ASSERTION: GetRenderFrameParams(frameToFreeInstancesFor)->m_gfxEopTick"**
  (mostly U1 after the first cutscene): the game expected the GPU side to be done with a frame it
  wanted to reuse, and stopped when it wasn't yet (shaders building on a first run). Fixed in
  0.3.2 (0.3.4 for the 1.02 versions): the game now waits for it. If you still see it, open an
  issue with your log.
- **Intel HD / UHD graphics:** a black screen on the HD 630 is fixed in 0.3.3. Older Intel chips
  (HD 520) can still crash inside Intel's own driver.
- **Uncharted 3 London bar crash** (fault at `0xd9c59b`, or device lost in the bar fight): fixed in
  0.3.4.
- **Uncharted 2 loading crashes** (`ReadSync file (req/read: ...)`, white textures then
  `iSubMesh < m_numSubMeshInstances`): file reads could come back cut short. Fixed in 0.3.5.
- **Older CPUs:** the games use instructions of the PS4's processor (AVX, BMI1, MOVBE, LZCNT).
  Since 0.3.7 they are rewritten on CPUs that lack them, so Intel Core 3rd generation (Ivy Bridge)
  runs, as does AMD FX. Sandy Bridge (2nd generation) also lacks F16C and is not supported.
- **Random crashes with "execute access to 0" or a fault at `0x63f5d0` (U1):** Windows wrote its
  exception data over values the game keeps just below the stack pointer. Fixed in 0.3.7.
- **Uncharted 2, train wreck:** `IsFinite(deltaTransform)` in character-leg-ik.cpp, fixed in 0.3.6
  for the EU 1.00 version.
- Frame rates above 120 are experimental.

## Building

MSYS2 CLANG64 on Windows: `bash build.sh` builds `out\bb-probe.exe`, and
`bash packaging/windows/package.sh` makes `dist\uncharted-windows` and the zip.

## Credits

Built on [bbport](https://github.com/deadinside28/bloodborne_pc), the native Linux port of
Bloodborne by deadinside28, and on the [shadPS4](https://github.com/shadps4-emu/shadPS4)
renderer. Video decoding (Videodec2) and the DLSS bridge come from
[IFreemz/shadPS4-Bloodborne-DLSS-FSR](https://github.com/IFreemz/shadPS4-Bloodborne-DLSS-FSR).
Thanks to Mindro for the shadPS4 Uncharted build that showed which problems to look for.
Several fixes come from BilalReloaded's
[Uncharted port](https://github.com/bc160201983/Uncharted-The-Nathan-Drake-Collection-PC-port)
(GPL v2): the Uncharted 3 cloth solver barriers (Sully's shirt), guest memory committed as the
game allocates it (error 1450), the Uncharted 3 look-at reset and the garbage descriptor fixes.
Many of the 0.3.10 fixes were found and made by drakolordx7 in the
[community build](https://github.com/drakolordx7/uncharted_pc), and the FSR 3 frame generation
memory leak fix is from Mevlock, the NVIDIA crash fix above 55 FPS (large compute
workgroups) from Umar-Qayyum-dev.
Most 0.3.11 fixes come from Mevlock's [dev builds](https://github.com/Mevlock/uncharted_pc-dev).
The 0.3.12 fixes are pull requests by Jhojan Jiménez, FerManjarres, dbcalo and mato215, and picks
from drakolordx7's community build (Mevlock, Alex, iannitram).
0.3.13: the Uncharted 3 sinking characters fix is drakolordx7's, the Quit game button dbcalo's.
0.3.14: crash, freeze and speed fixes from Mevlock's dev builds, drakolordx7's community build and
Lalit Shankar Chowdhury; the job guard for 1.02 games follows BilalReloaded's port.
0.3.15: speed-ups from mato215 (#803, #804) and DarkBl4zer (#827), fixes from Mevlock's dev builds.
0.3.16: shader, barrier and CPU fixes from Umar-Qayyum-dev (#697 and his fork); from
BilalReloaded's port the 2 MB memory views, video memory give-back, readback guard, red zone and
linked-file fixes; DarkBl4zer's #824, #841, #844 and #859.

Also used: [FSR-Vulkan](https://github.com/FireBurn/FSR-Vulkan) and the AMD FidelityFX SDK (FSR),
FSR 4 assets from [FireBurn/Q2RTX](https://github.com/FireBurn/Q2RTX), the
[NVIDIA DLSS SDK](https://github.com/NVIDIA/DLSS) (`nvngx_dlss.dll` under NVIDIA's license),
[Intel XeSS SDK](https://github.com/intel/xess) (`libxess.dll` under Intel's license),
[LibAtrac9](https://github.com/Thealexbarney/LibAtrac9), [SDL3](https://github.com/libsdl-org/SDL),
[FFmpeg](https://ffmpeg.org), [Dear ImGui](https://github.com/ocornut/imgui),
[sirit](https://github.com/shadps4-emu/sirit), [magic_enum](https://github.com/Neargye/magic_enum),
[xbyak](https://github.com/herumi/xbyak),
[Vulkan Memory Allocator](https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator),
[MSYS2](https://www.msys2.org) / [LLVM](https://llvm.org), [PyInstaller](https://pyinstaller.org),
[Pillow](https://python-pillow.org) and the Cinzel font (SIL Open Font License).

NVIDIA, GeForce RTX and DLSS are trademarks of NVIDIA Corporation. The launcher's pictures (the
game scenes, the map banner, the compass emblem and the icon) are original artwork drawn by
code (packaging/windows/make_uncharted_art.py); no official art or game images are included.

## License

GNU GPL v2 or later ([LICENSE](LICENSE)). Third-party components keep their own licenses
(see `licenses\` in the download).
