#!/usr/bin/env sh
# Tests the backup of the Redis by the rclone service and bin/restore-redis.sh, with Docker: the
# backup goes to a temporary folder in place of Google Drive (docker-compose.backup-test.yml).
#
# 1. Writes keys to both Redis, with an AOF rewrite in between, as their AOF has in production.
# 2. Starts rclone and waits for its backup and its ping, which must report success.
# 3. Loses score-storage-redis with its volume, as on a new host, and checks that rclone keeps the
#    backup instead of copying the new, empty Redis over it, and reports a failure.
# 4. Restores score-storage-redis from Google Drive (the folder), and checks the keys, the AOF the
#    restore wrote, the emptied state of secondary-db-importer and the services running again.
# 5. Restores telegram-app-redis from a dump.rdb file, over keys written after the backup.
# 6. Restores score-storage-redis where the app has not run yet, as on a new host before its
#    first deploy, and starts it.
# shellcheck disable=SC2016 # the conditions of wait_for are single-quoted: it evaluates them
set -eu
cd "$(dirname "$0")/.."

export COMPOSE_PROJECT_NAME=pigeon-backup-test
export COMPOSE_FILE=docker-compose.base.yml:docker-compose.backup-test.yml
export HEALTHCHECK_BACKUP_PING_URL=http://backup-ping/ping
BACKUP_TEST_DRIVE=$(mktemp -d)
export BACKUP_TEST_DRIVE
chmod 777 "$BACKUP_TEST_DRIVE"

NEW_HOST=$COMPOSE_PROJECT_NAME-new-host

cleanup() {
  # rclone writes to the drive as root: on Linux only root may delete what it wrote
  docker compose run --rm --no-deps -T --entrypoint find rclone /drive -mindepth 1 -delete > /dev/null 2>&1 || true
  docker compose down --volumes --remove-orphans --timeout 1 > /dev/null 2>&1 || true
  COMPOSE_PROJECT_NAME=$NEW_HOST docker compose down --volumes --timeout 1 > /dev/null 2>&1 || true
  rm -rf "$BACKUP_TEST_DRIVE" || true
}
trap cleanup EXIT

fail() {
  echo "FAIL: $*" >&2
  docker compose logs rclone backup-ping >&2 || true
  exit 1
}

redis() { # redis <service> <command...>
  service=$1
  shift
  docker compose exec -T "$service" redis-cli "$@"
}

write_keys() { # write_keys <service> <prefix> <count>
  i=1
  while [ "$i" -le "$3" ]; do
    echo "SET $2:$i value"
    i=$((i + 1))
  done | docker compose exec -T "$1" redis-cli > /dev/null
}

wait_for() { # wait_for <seconds> <description> <condition>
  seconds=$1
  until eval "$3" > /dev/null 2>&1; do
    seconds=$((seconds - 1))
    [ "$seconds" -gt 0 ] || fail "no $2"
    sleep 1
  done
}

pings() {
  docker compose logs --no-log-prefix backup-ping | grep -c "/ping/$1 " || true
}

echo "== Write the data"
docker compose up -d --quiet-pull --no-deps --wait score-storage-redis telegram-app-redis
docker compose up -d --quiet-pull --no-deps backup-ping secondary-db-importer
docker compose exec -T secondary-db-importer sh -c 'echo "{\"state\": 1}" > "$STORAGE_FILE"'
for service in score-storage-redis telegram-app-redis; do
  write_keys "$service" old 1000
  redis "$service" BGREWRITEAOF > /dev/null
  sleep 1
  write_keys "$service" new 500
done

echo "== Back up"
docker compose up -d --quiet-pull --no-deps rclone
wait_for 120 "backup ping" '[ "$(pings 0)" -ge 1 ]'
BACKED_UP=$(cd "$BACKUP_TEST_DRIVE" && find . -type f | sort | tr '\n' ' ')
[ "$BACKED_UP" = "./score-storage-redis/dump.rdb ./telegram-app-redis/dump.rdb " ] ||
  fail "the backup holds $BACKED_UP"
