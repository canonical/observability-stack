# Terraform module for the COS solution

This is a Terraform module facilitating the deployment of the COS solution, using the [Terraform juju provider](https://github.com/juju/terraform-provider-juju/). For more information, refer to the provider [documentation](https://registry.terraform.io/providers/juju/juju/latest/docs). This Terraform module deploys COS with Mimir, Tempo and Loki in their microservices modes, and other charms in monolithic mode.

> [!NOTE]
> `s3-integrator` itself doesn't act as an S3 object storage system. For the HA solution to be functional, `s3-integrator` needs to point to an S3-like storage. See [this guide](https://documentation.ubuntu.com/observability/latest/tutorial/installation/cos-canonical-k8s-sandbox/#set-up-s3) to learn how to connect to an S3-like storage. If you deploy the COS TF module with an s3-integrator from `channel=2/edge` and `>=rev243`, then the buckets are automatically created for you.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_juju"></a> [juju](#requirement\_juju) | >= 1.4.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_juju"></a> [juju](#provider\_juju) | >= 1.4.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_alertmanager"></a> [alertmanager](#module\_alertmanager) | git::https://github.com/canonical/alertmanager-k8s-operator//terraform?depth=1 | n/a |
| <a name="module_catalogue"></a> [catalogue](#module\_catalogue) | git::https://github.com/canonical/catalogue-k8s-operator//charm/terraform?depth=1 | n/a |
| <a name="module_grafana"></a> [grafana](#module\_grafana) | git::https://github.com/canonical/grafana-k8s-operator//terraform?depth=1 | n/a |
| <a name="module_istio_beacon"></a> [istio\_beacon](#module\_istio\_beacon) | git::https://github.com/canonical/service-mesh//charms/istio-beacon-k8s/terraform?depth=1 | n/a |
| <a name="module_istio_ingress"></a> [istio\_ingress](#module\_istio\_ingress) | git::https://github.com/canonical/service-mesh//charms/istio-ingress-k8s/terraform?depth=1 | n/a |
| <a name="module_loki"></a> [loki](#module\_loki) | git::https://github.com/canonical/loki-operators//terraform?depth=1 | n/a |
| <a name="module_mimir"></a> [mimir](#module\_mimir) | git::https://github.com/canonical/mimir-operators//terraform?depth=1 | n/a |
| <a name="module_opentelemetry_collector"></a> [opentelemetry\_collector](#module\_opentelemetry\_collector) | git::https://github.com/canonical/opentelemetry-collector-k8s-operator//terraform?depth=1 | n/a |
| <a name="module_ssc"></a> [ssc](#module\_ssc) | git::https://github.com/canonical/self-signed-certificates-operator//terraform?depth=1 | n/a |
| <a name="module_tempo"></a> [tempo](#module\_tempo) | git::https://github.com/canonical/tempo-operators//terraform?depth=1 | n/a |
| <a name="module_traefik"></a> [traefik](#module\_traefik) | git::https://github.com/canonical/traefik-k8s-operator//terraform?depth=1 | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_alertmanager"></a> [alertmanager](#input\_alertmanager) | Application configuration for Alertmanager. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "alertmanager")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_anti_affinity"></a> [anti\_affinity](#input\_anti\_affinity) | Enable anti-affinity constraints across all HA modules (Mimir, Loki, Tempo) | `bool` | `true` | no |
| <a name="input_catalogue"></a> [catalogue](#input\_catalogue) | Application configuration for Catalogue. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "catalogue")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 1)<br/>  })</pre> | `{}` | no |
| <a name="input_cloud"></a> [cloud](#input\_cloud) | Kubernetes cloud or environment where this COS module will be deployed (e.g self-managed, aws) | `string` | `"self-managed"` | no |
| <a name="input_external_ca_cert_offer_url"></a> [external\_ca\_cert\_offer\_url](#input\_external\_ca\_cert\_offer\_url) | A Juju offer URL (e.g. admin/external-ca.send-ca-cert) of a CA providing the 'certificate\_transfer' integration for applications to trust ingress via Traefik. | `string` | `null` | no |
| <a name="input_external_certificates_offer_url"></a> [external\_certificates\_offer\_url](#input\_external\_certificates\_offer\_url) | A Juju offer URL of a CA providing the 'tls\_certificates' integration for Traefik to supply it with server certificates | `string` | `null` | no |
| <a name="input_grafana"></a> [grafana](#input\_grafana) | Application configuration for Grafana. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "grafana")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_ingress"></a> [ingress](#input\_ingress) | Per-component toggle for ingress integrations | <pre>object({<br/>    alertmanager            = optional(bool, true)<br/>    catalogue               = optional(bool, true)<br/>    grafana                 = optional(bool, true)<br/>    loki                    = optional(bool, true)<br/>    mimir                   = optional(bool, true)<br/>    opentelemetry_collector = optional(bool, true)<br/>    tempo                   = optional(bool, false)<br/>  })</pre> | `{}` | no |
| <a name="input_internal_tls"></a> [internal\_tls](#input\_internal\_tls) | Specify whether to use TLS or not for internal COS communication. By default, TLS is enabled using self-signed-certificates | `bool` | `true` | no |
| <a name="input_istio_beacon"></a> [istio\_beacon](#input\_istio\_beacon) | Application configuration for istio-beacon, only deployed when `mesh_enabled` is true. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "istio-beacon")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 1)<br/>  })</pre> | `{}` | no |
| <a name="input_istio_ingress"></a> [istio\_ingress](#input\_istio\_ingress) | Application configuration for istio-ingress, which replaces Traefik as the reverse proxy when `mesh_enabled` is true. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "istio-ingress")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 1)<br/>  })</pre> | `{}` | no |
| <a name="input_loki_coordinator"></a> [loki\_coordinator](#input\_loki\_coordinator) | Application configuration for Loki Coordinator. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_loki_worker"></a> [loki\_worker](#input\_loki\_worker) | Application configuration for all Loki Workers. The backend\_*, read\_*, and write\_* settings apply only to distributed workers. all\_config and all\_storage\_directives apply only to the all-role worker when monolithic is true. constraints, resources, and revision apply in both modes. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    all_config                 = optional(map(string), {})<br/>    backend_config             = optional(map(string), {})<br/>    read_config                = optional(map(string), {})<br/>    write_config               = optional(map(string), {})<br/>    constraints                = optional(string, "arch=amd64")<br/>    resources                  = optional(map(string), {})<br/>    revision                   = optional(number, null)<br/>    all_storage_directives     = optional(map(string), {})<br/>    backend_storage_directives = optional(map(string), {})<br/>    read_storage_directives    = optional(map(string), {})<br/>    write_storage_directives   = optional(map(string), {})<br/>    backend_units              = optional(number, 3)<br/>    read_units                 = optional(number, 3)<br/>    write_units                = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_mesh_enabled"></a> [mesh\_enabled](#input\_mesh\_enabled) | Route COS traffic through the Istio service mesh, which provides mTLS between COS components. This module does NOT deploy the Istio control plane: before enabling this, you must have already satisfied the istio-k8s dependency by deploying it in another Juju model (e.g. `istio-system`). See https://canonical-service-mesh-documentation.readthedocs-hosted.com/latest/istio/how-to/ | `bool` | `false` | no |
| <a name="input_mimir_coordinator"></a> [mimir\_coordinator](#input\_mimir\_coordinator) | Application configuration for Mimir Coordinator. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    revision           = optional(number, null)<br/>    resources          = optional(map(string), {})<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_mimir_worker"></a> [mimir\_worker](#input\_mimir\_worker) | Application configuration for all Mimir Workers. The backend\_*, read\_*, and write\_* settings apply only to distributed workers. all\_config and all\_storage\_directives apply only to the all-role worker when monolithic is true. constraints, resources, and revision apply in both modes. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    all_config                 = optional(map(string), {})<br/>    backend_config             = optional(map(string), {})<br/>    read_config                = optional(map(string), {})<br/>    write_config               = optional(map(string), {})<br/>    constraints                = optional(string, "arch=amd64")<br/>    resources                  = optional(map(string), {})<br/>    revision                   = optional(number, null)<br/>    all_storage_directives     = optional(map(string), {})<br/>    backend_storage_directives = optional(map(string), {})<br/>    read_storage_directives    = optional(map(string), {})<br/>    write_storage_directives   = optional(map(string), {})<br/>    backend_units              = optional(number, 3)<br/>    read_units                 = optional(number, 3)<br/>    write_units                = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_model"></a> [model](#input\_model) | Model configuration. When `uuid` is set, an existing model is looked up; otherwise a new model is created with the given fields. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/model | <pre>object({<br/>    uuid = optional(string)<br/>    name = optional(string, "cos")<br/>    cloud = optional(object({<br/>      name   = string<br/>      region = optional(string)<br/>    }))<br/>    annotations       = optional(map(string))<br/>    config            = optional(map(string))<br/>    constraints       = optional(string)<br/>    credential        = optional(string)<br/>    target_controller = optional(string)<br/>  })</pre> | `{}` | no |
| <a name="input_monolithic"></a> [monolithic](#input\_monolithic) | Deploy one single-unit worker with all roles for each of Loki, Mimir, and Tempo. Configure that worker with all\_config and all\_storage\_directives on the corresponding loki\_worker, mimir\_worker, or tempo\_worker input; distributed role settings are ignored. Shared worker constraints, resources, and revision still apply. Coordinators and other applications are unaffected. Switching modes replaces the worker applications. | `bool` | `false` | no |
| <a name="input_opentelemetry_collector"></a> [opentelemetry\_collector](#input\_opentelemetry\_collector) | Application configuration for OpenTelemetry Collector. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "otelcol")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_postgresql_offer_url"></a> [postgresql\_offer\_url](#input\_postgresql\_offer\_url) | A Juju offer URL (e.g. admin/postgresql.database) of a PostgreSQL service providing the 'postgresql\_client' integration for applications to connect to the database. | `string` | `null` | no |
| <a name="input_risk"></a> [risk](#input\_risk) | Risk level that the applications are (unless overwritten by individual channels) deployed from | `string` | `"edge"` | no |
| <a name="input_s3_connection"></a> [s3\_connection](#input\_s3\_connection) | Endpoint and credentials for COS-managed S3 integrators, with a separate bucket for each component. Set exactly one of s3\_connection or s3\_provider. | <pre>object({<br/>    endpoint   = string<br/>    access_key = string<br/>    secret_key = string<br/>    buckets = optional(object({<br/>      loki  = optional(string, "loki")<br/>      mimir = optional(string, "mimir")<br/>      tempo = optional(string, "tempo")<br/>    }), {})<br/>  })</pre> | `null` | no |
| <a name="input_s3_integrator"></a> [s3\_integrator](#input\_s3\_integrator) | Application configuration for COS-managed S3 integrators. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 1)<br/>  })</pre> | `{}` | no |
| <a name="input_s3_provider"></a> [s3\_provider](#input\_s3\_provider) | An existing S3 provider application in the COS model or an offer from another model on the same controller. Set app\_name or offer\_url, not both; optionally specify the provider's relation\_endpoint. | <pre>object({<br/>    app_name          = optional(string)<br/>    offer_url         = optional(string)<br/>    relation_endpoint = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_ssc"></a> [ssc](#input\_ssc) | Application configuration for Self-signed-certificates. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "ca")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 1)<br/>  })</pre> | `{}` | no |
| <a name="input_store_url"></a> [store\_url](#input\_store\_url) | Base URL of the Charmhub-compatible store used by the `juju_charm` data source to resolve charm revisions. Defaults to Charmhub when null. Set this to the offline Charmhub mirror in air-gapped environments. | `string` | `null` | no |
| <a name="input_tempo_coordinator"></a> [tempo\_coordinator](#input\_tempo\_coordinator) | Application configuration for Tempo Coordinator. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_tempo_worker"></a> [tempo\_worker](#input\_tempo\_worker) | Application configuration for all Tempo workers. The role-specific *\_config, *\_storage\_directives, and *\_units settings apply only to distributed workers. all\_config and all\_storage\_directives apply only to the all-role worker when monolithic is true. constraints, resources, and revision apply in both modes. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    all_config                                  = optional(map(string), {})<br/>    querier_config                              = optional(map(string), {})<br/>    query_frontend_config                       = optional(map(string), {})<br/>    ingester_config                             = optional(map(string), {})<br/>    distributor_config                          = optional(map(string), {})<br/>    compactor_config                            = optional(map(string), {})<br/>    metrics_generator_config                    = optional(map(string), {})<br/>    constraints                                 = optional(string, "arch=amd64")<br/>    resources                                   = optional(map(string), {})<br/>    revision                                    = optional(number, null)<br/>    all_storage_directives                      = optional(map(string), {})<br/>    compactor_worker_storage_directives         = optional(map(string), {})<br/>    distributor_worker_storage_directives       = optional(map(string), {})<br/>    ingester_worker_storage_directives          = optional(map(string), {})<br/>    metrics_generator_worker_storage_directives = optional(map(string), {})<br/>    querier_worker_storage_directives           = optional(map(string), {})<br/>    query_frontend_worker_storage_directives    = optional(map(string), {})<br/>    compactor_units                             = optional(number, 3)<br/>    distributor_units                           = optional(number, 3)<br/>    ingester_units                              = optional(number, 3)<br/>    metrics_generator_units                     = optional(number, 3)<br/>    querier_units                               = optional(number, 3)<br/>    query_frontend_units                        = optional(number, 3)<br/>  })</pre> | `{}` | no |
| <a name="input_traefik"></a> [traefik](#input\_traefik) | Application configuration for Traefik. For more details: https://registry.terraform.io/providers/juju/juju/latest/docs/resources/application | <pre>object({<br/>    app_name           = optional(string, "traefik")<br/>    config             = optional(map(string), {})<br/>    constraints        = optional(string, "arch=amd64")<br/>    resources          = optional(map(string), {})<br/>    revision           = optional(number, null)<br/>    storage_directives = optional(map(string), {})<br/>    units              = optional(number, 3)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_components"></a> [components](#output\_components) | All Terraform charm modules which make up this product module |
| <a name="output_model_uuid"></a> [model\_uuid](#output\_model\_uuid) | UUID of the Juju model containing COS. |
| <a name="output_offers"></a> [offers](#output\_offers) | All Juju offers which are exposed by this product module |
<!-- END_TF_DOCS -->

## Usage

### Using different Terraform Juju provider versions

#### Provider v0
If you require the Terraform Juju provider `< 1.0.0`, then deploy the COS module with the `tf-provider-v0` tag:

```hcl
module "cos" {
  source     = "git::https://github.com/canonical/observability-stack//terraform/cos?ref=tf-provider-v0"
  # ... and other required variables ...
}
```

Otherwise, you can deploy from main (without `?ref`) which supports the v1 Terraform Juju provider. See the [v1 migration documentation](https://documentation.ubuntu.com/terraform-provider-juju/v1/howto/manage-provider/upgrade-provider-to-v1/) if you need to upgrade your modules.

#### Provider >= 1.0.0, < 1.4.0
If you require the Terraform Juju provider `< 1.4.0`, then deploy the COS module from the [c1c8bd9](https://github.com/canonical/observability-stack/commit/c1c8bd9a17abe079242eb9535c6b7a4fa8832a02) commit hash:

```hcl
module "cos" {
  source     = "git::https://github.com/canonical/observability-stack//terraform/cos?ref=c1c8bd9a17abe079242eb9535c6b7a4fa8832a02"
  # ... and other required variables ...
}
```

### Deploy from the module root

Set exactly one of `s3_connection` or `s3_provider` in a private variable file. The storage choice and, for managed integrators, the endpoint must be known at plan time. Do not commit real credentials.

```bash
cd observability-stack/terraform/cos
terraform init
terraform apply -var-file=storage.tfvars
```

### Deploy as a child module

COS defaults to distributed Loki, Mimir, and Tempo, with three units per worker application. This example uses COS-managed S3 integrators with an existing S3 endpoint such as MicroCeph RGW:

```hcl
terraform {
  required_version = ">= 1.11"
  required_providers {
    juju = {
      source  = "juju/juju"
      version = "~> 1.0"
    }
  }
}

variable "s3_access_key" {
  type      = string
  sensitive = true
}

variable "s3_secret_key" {
  type      = string
  sensitive = true
}

module "cos" {
  source  = "git::https://github.com/canonical/observability-stack//terraform/cos"
  grafana = { units = 1 } # Set postgresql_offer_url to run multiple Grafana units.

  s3_connection = {
    endpoint   = "https://s3.example.com"
    access_key = var.s3_access_key
    secret_key = var.s3_secret_key
  }
}
```

Use `s3_connection.buckets` to override the default bucket names (`loki`, `mimir`, and `tempo`). Use `s3_integrator` for managed integrator charm application settings such as `config` and `revision`.

Then, use terraform to deploy the module:

```shell
terraform init
terraform apply
```

### Use an existing S3 provider

To skip the managed integrators, omit `s3_connection` and set `s3_provider`. COS relates the provider to all three coordinators. It does not deploy the provider, configure its buckets, or create its offer. Make sure the provider supplies separate buckets for Loki, Mimir, and Tempo and advertises an S3 endpoint reachable from the COS model.

For an existing application in the same model:

```hcl
s3_provider = {
  app_name          = "storage"
  relation_endpoint = "s3-credentials"
}
```

For an existing offer from another model on the same Juju controller:

```hcl
s3_provider = {
  offer_url = "admin/storage.s3"
}
```

Set `relation_endpoint` explicitly if the provider or offer has more than one compatible endpoint. Otherwise, Juju infers it. Cross-controller offers are not supported.

### Upgrade the S3 inputs

Move the old flat inputs `s3_endpoint`, `s3_access_key`, and `s3_secret_key` to `s3_connection.endpoint`, `s3_connection.access_key`, and `s3_connection.secret_key`. Move any `loki_bucket`, `mimir_bucket`, or `tempo_bucket` override under `s3_connection.buckets` using the respective `loki`, `mimir`, or `tempo` key. Keep existing bucket names during an upgrade. Existing `s3_integrator` charm application tuning stays under `s3_integrator` and does not need to be renamed.

The new configuration requires three distinct, non-empty bucket names and rejects `role-*` settings in distributed worker config. It also rejects connection or bucket settings in `s3_integrator.config`; set those through `s3_connection` instead.

### Preset catalog

The [`presets/`](presets/) directory contains reusable deployment shapes such as a single-unit dev topology or a deployment with ingress disabled. They are plain Terraform variable files (`.tfvars`), so they can be applied directly or copied as-is into a `module "cos"` block.

For a lightweight deployment, set `monolithic = true` to run one all-role worker with one unit per component. This leaves coordinators and other apps unchanged. Combine it with the single-unit preset from `terraform/cos` to scale those apps down too:

```shell
terraform apply -var-file=storage.tfvars -var-file=presets/single-unit.tfvars -var=monolithic=true
```

Monolithic workers always have one unit. Configure them with `all_config` and `all_storage_directives` on the corresponding worker input. Distributed role settings such as `write_config` or `ingester_worker_storage_directives` are ignored in this mode, and setting `all_*` values in distributed mode has no effect. Shared worker `constraints`, `resources`, and `revision` apply in both modes.

Without `all_storage_directives`, the workers use the charm's default storage sizes. Set them before deploying to production, for example:

```hcl
monolithic   = true
loki_worker  = { all_storage_directives = { "loki-persisted" = "10G" } }
mimir_worker = { all_storage_directives = { "data" = "20G" } }
tempo_worker = { all_storage_directives = { "wal" = "10G" } }
```

#### Known Juju issue.

This [Juju issue](https://github.com/juju/juju/issues/20210) exists on Juju `< 3.6.11` where you may see a message like this one, after running `terraform apply`:

```
╷
│ Error: Client Error
│ 
│   with module.cos.module.mimir.juju_secret.mimir_s3_credentials_secret,
│   on /home/mt/work/canonical/repos/observability/terraform/modules/mimir/main.tf line 1, in resource "juju_secret" "mimir_s3_credentials_secret":
│    1: resource "juju_secret" "mimir_s3_credentials_secret" {
│ 
│ Unable to add secret, got error: rolebindings.rbac.authorization.k8s.io "model-cos"
│ already exists
╵
```

If you are forced to use Juju `< 3.6.11`, a workaround to this is to retry `terraform apply` a few times. Otherwise, create a fresh Juju controller with version `>= 3.6.11`

### Deploy COS on AWS EKS

> **Note:** This deployment assumes that the required AWS infrastructure is already provisioned and that a Juju controller has been bootstrapped.  
> Additionally, a Juju model must be ready in advance.
> 
> See [provision AWS infrastructure](../aws-infra/README.md)

In order to deploy COS on AWS, set the `cloud` input of the `cos` module to `aws`, point `model` at the existing model's UUID, and pass the S3 connection including the three bucket names:

```hcl
variable "cos_model_uuid" {
  description = "UUID of the Juju model created by the AWS bootstrap."
  type        = string
}

variable "s3_connection" {
  description = "S3 endpoint, credentials, and bucket names from the aws-infra outputs."
  type = object({
    endpoint   = string
    access_key = string
    secret_key = string
    buckets = object({
      loki  = string
      mimir = string
      tempo = string
    })
  })
  sensitive = true
}

module "cos" {
  source = "git::https://github.com/canonical/observability-stack//terraform/cos"
  cloud  = "aws"
  model  = { uuid = var.cos_model_uuid }

  s3_connection = var.s3_connection

  # Scaling Grafana beyond one unit requires postgresql_offer_url.
  grafana = { units = 1 }
}
```

Then, use terraform to deploy the module. The Juju provider targets the current controller, so make sure the bootstrapped controller is selected:
```bash
juju switch cos-controller
export TF_VAR_cos_model_uuid="$(juju show-model cos-controller:cos --format=json | jq -er '.[]."model-uuid"')"
# Read this from the root module that called aws-infra; it contains credentials.
export TF_VAR_s3_connection="$(terraform -chdir=<aws-infra-root> output -json s3_connection)"
terraform init
terraform apply
```
