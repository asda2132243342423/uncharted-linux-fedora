# SPDX-License-Identifier: GPL-2.0-or-later
# Source this file in the android directory. Only the read-only, Zstd backend is built.
set -euo pipefail
deps=${READER_DEPS:-$PWD/../out/android-libs}
mkdir -p "$deps"
(
    cd "$deps"
    [[ -f sq.tar.gz ]] || curl -fsSL https://codeload.github.com/vasi/squashfuse/tar.gz/refs/tags/0.6.5 -o sq.tar.gz
    [[ -f zstd.tar.gz ]] || curl -fsSL https://codeload.github.com/facebook/zstd/tar.gz/refs/tags/v1.6.0 -o zstd.tar.gz
    sha256sum -c <<'HASHES'
d7c324bd320c4e36de72b2b9db1d5c04c7c04ec57b03c29c7a4870e1ec58a018  sq.tar.gz
289bb207935e5b4f241239f9832e665fa6b9636c3f87f479e125371e13842b8e  zstd.tar.gz
HASHES
    tar xf sq.tar.gz
    tar xf zstd.tar.gz
    cd squashfuse-0.6.5
    sh gen_swap.sh squashfs_fs.h
    printf '%s\n' '#define HAVE_ZSTD_H 1' '#define HAVE_LINUX_TYPES_LE16 1' >config.h
)
sq=$deps/squashfuse-0.6.5
z=$deps/zstd-1.6.0/lib
reader=(-I"$sq" -I"$z" -D_GNU_SOURCE -D_FILE_OFFSET_BITS=64 -DZSTD_DISABLE_ASM
    -DZSTD_LEGACY_SUPPORT=0 -ffunction-sections -fdata-sections -Wl,--gc-sections
    "$sq"/{swap,cache,table,dir,file,fs,decompress,xattr,hash,nonstd-pread,nonstd-stat}.c
    "$z"/common/{debug,entropy_common,error_private,fse_decompress,xxhash,zstd_common}.c
    "$z"/decompress/*.c)
