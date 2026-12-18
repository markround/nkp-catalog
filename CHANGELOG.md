# Changelog

## [Unreleased]

- Nothing yet

## [0.5.1] - 2026-12-18

- [Coder](applications/coder/2.40.2/) `2.40.2` - self-hosted cloud development environments, with a PostgreSQL database managed by NKP's CloudNativePG operator (a dependency). Needs its own hostname, set with `coder.ingress.host`.

## [0.5.0] - 2026-12-11

### Added

- [Netdata](applications/netdata/3.7.185/) `3.7.185` (Netdata `v2.13.0`) - real-time monitoring of nodes, containers and Kubernetes, served under `/mdr/netdata` behind NKP's login. The dashboard is limited to 5 nodes unless connected to a paid Netdata Cloud plan.

### Updated

- [Argo CD](applications/argo-cd/10.20.9/) `10.18.0-mdr.1` -> `10.20.9` (Argo CD `v3.6.1` -> `v3.6.6`)
- [ECK Elasticsearch](applications/eck-elasticsearch/0.21.0/) `0.20.0` -> `0.21.0` (Elasticsearch `9.5.6`, unchanged)
- [ECK Kibana](applications/eck-kibana/0.21.0/) `0.20.0` -> `0.21.0` (Kibana `9.5.6`, unchanged)
- [ECK Operator](applications/eck-operator/3.6.0/) `3.5.0` -> `3.6.0`
- [GitLab](applications/gitlab/9.11.17/) `9.11.16` -> `9.11.17` (GitLab `18.11.15`)
- [Open WebUI](applications/open-webui/19.0.0/) `18.0.0-mdr.2` -> `19.0.0` (Open WebUI `0.13.0` -> `0.14.0`). Open WebUI 0.14.0 includes database migrations: back up its data before upgrading an existing install. See the [release notes](https://github.com/open-webui/open-webui/releases/tag/v0.14.0).
- [Valkey](applications/valkey/1.1.1/) `0.12.1` -> `1.1.1` (Valkey `9.1.3` -> `9.2.2`). Chart 1.x renamed several values: this app now sets `persistence` instead of `dataStorage`, and `extraConfig` instead of `valkeyConfig`. Overrides using the old names must be updated, as the chart refuses to render with them. See the chart's [upgrade notes](https://github.com/valkey-io/valkey-helm/blob/main/valkey/UPGRADE.md).
- [Vault](applications/vault/0.35.0/) `0.34.1` -> `0.35.0` (Vault `2.0.4` -> `2.2.2`)
- [VictoriaMetrics Operator](applications/victoria-metrics-operator/0.69.0/) `0.68.2` -> `0.69.0` (operator `v0.75.2` -> `v0.76.0`). Review the operator's [upgrade notes](https://docs.victoriametrics.com/operator/changelog/#v0760) if you use VTAgent, VMEstimator, VMAnomaly or `vmBackup.acceptEULA`.

## [0.4.2] - 2026-12-10

### Added

- Preview site at [https://markround.github.io/nkp-catalog/](https://markround.github.io/nkp-catalog/) where you can browse the catalog, vierw configuration details etc. 

## [0.4.1] - 2026-12-10

### Added

- [Gatekeeper Policy Manager](applications/gatekeeper-policy-manager/0.20.2/) `0.20.2` (GPM `v2.1.2`) - read-only web UI for NKP's Gatekeeper policies, served under `/mdr/gpm` behind NKP's login.
- [Zabbix](applications/zabbix/8.0.1/) `8.0.1` (Zabbix `8.0.0`) - monitoring with a built-in PostgreSQL on a 20Gi volume, served under `/mdr/zabbix`. Requires Kubernetes 1.34 or later.

## [0.4.0] - 2026-11-27

### Added

- [Descheduler](applications/descheduler/0.37.0/) `0.37.0` - evicts pods so they can be rescheduled onto better nodes, installed into `kube-system`.

### Updated

- Argo CD `10.12.1` -> `10.18.0-mdr.1` (chart `10.18.0`, Argo CD `v3.6.1`, unchanged)
  - The overview now notes that `global.domain` must be set to a hostname resolving to the NKP Traefik ingress, as the ingress only matches that host.
  - Argo CD's URL now includes the `/mdr/argo-cd` path, fixing SSO callbacks (Dex and OIDC) and status badge links, which previously pointed at the root of the host. The overview lists the callback URLs to register with an identity provider.
  - The overview now explains how to retrieve the initial `admin` password.
  - The NKP dashboard link now points at `https://<global.domain>/mdr/argo-cd/` instead of a path relative to the cluster's ingress address.
- [Dynatrace Operator](applications/dynatrace-operator/1.11.1-mdr.1/) `1.11.1` -> `1.11.1-mdr.1`
  - The chart is now installed from Dynatrace's classic Helm repository instead of the OCI registry on ECR Public, which frequently rate limits anonymous pulls. The chart itself is unchanged.
- [Kasten K10](applications/k10/9.0.5-mdr.7/) `9.0.5-mdr.6` -> `9.0.5-mdr.7`
  - The NKP dashboard entry now reports the correct version.
- Open WebUI `18.0.0-mdr.1` -> `18.0.0-mdr.2` (chart `18.0.0`, unchanged)
  - `WEBUI_URL` is now `https://<ingress.host>`. The chart previously set it to `http://`, as TLS is terminated by Traefik rather than configured on the ingress, which broke OAuth/SSO redirects and generated links.
  - Added an NKP dashboard link, pointing at `https://<ingress.host>/`.
- VictoriaMetrics Operator `0.68.1` -> `0.68.2` (operator `v0.75.0` -> `v0.75.2`)

## [0.3.0] - 2026-11-11

### Added

- [Whereabouts](applications/whereabouts/0.9.4/) `0.9.4` - IPAM CNI plugin, installed into `kube-system`.

### Updated

- Argo CD `10.7.2` -> `10.12.1` (Argo CD `v3.6.1`)
  - **The UI has moved from `/argo-cd` to `/mdr/argo-cd`.** The NKP dashboard link is updated automatically, update any bookmarks or CLI `--grpc-web-root-path` settings.
  - The dashboard entry now reports the correct chart version.
- Dynatrace Operator `1.6.1` -> `1.11.1`
  - **Now installs into the `dynatrace` namespace** instead of the workspace namespace, matching the upstream chart defaults and Dynatrace documentation. Create `DynaKube` resources there.
  - `DynaKube` API versions `v1beta1`–`v1beta4` are no longer served; use `v1beta5` or `v1beta6`.
  - The overview now links to the Dynatrace Kubernetes quickstart for next steps (creating a `DynaKube`).
- Open WebUI `18.0.0` -> `18.0.0-mdr.1`
  - **Now exposed through the NKP Traefik ingress instead of a `LoadBalancer` service.** A hostname must be set with the `ingress.host` Helm value (default `chat.example.com`).


## [0.2.0] - 2026-11-04

### Added

- ECK Elasticsearch `0.20.0`
- ECK Kibana `0.20.0`
- Open WebUI `18.0.0`
- Valkey `0.12.1`
- Vault `0.34.1`

### Updated

- GitLab `9.0.2` -> `9.11.16`

## [0.1.0] - 2026-10-23

### Added

- VictoriaMetrics Operator `0.68.1`
- [VictoriaMetrics Single](applications/vmsingle/0.1.4/) `0.1.4`

### Updated

- [MDR Demo](applications/mdr-demo/0.1.2/) `0.1.1` -> `0.1.2`

## [0.0.8] - 2026-10-22

### Updated

- Kasten K10 `9.0.5-mdr.5` -> `9.0.5-mdr.6`

## [0.0.7] - 2026-10-22

### Updated

- Kasten K10 `9.0.5-mdr.4` -> `9.0.5-mdr.5`

## [0.0.6] - 2026-09-17

### Updated

- Kasten K10 `9.0.5-mdr.3` -> `9.0.5-mdr.4`

## [0.0.5] - 2026-09-16

### Added

- [Arcadians](applications/arcadians/0.1.0/) `0.1.0`

## [0.0.4] - 2026-09-16

### Added

- Kasten K10 `9.0.5-mdr.3`

## [0.0.3] - 2026-09-04

### Added

- Argo CD `10.7.2`
- Dynatrace Operator `1.6.1`
- ECK Operator `3.5.0`
- GitLab `9.0.2`

## [0.0.2] - 2026-09-04

### Added

- [Acme Issuers](applications/acme-issuers/0.4.1/) `0.4.1`

## [0.0.1] - 2026-09-04

Initial release.

### Added

- [MDR Common](applications/mdr-common/0.1.0/) `0.1.0`
- MDR Demo `0.1.1`
