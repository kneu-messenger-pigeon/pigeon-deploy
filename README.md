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
| [scoreapi](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreapi) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=scoreapi)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreapi) |
| [scoreclient](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreclient) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=scoreclient)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/scoreclient) |
| [supervisor](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/supervisor) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=supervisor)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/supervisor) |
| [victoriametricsinit](https://github.com/kneu-messenger-pigeon/pigeon/tree/main/pkg/victoriametricsinit) | [![Release](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml/badge.svg)](https://github.com/kneu-messenger-pigeon/pigeon/actions/workflows/release.yaml) | [![codecov](https://codecov.io/gh/kneu-messenger-pigeon/pigeon/graph/badge.svg?token=3WPXiKvvKA&component=victoriametricsinit)](https://app.codecov.io/gh/kneu-messenger-pigeon/pigeon/tree/main/pkg/victoriametricsinit) |
| [berejant/go-kneu](https://github.com/berejant/go-kneu) | [![Test](https://github.com/berejant/go-kneu/actions/workflows/test.yaml/badge.svg)](https://github.com/berejant/go-kneu/actions/workflows/test.yaml) | [![codecov](https://codecov.io/gh/berejant/go-kneu/branch/main/graph/badge.svg?token=H5FUKIITQJ)](https://codecov.io/gh/berejant/go-kneu) |

[comment]: <> (End packages list)

### References

 - [Codecov report page](https://app.codecov.io/gh/kneu-messenger-pigeon)
