#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Include only runtime files. Saves, game data and user settings must stay local.
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p dist
tar -czf dist/uncharted-linux-x86_64.tar.gz --transform='s,^,uncharted-linux/,' \
    LICENSE LINUX.md Play-Linux.sh Uncharted.sh run.py packaging/linux/Containerfile \
    launcher/*.py launcher/uncharted.ico launcher/covers/*.jpg launcher/fonts/*.ttf launcher/fonts/OFL.txt \
    scripts/*.py out/bb-probe out/bb-gpu-capabilities out/gpu/libbbgpu.so
(
    cd dist
    sha256sum uncharted-linux-x86_64.tar.gz > uncharted-linux-x86_64.tar.gz.sha256
)
