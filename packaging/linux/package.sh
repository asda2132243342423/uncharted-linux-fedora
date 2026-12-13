#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd "$(dirname "$0")/../.."
name=Uncharted-Linux-v1.0.0-beta-x86_64
mkdir -p dist out
stage=$(mktemp -d "$PWD/out/package.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
app=$stage/uncharted-linux
mkdir -p "$app/licenses"
cp --parents LICENSE LINUX.md LINUX-TESTS.md Play-Linux.sh Uncharted.sh run.py \
    packaging/linux/Containerfile out/bb-probe out/bb-gpu-capabilities out/gpu/libbbgpu.so "$app/"
git ls-files -z -- 'launcher/*.py' launcher/uncharted.ico 'launcher/covers/*.jpg' \
    'launcher/fonts/*.ttf' launcher/fonts/OFL.txt 'scripts/*.py' | xargs -0 cp --parents -t "$app/"
cp --parents gpu/shadps4/LICENSE gpu/third_party/{fonts/LICENSE-DejaVu.txt,half/LICENSE.txt,httplib/LICENSE,sirit/LICENSE.txt,sirit/externals/SPIRV-Headers/LICENSE} \
    gpu/third_party/{fsr-vulkan/LICENSE.txt,fsr-vulkan/upstream/ffx-1.1.4/sdk/LICENSE.txt,imgui/LICENSE.txt,magic_enum/LICENSE,miniz/LICENSE,xbyak/COPYRIGHT} \
    third_party/LibAtrac9/LICENSE third_party/Vulkan-Headers/{LICENSE.md,LICENSES/*} \
    packaging/windows/licenses/{kenney-input-prompts,nlohmann-json}-LICENSE.txt packaging/linux/licenses/AppImage-runtime.txt "$app/licenses/"
tar --owner=0 --group=0 --numeric-owner -C "$stage" -czf "dist/$name.tar.gz" uncharted-linux
assets=("$name.tar.gz")
if [[ ${1:-} == --appimage ]]; then
    cp packaging/linux/{AppRun,uncharted.desktop,uncharted.svg} "$app/"
    ln -s uncharted.svg "$app/.DirIcon"
    tools=$PWD/out/release-tools
    (cd "$tools" && sha256sum -c ../../packaging/linux/tools.sha256)
    ARCH=x86_64 "$tools/appimagetool-x86_64.AppImage" --appimage-extract-and-run -n \
        --runtime-file "$tools/runtime-x86_64" "$app" "$PWD/dist/$name.AppImage"
    assets+=("$name.AppImage")
fi
(cd dist && sha256sum "${assets[@]}" > SHA256SUMS)
