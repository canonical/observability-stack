---
myst:
 html_meta:
   description: "Install the Canonical Observability Stack: preparation checklist covering sizing, networking, storage, and deployment options."
---

# How to install COS

This guide walks you through the prerequisites and deployment planning needed to install the Canonical Observability Stack (COS). Use it to prepare your environment, create a Terraform plan, and deploy supporting components in the recommended order.

## Preparation

Before deploying COS or COS Lite, work through the items below.

### COS flavor

The [flavor of COS](/explanation/overview/what-is-cos) to install depends on your use case.
If you want to install on edge devices, want to rely on local storage, or do not need high availability, then COS Lite is likely the right choice; otherwise
you should probably go with "full" COS.

```{mermaid}
graph LR

subgraph env["Monitored environment"]
opentelemetry-collector
end

subgraph k8s["K8s cluster"]
COS
end

subgraph pc["Public cloud"]
cos-alerter["COS Alerter"]
end

subgraph storage["Storage cluster"]
S3
end

opentelemetry-collector ---|telemetry| COS
COS --- S3
COS --- cos-alerter
```

### Kubernetes cluster

Deploy COS on a high-availability Kubernetes cluster with at least 3 control plane nodes.

### Sizing

Use the [sizing guide](/reference/system-requirements) to determine the minimum hardware for your deployment.
If you don't yet know how much telemetry your workloads generate, start with [How to evaluate telemetry volume](/how-to/configure-and-tune/evaluate-telemetry-volume).

Follow the [storage best practices](/reference/storage) to set up a distributed storage backend with a replication factor of 3.
Do **not** use `hostPath` storage in production.

### Configure networking

Review the [networking best practices](/reference/networking) and ensure:

- A load balancer (for example, MetalLB) is available to give Traefik a stable IP.
- Egress is open for Charmhub, the Juju OCI registry, and Snapcraft.

### Plan for TLS

Production deployments should use TLS.
See [How to configure TLS encryption](/how-to/deploy-and-manage/configure-tls-encryption) for the available modes and what you need to prepare (for example, an external certificates provider).

### Authentication and authorization

Only the Grafana and Traefik charms support authentication.
To expose Grafana publicly, deploy two Traefik charms: one for internal connections and another for external access to provide ingress.

### Dedicated Juju controller and model

You should bootstrap a dedicated Juju controller and model just for COS. See [How to configure the Juju model of COS](configure-juju-model.md) to determine if you want a module-managed or target an existing Juju model.

### Strict reproducibility

Review [How to configure COS for strict reproducibility](configure-strict-reproducibility.md) guide if you have production-like requirements.

## Terraform plan

For COS, configure either `s3_integrator` or `s3_provider`, not both. To have COS deploy and configure the S3 integrators, create a `main.tf` file like this one:

```hcl
module "cos" {
  source = "git::https://github.com/canonical/observability-stack//terraform/cos?ref=main"
  risk   = "edge"

  s3_integrator = {
    endpoint   = "http://IP_ADDRESS:PORT"
    access_key = "REPLACE_ME"
    secret_key = "REPLACE_ME"
  }
}
```

For the default Grafana unit count, follow [How to configure Grafana's database](configure-grafana-database.md).

The optional `s3_integrator.buckets` object lets you override the bucket names for `loki`, `mimir`, and `tempo`. The defaults are `loki`, `mimir`, and `tempo`, respectively. Use `s3_integrator_application` for charm application settings such as `config` and `revision`.

This example uses the `main` development branch. For a supported deployment, pin a release tag from the [COS tags](https://github.com/canonical/observability-stack/tags) list and follow the documentation for that release.

### Use an existing S3 provider

To connect COS to an existing Juju application that provides the S3 relation, replace `s3_integrator` with `s3_provider`. For a provider in the COS model, set both the application name and its relation endpoint:

```hcl
s3_provider = {
  app_name          = "my-s3-provider"
  relation_endpoint = "s3-credentials"
}
```

For a provider in another model on the same controller, set the offer URL instead. The `relation_endpoint` is optional in this case and has no default:

```hcl
s3_provider = {
  offer_url = "admin/storage.my-s3-offer"
}
```

COS relates Loki, Mimir, and Tempo to that provider instead of deploying its own S3 integrators.

## Deploy COS Alerter

COS Alerter is a watchdog service for COS. Deploy it on dedicated infrastructure that is separate from your COS or COS Lite deployment. For more information, including deployment details, see the [COS Alerter repository](https://github.com/canonical/cos-alerter).

## Deploy individual components

If you are not deploying the full Canonical Observability Stack and only need a
specific COS component on Juju, see the component-focused guides:

- [How to deploy Mimir on Juju](deploy-mimir-on-juju)
- [How to deploy Loki on Juju](deploy-loki-on-juju)

## Next steps

- To investigate the telemetry pipeline of the deployment, see [How to use the deployment dashboard](../validate-and-troubleshoot/use-deployment-dashboard).
- To confirm the deployment is healthy, see [How to validate a COS deployment](../validate-and-troubleshoot/validate-cos-deployment).
