#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd -- "$(dirname -- "$0")"
fail() {
    echo "$1" >&2
    if command -v zenity >/dev/null; then zenity --error --text="$1"
    elif command -v kdialog >/dev/null; then kdialog --error "$1"
    fi
    exit 1
}
command -v podman >/dev/null || fail "Install Podman and crun first."
image=localhost/uncharted-runtime:45
if ! podman image exists "$image"; then
    podman build -t "$image" -f packaging/linux/Containerfile packaging/linux
fi
state=${UC_STATE_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/uncharted-native}
mkdir -p "$state"
args=(--rm --network=none --userns=keep-id --group-add keep-groups --cap-drop=ALL
      --security-opt=no-new-privileges --security-opt=label=disable
      -v "$state:/state:rw" --env BB_GPU_USER_DIR=/state/user)
mkdir -p "$state/user"
for item in Uncharted.sh run.py scripts launcher out/bb-probe out/gpu/libbbgpu.so; do
    [[ -e $item ]] || { echo "Missing $item" >&2; exit 1; }
    args+=(-v "$PWD/$item:/app/$item:ro")
done
[[ ! -d /dev/dri ]] || args+=(--device /dev/dri)
if [[ ${1:-} != --vulkan-only && ${1:-} != --controller-info ]]; then
    game=${BB_GAME_DIR:-../games/CUSA02320}
    if [[ -z ${BB_GAME_DIR:-} && ! -f $game/eboot.bin ]]; then
        if command -v zenity >/dev/null; then
            game=$(zenity --file-selection --directory --title="Choose the collection folder containing eboot.bin") || exit 0
        elif command -v kdialog >/dev/null; then
            game=$(kdialog --getexistingdirectory "$HOME" --title "Choose the collection folder containing eboot.bin") || exit 0
        else
            fail "Set BB_GAME_DIR to the extracted collection folder or install zenity."
        fi
    fi
    [[ -f $game/eboot.bin ]] || fail "Select the folder containing eboot.bin."
    game=$(realpath -e -- "$game")
    args+=(-v "$game:/games/CUSA02320:ro")
    : "${DISPLAY:?X11 or XWayland is required for the launcher}"
    args+=(-e DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix:ro)
    auth=${XAUTHORITY:-$HOME/.Xauthority}
    if [[ -f $auth ]]; then
        args+=(-v "$auth:/tmp/Xauthority:ro" -e XAUTHORITY=/tmp/Xauthority --hostname "$(hostname)")
    fi
    if [[ -S ${XDG_RUNTIME_DIR:-/run/user/$UID}/pulse/native ]]; then
        args+=(-v "${XDG_RUNTIME_DIR:-/run/user/$UID}/pulse/native:/tmp/pulse:ro" -e PULSE_SERVER=unix:/tmp/pulse)
    fi
fi
exec podman run "${args[@]}" "$image" "$@"
