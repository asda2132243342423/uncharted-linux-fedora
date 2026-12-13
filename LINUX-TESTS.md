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
