module "alertmanager" {
  source = "git::https://github.com/canonical/alertmanager-k8s-operator//terraform?depth=1"

  app_name           = var.alertmanager.app_name
  base               = local.bases.o11y
  channel            = local.channels.alertmanager
  config             = var.alertmanager.config
  constraints        = var.alertmanager.constraints
  model_uuid         = local.model_uuid
  resources          = var.alertmanager.resources
  revision           = local.revisions.alertmanager
  storage_directives = var.alertmanager.storage_directives
  units              = var.alertmanager.units
}

module "catalogue" {
  source = "git::https://github.com/canonical/catalogue-k8s-operator//charm/terraform?depth=1"

  app_name           = var.catalogue.app_name
  base               = local.bases.o11y
  channel            = local.channels.catalogue
  config             = var.catalogue.config
  constraints        = var.catalogue.constraints
  model_uuid         = local.model_uuid
  resources          = var.catalogue.resources
  revision           = local.revisions.catalogue
  storage_directives = var.catalogue.storage_directives
  units              = var.catalogue.units
}

module "grafana" {
  source = "git::https://github.com/canonical/grafana-k8s-operator//terraform?depth=1"

  app_name           = var.grafana.app_name
  base               = local.bases.o11y
  channel            = local.channels.grafana
  config             = var.grafana.config
  constraints        = var.grafana.constraints
  model_uuid         = local.model_uuid
  resources          = var.grafana.resources
  revision           = local.revisions.grafana
  storage_directives = var.grafana.storage_directives
  units              = var.grafana.units
}

module "istio_beacon" {
  source = "git::https://github.com/canonical/service-mesh//charms/istio-beacon-k8s/terraform?depth=1"
  count  = var.mesh_enabled ? 1 : 0

  app_name           = var.istio_beacon.app_name
  base               = local.bases.istio_beacon
  channel            = local.channels.istio_beacon
  config             = var.istio_beacon.config
  constraints        = var.istio_beacon.constraints
  model_uuid         = local.model_uuid
  resources          = var.istio_beacon.resources
  revision           = local.revisions.istio_beacon
  storage_directives = var.istio_beacon.storage_directives
  units              = var.istio_beacon.units
}

module "istio_ingress" {
  source = "git::https://github.com/canonical/service-mesh//charms/istio-ingress-k8s/terraform?depth=1"
  count  = local.istio_ingress_enabled ? 1 : 0

  app_name           = var.istio_ingress.app_name
  base               = local.bases.istio_ingress
  channel            = local.channels.istio_ingress
  config             = var.istio_ingress.config
  constraints        = var.istio_ingress.constraints
  model_uuid         = local.model_uuid
  resources          = var.istio_ingress.resources
  revision           = local.revisions.istio_ingress
  storage_directives = var.istio_ingress.storage_directives
  units              = var.istio_ingress.units
}

module "loki" {
  source = "git::https://github.com/canonical/loki-operators//terraform?ref=5252099a36170e882648aa823e2de5ae83fdf871"

  anti_affinity                    = var.anti_affinity
  base                             = local.bases.o11y
  channel                          = local.channels.loki
  model_uuid                       = local.model_uuid
  s3_endpoint                      = local.s3_endpoint
  s3_secret_key                    = local.s3_secret_key
  s3_access_key                    = local.s3_access_key
  s3_bucket                        = try(local.s3_buckets.loki, null)
  s3_integrator_base               = local.bases.s3_integrator
  s3_integrator_channel            = local.channels.s3_integrator
  s3_integrator_config             = var.s3_integrator_application.config
  s3_integrator_constraints        = var.s3_integrator_application.constraints
  s3_integrator_revision           = local.revisions.s3_integrator
  s3_integrator_storage_directives = var.s3_integrator_application.storage_directives
  s3_integrator_units              = var.s3_integrator_application.units
  coordinator_config               = var.loki_coordinator.config
  coordinator_constraints          = var.loki_coordinator.constraints
  coordinator_resources            = var.loki_coordinator.resources
  coordinator_revision             = local.revisions.loki_coordinator
  coordinator_storage_directives   = var.loki_coordinator.storage_directives
  coordinator_units                = var.loki_coordinator.units
  worker_resources                 = var.loki_worker.resources
  worker_revision                  = local.revisions.loki_worker
  workers                          = local.loki_workers
}

module "mimir" {
  source = "git::https://github.com/canonical/mimir-operators//terraform?ref=ef53f9dfce0f377c563f721aa127dc3156e5aac4"

