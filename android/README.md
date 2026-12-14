# Android 0.3 · ARM64 image loader

This preview maps the plaintext program segments for each title into non-executable memory, checks the entry point and releases the memory. It also runs a Vulkan readback test. It **cannot play the games**. The Linux runner still depends on x86-64 instructions, runtime imports, Linux signal contexts and a desktop renderer.

## Open your own collection

- For an extracted collection select **Choose folder** and choose the directory containing `eboot.bin`.
- For a local SquashFS 4 image with Zstandard compression, choose **Open compressed image**. The reader opens the image via a seekable Android file descriptor. It reads program segments directly and never extracts the whole archive. Use only a trusted image you made yourself.
- To save phone storage, run `bash android/pack-collection.sh /path/to/CUSA02320 /path/to/output` on Fedora with `squashfs-tools` installed. It creates one lossless image per title, with common metadata and shared files. The Android preview reads the selected image directly. Copy only the title you want to inspect.

The system picker must expose a local, seekable file. Some cloud providers only support streams. External storage must support files larger than 4 GiB. Permission is saved when the provider allows it. **Forget selection** releases access without deleting any files.

To create the image on Fedora install `squashfs-tools`. Run the following in the directory containing your own extracted collection. Use a new destination outside the source.

```bash
test ! -e collection.squashfs && mksquashfs CUSA02320 collection.squashfs -noappend -comp zstd -Xcompression-level 5 -processors 6 -b 1M -no-xattrs -all-root
```

The root of the image should contain the executable files and game directories directly. The image is a second, read-only copy. Keep the originals until you have verified the contents and have a backup.

## Build and verification

Build on Linux with JDK 17, Android SDK platform 37.0, build tools 37.0.0, an NDK with 16 KiB page support, curl, tar and zip. Set ANDROID_HOME and ANDROID_NDK_HOME, then run `bash android/build.sh`. The build verifies the pinned source archives of [Squashfuse 0.6.5](https://github.com/vasi/squashfuse/tree/0.6.5) and [Zstandard 1.6.0](https://github.com/facebook/zstd/tree/v1.6.0) before compiling their readers. Licenses are included under assets. Each build uses a temporary debug signing key. An older preview may need to be uninstalled. Minimum API 26, target API 37. Includes arm64-v8a and x86_64.

On Fedora with QEMU user-mode ARM64 emulation, the native loader mapped all three executables from an extracted CUSA02320 version 01.02 and directly from a compressed image. For each title the SHA-256 digest of the memory image matched the corresponding Linux preparation output before linking. This tests program loading, not execution or physical phone compatibility. No game files are included.

Based on the Vulkan smoke test and plaintext image handling in [SuperMedo's project](https://github.com/Supermedo/uncharted_pc). See the repository LICENSE.

## Gameplay investigation

In a local ARM64 Linux environment under QEMU user-mode, Box64 0.4.4 with three glibc wrapper additions ran the first x86-64 guest instructions of all three games. The CPU-only runs stopped on their first VideoOut or GNM function. The graphical experiment could not initialize the desktop Vulkan stack through Box64. The APK contains the independent file loader and Vulkan diagnostic. A graphical Android runtime and testing on physical ARM64 hardware are still needed.
