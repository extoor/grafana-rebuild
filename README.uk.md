[English](README.md) | **Українська** | [Русский](README.ru.md)

# grafana-rebuild

[![image](https://github.com/extoor/grafana-rebuild/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/grafana-rebuild/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/grafana-rebuild/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/grafana-rebuild/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/grafana-rebuild)](LICENSE)

Офіційний slim-образ [Grafana](https://github.com/grafana/grafana) з оновленими пакетами Alpine, тож у ньому немає
відомих вразливостей HIGH / CRITICAL застарілих пакетів. Більше нічого не змінено: той самий entrypoint (`/run.sh`),
користувач 472 і налаштування (`GF_*`); додано `HEALTHCHECK` на `/api/health` (порт 3000).

Образ: `ghcr.io/extoor/grafana-rebuild`, linux/amd64 і linux/arm64.

## Навіщо

Офіційний `grafana/grafana:13.4.0-slim` має 7 знахідок HIGH (trivy) у пакетах Alpine (busybox, OpenSSL), виправлені
версії яких уже є в Alpine; сам образ перезбирають з ними лише з наступним релізом Grafana.

## Теги

- `<version>-sec` (наприклад `13.4.0-sec`), `<version>-sec-r<n>` для перезбирання тієї самої версії Grafana зі
  змінами тут (див. [CHANGELOG.md](CHANGELOG.md)); закріплюйте разом із digest;
- `latest` і `sha-<commit>` з `main`; `weekly-<date>` з щотижневого перезбирання (поточні пакети Alpine).

## Використання (docker compose)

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

Дані, записані Grafana, що працювала від root, належать root: один раз віддайте їх 472 (`chown -R 472:0 ./grafana`).
З іншим `GF_SERVER_HTTP_PORT` задайте `healthcheck` у compose для цього порту.

## Як збирається й перевіряється

- `upstream.env` називає версію Grafana; `FROM` у Dockerfile закріплює її slim-образ за digest (workflow checks
  падає, якщо вони різні). Dependabot пропонує нові digest того самого тегу; нові версії — вручну.
- `test.yml` (кожен pull request і push): збирання, trivy (будь-яка HIGH / CRITICAL — помилка), не root, запуск лише
  для читання: `/api/health` відповідає з database ok, healthy.
- `image.yml`: на `main` публікує образ з атестацією походження й SBOM, створює git-тег нового релізу; щотижневе
  перезбирання; зелені pull requests Dependabot зливаються.
- `scan.yml`: щоденне сканування trivy образу `latest` (вкладка Security, червоний бейдж при новій CVE);
  `upstream.yml`: щоденна перевірка нового релізу Grafana (червоний бейдж).

Новий реліз Grafana: прочитати release notes, вказати `FROM` (тег `<version>-slim` і digest), `GRAFANA_VERSION` і
`REVISION=1` в `upstream.env`, додати запис у CHANGELOG, push.

## Ліцензія

AGPL-3.0, як у Grafana ([LICENSE](LICENSE)).
