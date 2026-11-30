#!/usr/bin/env bash
set -euo pipefail

STACK=${STACK:-$HOME/stack}
STOP=${STOP-plex open-webui}

restic() { docker compose -f "$STACK/compose.yml" run --rm -T restic "$@"; }

if [ -n "$STOP" ]; then
  trap 'docker compose -f "$STACK/compose.yml" start $STOP' EXIT
  docker compose -f "$STACK/compose.yml" stop $STOP
fi

restic backup \
  --exclude '/data/plex-config/Library/Application Support/Plex Media Server/Cache' \
  --exclude /data/open-webui/cache \
  --exclude /data/stack/secrets/restic_password \
  /data/plex-config /data/open-webui /data/grafana-data \
  /data/stack/.env /data/stack/secrets

restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
restic check
