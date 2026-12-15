# Pigeon app
[![CI/CD - integration build, testing and deploy](https://github.com/kneu-messenger-pigeon/pigeon-deploy/actions/workflows/ci-cd.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon-deploy/actions/workflows/ci-cd.yaml)
[![Deploy production](https://github.com/kneu-messenger-pigeon/pigeon-deploy/actions/workflows/production-deploy.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon-deploy/actions/workflows/production-deploy.yaml)

This repository deploys the application. The code of its services and packages is in the [pigeon](https://github.com/kneu-messenger-pigeon/pigeon) monorepo, which builds their images; [realtime-capture](https://github.com/kneu-messenger-pigeon/realtime-capture) is separate.

Implementation of a bot that sends students notifications with new scores added to the University's electronic journal (based on the engine "Dekanat").
Architecturally it is designed as a cross-platform solution (for any messanger). It provides an internal event bus (Kafka) with new scores events, score data  REST API, and a framework to make a bot for any messengers. For now, only the Telegram bot is implemented.

## Key points
 1. Microservice architecture in monorepo: the services and packages live in the [pigeon](https://github.com/kneu-messenger-pigeon/pigeon) monorepo, each service is a Docker image of its own.
 2. Event-based architecture: Kafka event bus and SQS.
 3. REST API
 4. 100% Unit test coverage
 5. Automatical integration testing. Includes browser automatization for JavaScript.
 6. CI/CD flow:
    -  Service unit test
    -  Service image build
    -  Build new application docker-compose.yml with latest sha256-hash of docker-images
    -  Test application build with integration test
    -  Commit new image hashes into docker-conpose.prod.yml
    -  Deploy prod
  7. Reliability monitoring: service health-check pinger, integrated with Docker health checks, sends a health signal to the healthcheck.io service.
  8. Reliability and stability monitoring: VictoriaMetrics with Grafana dashboard and alerting by key product metrics.
  9. Codecov report for code coverage analysis.

## Services
[comment]: <> (Start service list)

| Service | Release status | Codecov |
|---------|----------------|---------|
| [gateway](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/gateway) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) |  |
| [init-kafka](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/init-kafka) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=init-kafka)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/init-kafka) |
| [secondary-db-importer](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/secondary-db-importer) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=secondary-db-importer)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/secondary-db-importer) |
| [realtime-capture](https://github.com/kneu-messenger-pigeon/realtime-capture) | [![Release](https://github.com/kneu-messenger-pigeon/realtime-capture/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/realtime-capture/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/realtime-capture/graph/badge.svg?token=3XFR44LX9B)](https://codecov.io/gh/kneu-messenger-pigeon/realtime-capture) |
| [realtime-importer](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/realtime-importer) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=realtime-importer)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/realtime-importer) |
| [score-storage](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/score-storage) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=score-storage)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/score-storage) |
| [authorizer](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/authorizer) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=authorizer)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/authorizer) |
| [telegram-app](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/telegram-app) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=telegram-app)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/telegram-app) |
| [healthcheck-pinger](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/services/healthcheck-pinger) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=healthcheck-pinger)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/services/healthcheck-pinger) |

[comment]: <> (End service list)

## Packages

[comment]: <> (Start packages list)