  anti_affinity                    = var.anti_affinity
  base                             = local.bases.o11y
  channel                          = local.channels.mimir
  model_uuid                       = local.model_uuid
  s3_endpoint                      = local.s3_endpoint
  s3_secret_key                    = local.s3_secret_key
  s3_access_key                    = local.s3_access_key
  s3_bucket                        = try(local.s3_buckets.mimir, null)
  s3_integrator_base               = local.bases.s3_integrator
  s3_integrator_channel            = local.channels.s3_integrator
  s3_integrator_config             = var.s3_integrator_application.config
  s3_integrator_constraints        = var.s3_integrator_application.constraints
  s3_integrator_revision           = local.revisions.s3_integrator
  s3_integrator_storage_directives = var.s3_integrator_application.storage_directives
  s3_integrator_units              = var.s3_integrator_application.units
  coordinator_config               = merge(var.mimir_coordinator.config, { "max_global_exemplars_per_user" = "100000" })
  coordinator_constraints          = var.mimir_coordinator.constraints
  coordinator_resources            = var.mimir_coordinator.resources
  coordinator_revision             = local.revisions.mimir_coordinator
  coordinator_storage_directives   = var.mimir_coordinator.storage_directives
  coordinator_units                = var.mimir_coordinator.units
  worker_resources                 = var.mimir_worker.resources
  worker_revision                  = local.revisions.mimir_worker
  workers                          = local.mimir_workers
}

module "opentelemetry_collector" {
  source = "git::https://github.com/canonical/opentelemetry-collector-k8s-operator//terraform?depth=1"

  app_name           = var.opentelemetry_collector.app_name
  base               = local.bases.o11y
  channel            = local.channels.otelcol
  config             = var.opentelemetry_collector.config
  constraints        = var.opentelemetry_collector.constraints
  model_uuid         = local.model_uuid
  resources          = var.opentelemetry_collector.resources
  revision           = local.revisions.otelcol
  storage_directives = var.opentelemetry_collector.storage_directives
  units              = var.opentelemetry_collector.units
}

module "ssc" {
  source = "git::https://github.com/canonical/self-signed-certificates-operator//terraform?depth=1"
  count  = var.internal_tls ? 1 : 0

  app_name    = var.ssc.app_name
  base        = local.bases.ssc
  channel     = local.channels.ssc
  config      = var.ssc.config
  constraints = var.ssc.constraints
  model_uuid  = local.model_uuid
  revision    = local.revisions.ssc
  units       = var.ssc.units
}

module "tempo" {
  source = "git::https://github.com/canonical/tempo-operators//terraform?ref=a57fbbf72932aacd0b97fb86335b90adfde571af"

  anti_affinity                    = var.anti_affinity
  base                             = local.bases.o11y
  channel                          = local.channels.tempo
  model_uuid                       = local.model_uuid
  s3_endpoint                      = local.s3_endpoint
  s3_access_key                    = local.s3_access_key
  s3_secret_key                    = local.s3_secret_key
  s3_bucket                        = try(local.s3_buckets.tempo, null)
  s3_integrator_base               = local.bases.s3_integrator
  s3_integrator_channel            = local.channels.s3_integrator
  s3_integrator_config             = var.s3_integrator_application.config
  s3_integrator_constraints        = var.s3_integrator_application.constraints
  s3_integrator_revision           = local.revisions.s3_integrator
  s3_integrator_storage_directives = var.s3_integrator_application.storage_directives
  s3_integrator_units              = var.s3_integrator_application.units
  coordinator_config               = var.tempo_coordinator.config
  coordinator_constraints          = var.tempo_coordinator.constraints
  coordinator_resources            = var.tempo_coordinator.resources
  coordinator_revision             = local.revisions.tempo_coordinator
  coordinator_storage_directives   = var.tempo_coordinator.storage_directives
  coordinator_units                = var.tempo_coordinator.units
  worker_resources                 = var.tempo_worker.resources
  worker_revision                  = local.revisions.tempo_worker
  workers                          = local.tempo_workers
}

module "traefik" {
  source = "git::https://github.com/canonical/traefik-k8s-operator//terraform?depth=1"
  count  = local.traefik_enabled ? 1 : 0

  app_name           = var.traefik.app_name
  base               = local.bases.traefik
  channel            = local.channels.traefik
  config             = var.cloud == "aws" ? { "loadbalancer_annotations" = "service.beta.kubernetes.io/aws-load-balancer-scheme=internet-facing" } : var.traefik.config
  constraints        = var.traefik.constraints
  model_uuid         = local.model_uuid
  resources          = var.traefik.resources
  revision           = local.revisions.traefik
  storage_directives = var.traefik.storage_directives
  units              = var.traefik.units
}
