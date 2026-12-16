[English](README.md) | [Українська](README.uk.md) | **Русский**

# grafana-rebuild

[![image](https://github.com/extoor/grafana-rebuild/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/grafana-rebuild/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/grafana-rebuild/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/grafana-rebuild/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/grafana-rebuild)](LICENSE)

Официальный slim-образ [Grafana](https://github.com/grafana/grafana) с обновлёнными пакетами Alpine, поэтому в нём
нет известных уязвимостей HIGH / CRITICAL устаревших пакетов. Больше ничего не изменено: тот же entrypoint
(`/run.sh`), пользователь 472 и настройки (`GF_*`); добавлен `HEALTHCHECK` на `/api/health` (порт 3000).

Образ: `ghcr.io/extoor/grafana-rebuild`, linux/amd64 и linux/arm64.

## Зачем

У официального `grafana/grafana:13.4.0-slim` 7 находок HIGH (trivy) в пакетах Alpine (busybox, OpenSSL),
исправленные версии которых уже есть в Alpine; сам образ пересобирают с ними только со следующим релизом Grafana.

## Теги

- `<version>-sec` (например `13.4.0-sec`), `<version>-sec-r<n>` для пересборки той же версии Grafana с изменениями
  здесь (см. [CHANGELOG.md](CHANGELOG.md)); закрепляйте вместе с digest;
- `latest` и `sha-<commit>` из `main`; `weekly-<date>` из еженедельной пересборки (текущие пакеты Alpine).

## Использование (docker compose)

```yaml
services:
  grafana:
    image: ghcr.io/extoor/grafana-rebuild:13.4.0-sec@sha256:<digest>
    volumes:
      - ./grafana:/var/lib/grafana          # owned by 472
    read_only: true
    tmpfs: ["/tmp:size=64m,uid=472,gid=0,mode=0700"]
    cap_drop: [ALL]
    security_opt: [no-new-privileges:true]
    mem_limit: 1g
    pids_limit: 256
```

Данные, записанные Grafana, работавшей от root, принадлежат root: один раз отдайте их 472 (`chown -R 472:0 ./grafana`).
С другим `GF_SERVER_HTTP_PORT` задайте `healthcheck` в compose для этого порта.

## Как собирается и проверяется

- `upstream.env` называет версию Grafana; `FROM` в Dockerfile закрепляет её slim-образ по digest (workflow checks
  падает, если они различаются). Dependabot предлагает новые digest того же тега; новые версии — вручную.
- `test.yml` (каждый pull request и push): сборка, trivy (любая HIGH / CRITICAL — ошибка), не root, запуск только для
  чтения: `/api/health` отвечает с database ok, healthy.
- `image.yml`: на `main` публикует образ с аттестацией происхождения и SBOM, создаёт git-тег нового релиза;
  еженедельная пересборка; зелёные pull requests Dependabot сливаются.
- `scan.yml`: ежедневное сканирование trivy образа `latest` (вкладка Security, красный бейдж при новой CVE);
  `upstream.yml`: ежедневная проверка нового релиза Grafana (красный бейдж).

Новый релиз Grafana: прочитать release notes, указать `FROM` (тег `<version>-slim` и digest), `GRAFANA_VERSION` и
`REVISION=1` в `upstream.env`, добавить запись в CHANGELOG, push.

## Лицензия

AGPL-3.0, как у Grafana ([LICENSE](LICENSE)).
