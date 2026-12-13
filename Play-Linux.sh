#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail
cd -- "$(dirname -- "$0")"
command -v podman >/dev/null || { echo "Install Podman first." >&2; exit 1; }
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
    game=$(realpath -e -- "${BB_GAME_DIR:-../games/CUSA02320}")
    [[ -f $game/eboot.bin ]] || { echo 'Set BB_GAME_DIR to the extracted collection.' >&2; exit 1; }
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
