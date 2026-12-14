# Linux test notes · 13 December 2026

All three games started and presented frames on Fedora 45 with Intel RPL-P integrated graphics and Mesa 26.2.8. The launcher detected CUSA02320 version 01.02. Play, Stop, all nine pages, repeat cover selection and the graphics panel were checked. The Podman package also started the first game on Fedora.

## Startup comparison

The comparison used Drake’s Fortune, a 1280 × 720 window, 1920 × 1080 rendering, Mailbox, a 60 Hz target and no upscaling or frame generation. Each build ran from its own Python runner with local game data mounted read-only, isolated saves, Wayland and dummy audio. The watchdog ended each run after 33 seconds. The table shows arithmetic means of five logged presentation-rate samples per run after discarding the initial loading interval.

| Build and setting | Run means in FPS | Mean FPS |
| --- | --- | ---: |
| Fedora fork before the GPU change | 35.46, 34.80, 31.68 | 33.98 |
| Fedora fork with accurate GPU results | 38.52, 37.64 | 38.08 |
| [spacepepperoni v0.3.11-linux.192](https://github.com/spacepepperoni/uncharted_Linux/releases/tag/v0.3.11-linux.192) | 49.24, 48.06 | 48.65 |

For the last two rows the run order was external, local, local, external. Both used `BB_GPU_MERGE=0` and the collection menu. The external package needed a link to its bundled `_internal/libXss.so.1` under `bin/lib`. The external build was faster here. These short startup sequences include videos and menu transitions. No synchronized chapter replay was performed. Cache state, driver behavior and differences in video playback can affect the measurements.

A final run with automatic settings averaged 39.34 FPS. The first game now uses accurate GPU memory on Linux by default, following a setting also used by the [spacepepperoni fork](https://github.com/spacepepperoni/uncharted_Linux). The Fixes page allows an explicit override. Uncharted 2 keeps its upstream default. A separate 28-second startup check at 720p and 1080p for each game showed no consistent advantage to reducing resolution. The default stays at 1080p.

## Launcher and tests

With cached trophy data, preparing the first game's profile and trophies took a median of 126.54 ms using subprocesses and 0.85 ms in the running Python interpreter across seven measurements per method. All 58 output files matched byte for byte. These times cover only the metadata step.

The five Linux tests passed. Python discovery in a clean source subset ran 165 tests with 34 skips, seven failures and five errors. The same failures and errors occur upstream in legacy shell restart tests, mod handling and translation coverage. A Windows path test that failed upstream passed here.

The logs contain file lookup misses and Vulkan warnings. Full chapters, sound output, physical controllers, save reloads, discrete GPUs, Arch Linux and Ubuntu hosts remain unverified.

## Graphics menu and installation · v1.1.0

A software-rendered ImGui test exercised Display, Quality and Effects with the restart button visible at 640 × 360, 800 × 600, 1280 × 720, 1600 × 900, 1920 × 1080, 2560 × 1440 and 3840 × 2160. All 21 views fit horizontally. The Effects panel scrolls vertically at 640 × 360. The [720p layout preview](https://github.com/asda2132243342423/uncharted-linux-fedora/blob/v1.1.0/docs/linux/overlay.png) shows all three tabs separately. These checks cover the sampled settings and English labels.

On Fedora 45 the packaged AppImage installed into a path containing a space. The desktop entry passed desktop-file-validate. The installed binary passed a Vulkan readback test and drew the graphics panel during startup of the first game at 1280 × 720. A 24-second watchdog deliberately ended the test. The tests used isolated saves and read-only game files. No full playthrough or physical gamepad test was performed.

## Desktop launcher layout · v1.1.1

All nine launcher pages opened in Xvfb at 1024 × 600, 1280 × 720 with 192 DPI, and 1920 × 1080. The test checked window bounds and verified that Play and Stop remained visible. The 1280 × 720 capture shows the library with the revised banner and card layout.

## Text sizing under GNOME and XWayland · v1.1.2

The installed AppImage previously drew overlapping banner titles and clipped the sidebar on a 3072 × 1920 GNOME desktop. On that display a requested 13-pixel font occupied 32 pixels of line height. The launcher now measures the font renderer's extra scaling and sizes the banner lines using their actual text bounds. Before and after window captures verified Play, Game, Display, Controls and Advanced on the same display. Xvfb verified all nine pages at 1024 × 600, 1280 × 720 and 1920 × 1080, including the banner line spacing and sidebar title width.
