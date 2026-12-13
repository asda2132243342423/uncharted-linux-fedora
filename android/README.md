# Android device probe

This experimental APK runs the Vulkan buffer test and reads the collection folder layout and SFO metadata locally. No network permission or game files are required for the GPU check. The app does not load or run games. The PC loader executes x86-64 instructions directly, including AVX, and uses Linux signal contexts. ARM64 phones need CPU translation and an Android graphics, audio and input backend before gameplay is possible.

Build on Linux with JDK 17, Android SDK platform 35, build tools 35.0.0 and an NDK with 16 KiB page support. Set ANDROID_HOME and ANDROID_NDK_HOME, then run `bash android/build.sh`. Each build generates a temporary debug signing key. Reinstall when switching builds. The APK supports Android 8 or later on arm64-v8a and x86_64.

Based on the Vulkan smoke test and collection metadata parser from [SuperMedo's project](https://github.com/Supermedo/uncharted_pc). See the repository LICENSE.
