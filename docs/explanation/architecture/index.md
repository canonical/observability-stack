---
myst:
  html_meta:
    description: "COS architecture, deployment topology, Juju model layout, stack variants, and telemetry pipelines."
---

(architecture)=

# Architecture & topology

Information about COS architecture, deployment topology, the Juju model
layout, and the different stack variants available.

![COS architecture: workloads send telemetry through the OpenTelemetry Collector to Loki, Tempo, and Mimir; Grafana queries it; Alertmanager routes alerts, with COS Alerter as an out-of-band watchdog.](/assets/cos-architecture.svg)

## Design philosophy

The guiding principles and goals behind the COS architecture.

```{toctree}
:maxdepth: 1

Design goals <design-goals>
```

## Topology & models

How COS organizes charms, relations, and models within the Juju ecosystem.

```{toctree}
:maxdepth: 1

Juju topology <juju-topology>
Juju topology labels <juju-topology-labels>
Model topology for COS Lite <cos-lite-model-topology>
```

## Stack shape & data flow

The available stack configurations and how telemetry moves through them.

```{toctree}
:maxdepth: 1

Telemetry flow <telemetry-flow>
```

## Coordinated workers

The coordinated workers pattern and the role it plays in COS HA.

```{toctree}
:maxdepth: 1

Coordinated workers <coordinated-workers>
```

## Peripheral charms

Charms that extend COS by producing or forwarding telemetry from external
sources.

```{toctree}
:maxdepth: 1

Peripheral charms <peripheral-charms/index>
```