echo "Backed up: $BACKED_UP"

echo "== Start rclone with the Redis, as a deploy does: it backs them up"
docker compose stop rclone score-storage-redis telegram-app-redis > /dev/null
docker compose up -d score-storage-redis telegram-app-redis rclone
wait_for 90 "backup ping after the start" '[ "$(pings 0)" -ge 2 ]'
[ "$(pings 1)" = 0 ] || fail "the backup failed after the start"

echo "== Lose score-storage-redis: the new, empty one is not backed up"
docker compose rm --stop --force rclone score-storage-redis > /dev/null
docker volume rm "${COMPOSE_PROJECT_NAME}_score-storage-redis" > /dev/null
BACKUP=$(cksum < "$BACKUP_TEST_DRIVE/score-storage-redis/dump.rdb")
docker compose up -d --no-deps --wait score-storage-redis
[ "$(redis score-storage-redis DBSIZE)" = 0 ] || fail "a new score-storage-redis is not empty"
docker compose up -d --no-deps rclone
wait_for 120 "failure ping" '[ "$(pings 1)" -ge 1 ]'
[ "$(cksum < "$BACKUP_TEST_DRIVE/score-storage-redis/dump.rdb")" = "$BACKUP" ] ||
  fail "the backup of score-storage-redis was overwritten by an empty Redis"

echo "== Restore score-storage-redis from the drive"
bin/restore-redis.sh score-storage-redis
[ "$(docker compose ps --status running --services | sort | tr '\n' ' ')" = \
  "backup-ping rclone score-storage-redis secondary-db-importer telegram-app-redis " ] ||
  fail "the services running after the restore: $(docker compose ps --status running --services)"
wait_for 30 "restored score-storage-redis" '[ "$(redis score-storage-redis PING)" = PONG ]'
[ "$(redis score-storage-redis DBSIZE)" = 1500 ] || fail "score-storage-redis holds $(redis score-storage-redis DBSIZE) keys"
[ "$(docker compose exec -T secondary-db-importer sh -c 'wc -c < "$STORAGE_FILE"')" = 0 ] ||
  fail "the state of secondary-db-importer is not empty"
# it loads the AOF the restore wrote, the same keys, after a restart
docker compose restart score-storage-redis > /dev/null
wait_for 30 "restarted score-storage-redis" '[ "$(redis score-storage-redis PING)" = PONG ]'
[ "$(redis score-storage-redis DBSIZE)" = 1500 ] || fail "score-storage-redis holds $(redis score-storage-redis DBSIZE) keys after a restart"
redis score-storage-redis INFO persistence | grep -q "^aof_enabled:1" || fail "score-storage-redis has no AOF"

echo "== Restore telegram-app-redis from a file"
write_keys telegram-app-redis lost 10
bin/restore-redis.sh telegram-app-redis "$BACKUP_TEST_DRIVE/telegram-app-redis/dump.rdb"
wait_for 30 "restored telegram-app-redis" '[ "$(redis telegram-app-redis PING)" = PONG ]'
[ "$(redis telegram-app-redis DBSIZE)" = 1500 ] || fail "telegram-app-redis holds $(redis telegram-app-redis DBSIZE) keys"
[ "$(redis telegram-app-redis EXISTS lost:1)" = 0 ] || fail "telegram-app-redis kept a key written after the backup"

echo "== Restore score-storage-redis on a new host"
COMPOSE_PROJECT_NAME=$NEW_HOST bin/restore-redis.sh score-storage-redis "$BACKUP_TEST_DRIVE/score-storage-redis/dump.rdb"
COMPOSE_PROJECT_NAME=$NEW_HOST docker compose up -d --no-deps --wait score-storage-redis
KEYS=$(COMPOSE_PROJECT_NAME=$NEW_HOST redis score-storage-redis DBSIZE)
[ "$KEYS" = 1500 ] || fail "score-storage-redis of the new host holds $KEYS keys"

echo "OK: backup and restore work"
