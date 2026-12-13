#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
if [[ -d out/fedora && -z ${UC_CONTAINER:-} ]]; then
    export LD_LIBRARY_PATH="$PWD/out/fedora/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export PYTHONPATH="$PWD/out/fedora/python${PYTHONPATH:+:$PYTHONPATH}"
    export TK_LIBRARY="$PWD/out/fedora/tk"
    export TCL_LIBRARY="$PWD/out/fedora/tcl"
fi
case "${1:-}" in
    --vulkan-only|--controller-info)
        export BB_GPU_USER_DIR="${BB_GPU_USER_DIR:-$PWD/user}"
        mkdir -p -- "$BB_GPU_USER_DIR"
        exec ./out/bb-probe "$1" ;;
esac
exec python3 launcher/uncharted_launcher.py "$@"
