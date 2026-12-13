#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p out dist
tmpdir=$(mktemp -d "$PWD/out/source.XXXXXXXX")
trap 'rm -rf -- "$tmpdir"' EXIT
prefix=uncharted-linux-source
git archive --prefix="$prefix/" HEAD > "$tmpdir/source.tar"
while read -r mode type rev path; do
    [[ $mode == 160000 ]] || continue
    git -C "$path" archive --prefix="$prefix/$path/" "$rev" > "$tmpdir/module.tar"
    tar -Af "$tmpdir/source.tar" "$tmpdir/module.tar"
done < <(git ls-tree -r HEAD)
name=Uncharted-Linux-v1.0.0-beta-source.tar.gz
gzip -n -c "$tmpdir/source.tar" > "dist/$name"
(cd dist && sha256sum Uncharted-Linux-v1.0.0-beta-x86_64.{tar.gz,AppImage} "$name" > SHA256SUMS)
