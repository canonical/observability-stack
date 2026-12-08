---
myst:
 html_meta:
   description: "Enable TLS encryption in COS and COS Lite - secure communication between Observability Stack components with HTTPS/TLS configuration."
---

# How to configure TLS encryption in COS

Both COS and COS Lite, have 2 sections of the deployment (internal and external) which can implement TLS communication.

The combination of these 2 configurations provides our products with 4 modes of operation:

1. Both `external` and `internal` TLS communication, i.e. `full TLS encryption`
2. Only `external` TLS communication
3. Only `internal` TLS communication (default)
4. Neither `external` nor `internal` TLS communication, i.e. `unencrypted`

```{note}
As an alternative to `internal` TLS, COS (but not COS Lite) can secure internal communication 
by leveraging the Istio service mesh. When `mesh_enabled = true`, the COS components are placed
on the mesh and use mTLS between each other. Please note that you need [istio-k8s](https://canonical-service-mesh-documentation.readthedocs-hosted.com/latest/istio/)
already installed to use this feature.
```

<!-- Note: edit this diagram by dragging it into a drawio editor -->
![high-level-tls.png](/assets/high-level-tls.png)

## Full TLS encryption implementation details

The recommended deployment for COS implements full TLS encryption, which requires an external certificates provider offer URL (cross-model relation) and has the following semantics:

- The external CA provides a certificate for Traefik's external URL.
- Within the COS model, workloads communicate via K8s FQDN URLs, except (on a case-by-case basis) when they have ingress relations
- COS charms generate CSRs with the K8s FQDN as the SAN DNS and the internal CA signs.
- All COS charms trust the internal CA by installing the CA certificate in the charm and workload containers, using the `update-ca-certificates` tool.
- Traefik establishes a secure connection with its proxied apps by trusting the local CA.

COS Lite with full TLS encryption is described in the diagram below. The diagram is limited to prometheus and alertmanager for brevity and clarity.

```{note}
This TLS diagram is relevant for COS as well, if prometheus is replaced with Mimir.
```

```{mermaid}
%%{init: { "theme": "dark" } }%%
flowchart TB
  subgraph COS [cos-model]
    traefik[traefik]
    prometheus[prometheus]
    alertmanager[alertmanager]
    localca[local-ca]
  end

  subgraph CAModel [ca-model]
    direction TB
    cert-provider[certificates provider]
  end

  subgraph ObserveModel [observable-model]
    grafana[grafana-agent]
  end

  grafana -->|"remote_write<br>(example.com)"| prometheus
  prometheus -->|"self-monitoring<br>(am-0.cluster.local)"| alertmanager
  cert-provider -->|"tls_certificates<br>(example.com)"| traefik
  traefik -->|"ingress-per-unit<br>(prom-0.cluster.local)"| prometheus
  traefik -->|"ingress-per-app<br>(am-*.cluster.local)"| alertmanager

  prometheus -->|"tls_certificates<br>(prom-0.cluster.local)"| localca
  alertmanager -->|"tls_certificates<br>(am-0.cluster.local)"| localca
  localca -->|"certificate_transfer<br>(local_ca)"| traefik

  cert-provider -->|"certificate_transfer<br>(external_ca)"| grafana

  classDef Charm stroke:white,stroke-width:1px,color:white,rx:8px,ry:8px
  class traefik,prometheus,alertmanager,localca,grafana,cert-provider Charm
```

As with any TLS configuration, keep in mind best practices such as frequent certificate rotation. See [this guide](https://charmhub.io/blackbox-exporter-k8s/docs/monitor-ssl-certificates) for an example of monitoring certificates.

```{warning} currently there is a [known issue](https://github.com/canonical/operator/issues/970) due to which some COS relations are limited to in-cluster relations only.
```

## S3 endpoint TLS encryption

### Charmed S3 storage backend

If the S3 backend is charmed, then manually adding a [receive-ca-cert relation](https://charmhub.io/integrations/certificate_transfer) between the CA (which signed the S3 endpoint) to all `s3-integrator` charms, is recommended. This is currently not supported by the Terraform module.

### Non-charmed S3 storage backend

Some COS charms use an S3-integrator to communicate with an S3 storage backend. In some deployment architectures, the S3 endpoint is serving via TLS and will not have a public trusted SSL CA, e.g. on-premise storage.

The S3-integrator charm exposes a [`tls-ca-chain` option](https://charmhub.io/s3-integrator/configurations#tls-ca-chain) for the complete CA chain used to validate the S3 endpoint. For COS-managed integrators, set this option in `s3_integrator_application.config`. If you use `s3_provider` instead, configure trust on the provider outside the COS module.

## Deployment

Using the following Terraform root module, you can control `external` and `internal` TLS.

To enable `internal` TLS, set the `internal_tls` value to `true`. To enable `external` TLS, supply the `external_certificates_offer_url` value with a `certificates` provider's Juju offer URL, from the `ssc` module in this example. The combination of these settings enables full encryption.

```{Note}
If you are using COS Lite, create a cos-lite module with the cos-lite source: [`git::https://github.com/canonical/observability-stack//terraform/cos-lite`](https://github.com/canonical/observability-stack/tree/main/terraform/cos-lite).

The [COS Lite bundle](https://charmhub.io/cos-lite) is now deprecated in favor of Terraform modules.
```

```{literalinclude} /how-to/deploy-and-manage/cos-tls.tf
```

The `internal_tls` variable determines if a COS-internal `self-signed-certificates` application is deployed and integrated with COS components for TLS.

Ensure that you have provided any required variables (update the `... other inputs ...` placeholder) for the respective COS module before applying the configuration, by running `terraform apply`.
