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
    # Keep host paths outside /state, which is writable by the runtime.
    config=${XDG_CONFIG_HOME:-$HOME/.config}/uncharted-launcher
    saved=$config/podman-game-dir
    game=${BB_GAME_DIR:-}
    if [[ ${1:-} == --choose-game ]]; then
        shift
        game=
    elif [[ -z $game ]]; then
        if [[ -f $saved ]]; then
            IFS= read -r game < "$saved" || game=
            if [[ $game != /* || ! -f $game/eboot.bin ]]; then game=; fi
        elif [[ -z ${APPIMAGE:-} && -f ../games/CUSA02320/eboot.bin ]]; then
            game=../games/CUSA02320
        fi
    fi
    remember=false
    if [[ -z $game ]]; then
        if command -v zenity >/dev/null; then
            picker=(zenity --file-selection --directory --title="Choose the collection folder containing eboot.bin")
        elif command -v kdialog >/dev/null; then
            picker=(kdialog --getexistingdirectory "$HOME" --title "Choose the collection folder containing eboot.bin")
        else
            fail "Set BB_GAME_DIR to the extracted collection folder or install zenity."
        fi
        if game=$("${picker[@]}"); then
            remember=true
        else
            status=$?
            if [[ $status == 1 ]]; then
                echo "Folder selection cancelled. No settings changed." >&2
                exit 0
            fi
            fail "Could not open the folder picker. Set BB_GAME_DIR to the collection folder."
        fi
    fi
    [[ -n $game && -f $game/eboot.bin && -r $game/eboot.bin ]] || fail "Select the folder containing a readable eboot.bin."
    game=$(realpath -e -- "$game")
    [[ $game != *:* && $game != *$'\n'* ]] || fail "Podman needs a folder path without colons or line breaks."
    if [[ $remember == true ]]; then
        mkdir -p -- "$config"
        tmp=$(mktemp "$config/.podman-game-dir.XXXXXXXX")
        trap 'rm -f -- "$tmp"' EXIT
        printf '%s\n' "$game" > "$tmp"
        mv -fT -- "$tmp" "$saved"
        trap - EXIT
    fi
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