| Package | Release status | Codecov |
|---------|----------------|---------|
| [authorizerapi](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/authorizerapi) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) |  |
| [authorizerclient](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/authorizerclient) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=authorizerclient)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/authorizerclient) |
| [clientframework](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/clientframework) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=clientframework)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/clientframework) |
| [dekanatevents](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/dekanatevents) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=dekanatevents)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/dekanatevents) |
| [events](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/events) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=events)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/events) |
| [filestorage](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/filestorage) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=filestorage)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/filestorage) |
| [ginrecovery](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/ginrecovery) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=ginrecovery)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/ginrecovery) |
| [kafkaconsumer](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/kafkaconsumer) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=kafkaconsumer)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/kafkaconsumer) |
| [logging](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/logging) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=logging)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/logging) |
| [scoreapi](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreapi) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=scoreapi)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreapi) |
| [scoreclient](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreclient) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=scoreclient)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreclient) |
| [supervisor](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/supervisor) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=supervisor)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/supervisor) |
| [victoriametricsinit](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/victoriametricsinit) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=victoriametricsinit)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/victoriametricsinit) |
| [berejant/go-kneu](https://github.com/berejant/go-kneu) | [![Test](https://github.com/berejant/go-kneu/actions/workflows/test.yaml/badge.svg)](https://github.com/berejant/go-kneu/actions/workflows/test.yaml) | [![codecov](https://codecov.io/gh/berejant/go-kneu/branch/main/graph/badge.svg?token=H5FUKIITQJ)](https://codecov.io/gh/berejant/go-kneu) |

[comment]: <> (End packages list)

## Logs

The Alloy of the host sends the logs of all its Docker containers to the Loki of the host, which
keeps them 30 days. In Grafana, Explore with the Loki data source shows those of Pigeon in
production with `{project="pigeon-app-prod"}`, and those of one service with
`{project="pigeon-app-prod", service="score-storage"}`; `stream` tells `stdout` from `stderr`.
Their configs are not in this repository: they are of the host, as Telegraf is.

On the host each container keeps at most 3 log files of 10 MB, which `docker compose logs`
reads.

## Backups and recovery

The app runs on one host, with no standby: when the host is lost, the app is down until it is
deployed on another one. A recovery may lose up to a day of data, which the next copy of the
secondary Dekanat DB brings back.

| State | What it is | Backup |
|-------|------------|--------|
| `score-storage-redis` | scores, lessons, disciplines, the current year: what the bot shows | `dump.rdb`, every 12 hours |
| `telegram-app-redis` | the students who authorized in the bot, and their chats | `dump.rdb`, every 12 hours |
| Redpanda | the events between the services, kept 7 days | none: the importers write them again |
| `secondary-db-importer-storage`, `realtime-importer-storage` | where the importers are in the Dekanat DBs | none: emptied, they import from the DB again |
| VictoriaMetrics | metrics | none |

The rclone service backs up the `dump.rdb` of each Redis to the Google Drive folder, once
`BGSAVE` has written it, and pings `HEALTHCHECK_BACKUP_PING_URL` with `/0`, or with `/1` when a
Redis was not backed up; after `/1` it tries again in an hour. It starts once both Redis are
healthy, and waits for a Redis that is still loading its data. It does not back up an empty
Redis: a Redis lost and started again empty does not replace its backup. The AOF of a Redis is not backed up, as it cannot be restored without
its `*.incr.aof` files. The `appendonlydir` folders that the Google Drive folder may still hold
come from an older backup, which copied them without these files: they cannot be restored.

[bin/test-backup-restore.sh](bin/test-backup-restore.sh) tests the backup and the restore with
Docker. The [Backup test](.github/workflows/backup-test.yaml) workflow runs it when they change.

### Restore a Redis

On the host, in the folder of the deploy (`REMOTE_PROD_DIR`), with `INFISICAL_TOKEN` set to the
token of the production environment:

```sh
curl -fsSLO https://raw.githubusercontent.com/kneu-messenger-pigeon/pigeon-deploy/main/bin/restore-redis.sh
chmod +x restore-redis.sh
infisical run --env=prod -- ./restore-redis.sh score-storage-redis  # or telegram-app-redis
```

[restore-redis.sh](bin/restore-redis.sh) stops the Redis, the service that uses it and rclone,
loads the last backup from Google Drive, or a `dump.rdb` given as the second argument, and starts
them again. Do not copy a `dump.rdb` into the volume of a Redis by hand: with `appendonly yes`,
Redis loads only its AOF, and starts empty when there is none.

- After `score-storage-redis`, the script also empties the state of the watcher of
  secondary-db-importer, which then imports the whole current education year from the secondary
  DB: the scores changed since the backup come back, and their students may be notified of them
  again.
- After `telegram-app-redis`, the students who authorized in the bot since the backup have to
  authorize again.

### Redpanda lost

When Redpanda does not start because its data is lost or corrupt, start it with an empty volume.
On the host, in the folder of the deploy:

```sh
docker compose stop
docker volume rm pigeon-app-prod_redpanda_data
infisical run --env=prod -- ./run-production.sh
```

init-kafka creates the topics again, and the services read them from the start. The events that
were not read yet are lost: the next copy of the secondary DB brings back their scores, but not
the notifications they would have sent.

### Host lost

1. Set up a host with Docker and the Infisical CLI, and point the variables `SSH_HOST`, `SSH_USER`
   and `REMOTE_PROD_DIR` and the secret `SSH_KEY` of the environments `integration-test` and
   `production` to it.
2. Before the first deploy, restore both Redis in `REMOTE_PROD_DIR`:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/kneu-messenger-pigeon/pigeon-deploy/main/docker-compose.prod.yml -o docker-compose.yml
   curl -fsSLO https://raw.githubusercontent.com/kneu-messenger-pigeon/pigeon-deploy/main/bin/restore-redis.sh
   chmod +x restore-redis.sh
   infisical run --env=prod -- ./restore-redis.sh score-storage-redis
   infisical run --env=prod -- ./restore-redis.sh telegram-app-redis
   ```

3. Run the Deploy production workflow. secondary-db-importer starts with an empty state and
   imports the whole current education year, which brings back the scores changed since the
   backup.

### References

 - [Codecov report page](https://app.codecov.io/gh/kneu-messenger-pigeon)
