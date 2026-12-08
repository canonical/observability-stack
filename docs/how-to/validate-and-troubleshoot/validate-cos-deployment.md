---
myst:
 html_meta:
  description: "Validate a COS deployment by checking Juju model configurations, charm options, data storage, and more."
---

# How to validate a COS deployment

## Juju model

- `juju model-config automatically-retry-hooks` is set to True.
- Inspect resource limits for Loki, Mimir, Tempo.

## Disk space

- PVC volume should be >> the default 1Gi.
- WAL in Loki, Mimir, should be substantial.
- S3 storage used should increase incrementally.
    - [`compactor.compaction_interval`](https://grafana.com/docs/mimir/latest/configure/configuration-parameters/#compactor) for Mimir is 1h by default.
    - [`compactor.compaction_interval`](https://grafana.com/docs/loki/latest/operations/storage/retention/#retention-configuration) for Loki is 10m by default.

## Data

- Loki, Mimir, and Tempo each have an S3 relation. With `s3_connection`, each has a dedicated integrator with its bucket name set in the charm config. With `s3_provider`, all three are related to the configured provider.
- The S3 buckets used by Loki, Mimir, and Tempo are not empty.

## Alertmanager

- Inspect firing alerts. Only the watchdog should fire.
- Alert labels are sufficient for 1:1 identification of alert origin.
- Confirm alerts reach PagerDuty.

## Grafana

- All data sources pass connectivity test.
- Inspect the self-monitoring dashboards. Make sure "no data" exists only in panels where it makes sense. For a template that follows the whole pipeline, see [How to use the deployment dashboard](use-deployment-dashboard).

## HA

- Repeatedly query the Loki/Mimir app IP while `kubectl`-deleting 2 out of its 3 worker nodes.
- (How to simulate Ceph node outage?)
