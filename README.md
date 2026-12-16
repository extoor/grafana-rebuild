**English** | [Українська](README.uk.md) | [Русский](README.ru.md)

# grafana-rebuild

[![image](https://github.com/extoor/grafana-rebuild/actions/workflows/image.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/image.yml)
[![image scan](https://github.com/extoor/grafana-rebuild/actions/workflows/scan.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/scan.yml)
[![checks](https://github.com/extoor/grafana-rebuild/actions/workflows/checks.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/checks.yml)
[![upstream](https://github.com/extoor/grafana-rebuild/actions/workflows/upstream.yml/badge.svg)](https://github.com/extoor/grafana-rebuild/actions/workflows/upstream.yml)
[![license](https://img.shields.io/github/license/extoor/grafana-rebuild)](LICENSE)

The official [Grafana](https://github.com/grafana/grafana) slim image with every Alpine package upgraded, so it has no
known HIGH / CRITICAL vulnerability of an outdated package. Nothing else changes: same entrypoint (`/run.sh`), user
472 and settings (`GF_*`); a `HEALTHCHECK` on `/api/health` (port 3000) is added.

Image: `ghcr.io/extoor/grafana-rebuild`, linux/amd64 and linux/arm64.

## Why

The official `grafana/grafana:13.4.0-slim` has 7 HIGH findings (trivy) in its Alpine packages (busybox, OpenSSL)
whose fixed versions are already in Alpine; the image is only rebuilt with them by Grafana's next release.

## Tags

- `<version>-sec` (e.g. `13.4.0-sec`), `<version>-sec-r<n>` for a rebuild of the same Grafana version with changes
  here (see [CHANGELOG.md](CHANGELOG.md)); pin it with its digest;
- `latest` and `sha-<commit>` from `main`; `weekly-<date>` from the weekly rebuild (current Alpine packages).

## Usage (docker compose)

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

Data written by a Grafana that ran as root belongs to root: give it to 472 once (`chown -R 472:0 ./grafana`). With
another `GF_SERVER_HTTP_PORT`, set a compose `healthcheck` for that port.

## How it is built and checked

- `upstream.env` names the Grafana version; the Dockerfile's `FROM` pins its slim image by digest (the checks
  workflow fails when they differ). Dependabot proposes new digests of the same tag; new versions are taken by hand.
- `test.yml` (every pull request and push): build, trivy (any HIGH / CRITICAL fails), not root, a read-only run:
  `/api/health` answers with the database ok, healthy.
- `image.yml`: on `main` publishes the image with provenance attestation and SBOM, creates the git tag of a new
  release; weekly rebuild; green Dependabot pull requests are merged.
- `scan.yml`: daily trivy scan of `latest` (Security tab, red badge on a new CVE); `upstream.yml`: daily check for a
  new Grafana release (red badge).

New Grafana release: read its release notes, set the `FROM` (tag `<version>-slim` and digest), `GRAFANA_VERSION`
and `REVISION=1` in `upstream.env`, add a CHANGELOG entry, push.

## License

AGPL-3.0, as Grafana ([LICENSE](LICENSE)).
