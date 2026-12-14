#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail

if [[ $# != 2 || ! -d $1 || ! -d $2 ]]; then
    echo 'Usage: pack-collection.sh EXTRACTED_COLLECTION EXISTING_OUTPUT_DIRECTORY' >&2
    exit 2
fi
source=$(realpath -- "$1")
output=$(realpath -- "$2")
if [[ $output == "$source" || $output == "$source/"* ]]; then
    echo 'Choose an output directory outside the extracted collection.' >&2
    exit 2
fi
tool=${MKSQUASHFS:-mksquashfs}
titles=(eboot.bin big2-ps4_Shipping.elf big3-ps4_Shipping.elf)
for index in 0 1 2; do
    title=$((index + 1))
    [[ -s "$source/${titles[index]}" && -d "$source/u${title}data" ]] || {
        echo "Missing executable or data for Uncharted $title." >&2
        exit 1
    }
    [[ ! -e "$output/Uncharted-$title.squashfs" ]] || {
        echo "Output already exists for Uncharted $title." >&2
        exit 1
    }
done

work=$(mktemp -d "$output/.pack.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
for index in 0 1 2; do
    title=$((index + 1))
    args=()
    for other in 0 1 2; do
        if [[ $other != "$index" ]]; then
            args+=("${titles[other]}" "u$((other + 1))data")
        fi
    done
    image="Uncharted-$title.squashfs"
    "$tool" "$source" "$work/$image" -noappend -comp zstd -Xcompression-level 5 \
        -processors "${UC_PACK_JOBS:-6}" -b 1M -no-xattrs -all-root -no-progress -e "${args[@]}"
    # A same-filesystem link publishes the finished image without replacing an existing file.
    ln -T -- "$work/$image" "$output/$image"
    printf '%s %s bytes\n' "$image" "$(stat -c %s -- "$output/$image")"
done
