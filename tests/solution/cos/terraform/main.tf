terraform {
  required_version = ">= 1.5"
  required_providers {
    juju = {
      source  = "juju/juju"
      version = ">= 1.0"
    }
  }
}

variable "internal_tls" {
  type    = bool
  default = true
}

variable "ingress" {
  type = object({
    alertmanager            = optional(bool, true)
    catalogue               = optional(bool, true)
    grafana                 = optional(bool, true)
    loki                    = optional(bool, true)
    mimir                   = optional(bool, true)
    opentelemetry_collector = optional(bool, true)
    tempo                   = optional(bool, false)
  })
  default = {}
}

variable "external_ca" {
  type    = bool
  default = false
}

locals {
  # Output below for the solution test to connect jubilant to.
  model_name = "cos"

  ca_model_name = "${local.model_name}-ca"

  external_certificates_offer_url = var.external_ca ? "admin/${local.ca_model_name}.self-signed-certificates-certificates" : null
  external_ca_cert_offer_url      = var.external_ca ? "admin/${local.ca_model_name}.self-signed-certificates-send-ca-cert" : null
}

resource "juju_model" "ca" {
  count = var.external_ca ? 1 : 0

  name   = local.ca_model_name
  config = { automatically-retry-hooks = "true" }
}

module "ssc" {
  source = "git::https://github.com/canonical/self-signed-certificates-operator//terraform"
  count  = var.external_ca ? 1 : 0

  model_uuid = juju_model.ca[0].uuid

  offered_endpoints = ["certificates", "send-ca-cert"]
}

# Creates its own model rather than depending on one created here, since a
# model UUID known only after apply can't drive this module's internal
# create-vs-lookup-by-UUID logic at plan time.
module "cos" {
  source = "../../../../terraform/cos"
  model  = { name = local.model_name, config = { automatically-retry-hooks = "true" } }

  depends_on = [module.ssc]

  internal_tls                    = var.internal_tls
  ingress                         = var.ingress
  external_certificates_offer_url = local.external_certificates_offer_url
  external_ca_cert_offer_url      = local.external_ca_cert_offer_url

  # Exercise lightweight COS with an explicitly deployed in-cluster test provider.
  monolithic = true
  s3_provider = {
    app_name          = module.seaweedfs.app_name
    relation_endpoint = module.seaweedfs.endpoints.s3_credentials
  }

  # Use one unit per application in this smoke test; Grafana uses its local database.
  alertmanager            = { units = 1 }
  grafana                 = { units = 1, storage_directives = { database = "1G" } }
  loki_coordinator        = { units = 1 }
  mimir_coordinator       = { units = 1 }
  opentelemetry_collector = { units = 1, storage_directives = { persisted = "1G" } }
  tempo_coordinator       = { units = 1 }
  traefik                 = { units = 1 }

  # Tests usually run on a single host, so the HA charms won't schedule
  anti_affinity = false
}

module "seaweedfs" {
  source     = "git::https://github.com/sed-i/seaweedfs-k8s-operator//terraform"
  channel    = "latest/edge"
  model_uuid = module.cos.model_uuid
}
