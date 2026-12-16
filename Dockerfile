# Grafana: the official slim image (Alpine) of upstream.env, with every Alpine package upgraded, so the image has no
# known HIGH / CRITICAL vulnerability of an outdated package (the official 13.4.0-slim: 7 HIGH in busybox and OpenSSL).
# Nothing else changes: same entrypoint (/run.sh), same user (472), same settings. Added: a HEALTHCHECK on
# /api/health (port 3000, Grafana's default; with another GF_SERVER_HTTP_PORT set the compose health check instead).
# The weekly rebuild (image.yml) picks up newer Alpine packages; Dependabot proposes new upstream digests and versions.
FROM docker.io/grafana/grafana:13.4.0-slim@sha256:d9396b0512fbc30b7512e230982ca9be6462c4db0da3fa541da7f8b346ac82e2

USER root
RUN apk upgrade --no-cache
USER 472

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s \
    CMD ["wget", "-q", "--spider", "http://127.0.0.1:3000/api/health"]
