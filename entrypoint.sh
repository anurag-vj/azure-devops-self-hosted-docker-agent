#!/usr/bin/env bash
set -Eeuo pipefail

socket=/var/run/docker.sock
if [[ ! -S "${socket}" ]]; then
    echo "Docker socket not found at ${socket}; mount the host Docker socket." >&2
    exit 1
fi

socket_gid="$(stat -c '%g' "${socket}")"
if getent group "${socket_gid}" >/dev/null; then
    socket_group="$(getent group "${socket_gid}" | cut -d: -f1)"
else
    socket_group="docker-socket-${socket_gid}"
    groupadd --gid "${socket_gid}" "${socket_group}"
fi

usermod --append --groups "${socket_group}" azp
exec gosu azp /azp/start.sh
