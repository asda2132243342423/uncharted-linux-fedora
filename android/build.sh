#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd "$(dirname "$0")"
sdk=${ANDROID_HOME:?Set ANDROID_HOME}
tools=$sdk/build-tools/37.0.0
jar=$sdk/platforms/android-37.0/android.jar
bin=${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/linux-x86_64/bin
dir=$(mktemp -d)
trap 'rm -rf -- "$dir"' EXIT
mkdir -p "$dir"/{classes,lib/arm64-v8a,lib/x86_64} ../dist
source reader.sh
mkdir -p "$dir/assets"
cp "$sq/LICENSE" "$dir/assets/squashfuse-LICENSE.txt"
cp "$z/../LICENSE" "$dir/assets/zstd-LICENSE.txt"
cp ../LICENSE "$dir/assets/port-LICENSE.txt"
for abi in arm64-v8a x86_64; do
    arch=$abi
    if [[ $abi == arm64-v8a ]]; then arch=aarch64; fi
    "$bin/${arch}-linux-android26-clang" -shared -fPIC -Oz -Wl,--strip-all -Wall -Werror -Wl,-z,max-page-size=16384 \
        check.c image.c "${reader[@]}" -Wl,--exclude-libs,ALL -fvisibility=hidden -lvulkan -o "$dir/lib/$abi/libcheck.so"
done
javac --release 8 -encoding UTF-8 -cp "$jar" -d "$dir/classes" Probe.java CollectionInfo.java
"$tools/d8" --min-api 26 --lib "$jar" --output "$dir" "$dir"/classes/org/unchartedlinux/probe/*.class
"$tools/aapt2" link -I "$jar" --manifest AndroidManifest.xml -o "$dir/base.apk"
(cd "$dir" && zip -9q base.apk classes.dex lib/*/*.so assets/*)
"$tools/zipalign" -f -P 16 4 "$dir/base.apk" "$dir/aligned.apk"
keytool -genkeypair -alias androiddebugkey -keystore "$dir/debug.jks" -storepass android \
    -keypass android -keyalg RSA -keysize 2048 -validity 3650 -dname "CN=Android Debug"
apk=../dist/Uncharted-Android-0.3-preview.apk
"$tools/apksigner" sign --ks "$dir/debug.jks" --ks-pass pass:android --out "$apk" "$dir/aligned.apk"
"$tools/apksigner" verify --verbose "$apk"
"$tools/aapt2" dump badging "$apk" | grep -E 'package:|native-code:|launchable-activity:'
