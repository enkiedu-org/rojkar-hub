#!/usr/bin/env bash
# Installs or updates the Rojkar hub on a server with Docker: Unraid, TrueNAS SCALE or any Linux host.
#   curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | sudo bash
# It pulls one image, checked by its digest, and starts one container. It changes nothing else.
# Optional, before "bash": HUB_ADDRESS (https://… as the apps reach the hub), HUB_PORT, ADMIN_PORT,
# ADMIN_BIND (address of this server the admin page answers on; without it only this server itself).
set -euo pipefail

readonly NAME=rojkar-hub
# Filled in for each release: what is pulled is exactly what was tested.
readonly IMAGE="${HUB_IMAGE:-ghcr.io/enkiedu-org/rojkar-hub@sha256:01f31af7a9a7b6f83e75d262b7c89a8456fa71fabcd68b0e28d5f7a7ffaa5e9c}"
readonly ICON=https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/rojkar-hub.png
readonly HUB_PORT="${HUB_PORT:-4540}"
readonly ADMIN_PORT="${ADMIN_PORT:-4541}"

say() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

# A setting of the container that runs now, so that an update keeps it.
present() {
  { docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$NAME" 2>/dev/null || true; } | sed -n "s/^$1=//p"
}

present_bind() {
  docker inspect -f '{{(index (index .HostConfig.PortBindings "4541/tcp") 0).HostIp}}' "$NAME" 2>/dev/null || true
}

check_settings() {
  [[ -z "$1" || "$1" == https://* ]] || fail "HUB_ADDRESS starts with https://"
  [[ "$2" != "0.0.0.0" && "$2" != "::" ]] || fail "ADMIN_BIND names one address of your own network, never all of them"
}

run_hub() {
  local address="$1" bind="$2"
  docker run -d --name "$NAME" --restart unless-stopped \
    -p "$HUB_PORT:4540" -p "$bind:$ADMIN_PORT:4541" \
    -e ROJKAR_HUB_BEHIND_PROXY=true -e ROJKAR_HUB_ADMIN_LISTEN=:4541 -e ROJKAR_HUB_PUBLIC_URL="$address" \
    -v rojkar-hub-data:/data \
    --read-only --cap-drop ALL --security-opt no-new-privileges --memory 150m \
    --label net.unraid.docker.icon="$ICON" \
    "$IMAGE" >/dev/null
}

# The old container stays until the new one answers.
replace_hub() {
  docker rm -f "$NAME-old" >/dev/null 2>&1 || true
  if docker inspect "$NAME" >/dev/null 2>&1; then
    docker stop "$NAME" >/dev/null
    docker rename "$NAME" "$NAME-old"
  fi
  if run_hub "$@" && answers; then
    docker rm -f "$NAME-old" >/dev/null 2>&1 || true
    return
  fi
  docker logs "$NAME" >&2 || true
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  if docker rename "$NAME-old" "$NAME" 2>/dev/null; then
    docker start "$NAME" >/dev/null
    fail "the new version did not start (log above); the old one runs again"
  fi
  fail "the hub did not start (log above)"
}

answers() {
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    [[ "$(curl -fsS "http://127.0.0.1:$HUB_PORT/v1/health" 2>/dev/null)" == *rojkar-hub* ]] && return
    sleep 1
  done
  return 1
}

print_next_steps() {
  local bind="$1" code page
  code="$(docker logs "$NAME" 2>&1 | sed -n 's/.*set-up code: //p' | tail -n 1)"
  page="http://$bind:$ADMIN_PORT"
  say "The hub runs."
  echo "1. Forward an https address of your reverse proxy to port $HUB_PORT of this server (README, step 3)."
  if [[ "$bind" == "127.0.0.1" ]]; then
    page="http://localhost:$ADMIN_PORT"
    echo "2. On your own computer run:  ssh -L $ADMIN_PORT:localhost:$ADMIN_PORT root@<this server>"
    echo "   and leave it open. Then open the admin page there: $page"
  else
    echo "2. Open the admin page: $page"
  fi
  if [[ -n "$code" ]]; then
    echo "   One-time set-up code: $code"
  fi
  echo "Never forward port $ADMIN_PORT through the reverse proxy or your router."
}

main() {
  [[ $EUID -eq 0 ]] || fail "run as root (TrueNAS: type sudo -i first, then paste the line again)"
  command -v docker >/dev/null || fail "docker not found"
  command -v curl >/dev/null || fail "curl not found"
  local address bind
  address="${HUB_ADDRESS:-$(present ROJKAR_HUB_PUBLIC_URL)}"
  bind="${ADMIN_BIND:-$(present_bind)}"
  bind="${bind:-127.0.0.1}"
  check_settings "$address" "$bind"
  say "Pulling $IMAGE"
  docker pull "$IMAGE"
  say "Starting container $NAME"
  replace_hub "$address" "$bind"
  print_next_steps "$bind"
}

# In a function and on the last line: a download that breaks off runs nothing.
main "$@"
