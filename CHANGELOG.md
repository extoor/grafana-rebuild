# Changelog

One entry per image release tag (`<grafana-version>-sec[-r<n>]`, see upstream.env); the top one must match
upstream.env (checked by the checks workflow).

## 13.4.1-sec

2026-12-27

- Grafana 13.4.1: security fixes of Grafana itself (CVE-2026-110329, -111006, -119063, -130388, -130389, -130404,
  -142621); built with Go 1.27.5 and golang.org/x/net 0.65.0, so the Go findings that kept 13.4.0-sec from being
  published (CVE-2026-97044, -97048, -97049, -97050, -97053) are fixed.

## 13.4.0-sec

2026-12-16

- First build: the official `grafana/grafana:13.4.0-slim` (pinned by digest) with all Alpine packages upgraded
  (`apk upgrade`); the official image has 7 HIGH by trivy (busybox CVE-2026-140044, OpenSSL CVE-2026-107494 and
  CVE-2026-124709). Same entrypoint, user 472 and settings; a HEALTHCHECK on `/api/health` added.
