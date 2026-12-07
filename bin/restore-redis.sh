#!/usr/bin/env sh
# Restores a Redis of the app from its backup: the dump.rdb that the rclone service copies to
# Google Drive every 12 hours, or a dump.rdb given as the second argument.
#
#   infisical run --env=prod -- ./restore-redis.sh score-storage-redis
#   ./restore-redis.sh telegram-app-redis ./dump.rdb
#
# Run it where the app runs, in the folder of its docker-compose.yml: the WORKDIR of the deploy.
# Download from Google Drive needs the environment of the deploy, hence infisical.
#
# It stops the Redis, the service that uses it and rclone, which must not back up the Redis while
# it is restored, replaces the data of the Redis with the dump, and starts again those of them
# that were running. Where the app has not run yet, as on a new host, it only fills the volume of
# the Redis: deploy after it.
#
# After score-storage-redis it also empties the state of the watcher of secondary-db-importer, so
# that the whole current education year is imported again from the secondary DB: the scores
# changed since the backup come back, and their students may be notified of them again.
set -eu

REDIS=${1:-}
DUMP=${2:-}
case "$REDIS" in
  score-storage-redis | telegram-app-redis) ;;
  *)
    echo "usage: $0 score-storage-redis|telegram-app-redis [dump.rdb]" >&2
    exit 2
    ;;
esac
CLIENT=${REDIS%-redis}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

if [ -n "$DUMP" ]; then
  cp "$DUMP" "$TMP/dump.rdb"
else
  echo "Downloading $REDIS/dump.rdb from Google Drive"
  # the rclone service has the config of Google Drive; its own command, the backup, is not run
  docker compose run --rm --no-deps -T -e RESTORE_REDIS="$REDIS" -v "$TMP:/restore" \
    --entrypoint sh rclone -c '
      echo "$RCLONE_CONFIG_GDRIVE_SERVICE_ACCOUNT_FILE_CONTENTS" > "$RCLONE_CONFIG_GDRIVE_SERVICE_ACCOUNT_FILE"
      rclone copyto -v "gdrive:$RESTORE_REDIS/dump.rdb" /restore/dump.rdb'
fi
if ! [ -s "$TMP/dump.rdb" ]; then
  echo "No dump.rdb to restore" >&2
  exit 1
fi

RUNNING=$(docker compose ps --status running --services | grep -xE "$REDIS|$CLIENT|rclone" || true)
docker compose stop rclone "$CLIENT" "$REDIS"

# With appendonly yes Redis loads only its AOF, and starts empty when there is none. So the dump
# is loaded with appendonly off, then appendonly is turned on: Redis writes an AOF of the data.
echo "Restoring $REDIS"
docker compose run --rm --no-deps -T -v "$TMP:/restore:ro" --entrypoint sh "$REDIS" -c '
  set -e
  cd /data
  rm -rf appendonlydir dump.rdb
  cp /restore/dump.rdb dump.rdb
  redis-server --dir /data --appendonly no --save "" --daemonize yes --logfile /data/restore.log
  until [ "$(redis-cli PING 2>/dev/null)" = PONG ]; do sleep 0.2; done
  echo "Loaded $(redis-cli DBSIZE) keys"
  redis-cli CONFIG SET appendonly yes > /dev/null
  until [ -f appendonlydir/appendonly.aof.manifest ] &&
    redis-cli INFO persistence | grep -q "^aof_rewrite_in_progress:0" &&
    redis-cli INFO persistence | grep -q "^aof_rewrite_scheduled:0"; do sleep 0.5; done
  if ! redis-cli INFO persistence | grep -q "^aof_last_bgrewrite_status:ok"; then
    cat restore.log
    exit 1
  fi
  redis-cli SHUTDOWN > /dev/null 2>&1 || true
  while redis-cli PING > /dev/null 2>&1; do sleep 0.2; done
  rm restore.log
  chown -R redis:redis /data
  echo "Wrote its AOF"'

if [ "$REDIS" = score-storage-redis ] && [ -n "$(docker compose ps -a -q secondary-db-importer)" ]; then
  echo "Emptying the state of the watcher of secondary-db-importer"
  IMPORTER_RUNNING=$(docker compose ps --status running --services | grep -x secondary-db-importer || true)
  docker compose stop secondary-db-importer
  docker compose run --rm --no-deps -T --entrypoint sh secondary-db-importer -c ': > "$STORAGE_FILE"'
  RUNNING="$RUNNING $IMPORTER_RUNNING"
fi

if [ -n "$(echo "$RUNNING" | tr -d ' \n')" ]; then
  # shellcheck disable=SC2086 # one word per service
  docker compose start $RUNNING
fi
echo "Restored $REDIS"
