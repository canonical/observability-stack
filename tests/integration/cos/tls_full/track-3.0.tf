terraform {
  required_version = ">= 1.5"
  required_providers {
    juju = {
      source  = "juju/juju"
      version = ">= 1.0"
    }
  }
}

variable "cos_model" {
  type = string
}

variable "ca_model" {
  type = string
}

data "juju_model" "ca-model" {
  name  = var.ca_model
  owner = "admin"
}

data "juju_model" "cos-model" {
  name  = var.cos_model
  owner = "admin"
}

variable "s3_endpoint" {
  type = string
}

variable "s3_secret_key" {
  type = string
}

variable "s3_access_key" {
  type = string
}

module "ssc" {
  source     = "git::https://github.com/canonical/self-signed-certificates-operator//terraform"
  model_uuid = data.juju_model.ca-model.uuid

  offered_endpoints = ["certificates", "send-ca-cert"]
}

module "cos" {
  source     = "git::https://github.com/canonical/observability-stack//terraform/cos?ref=track/3.0"
  depends_on = [module.ssc] # Ensure the CA model's offers exist before COS consumes them.

  model                           = { uuid = data.juju_model.cos-model.uuid }
  risk                            = var.risk
  internal_tls                    = true
  external_certificates_offer_url = "admin/${var.ca_model}.self-signed-certificates-certificates"
  external_ca_cert_offer_url      = "admin/${var.ca_model}.self-signed-certificates-send-ca-cert"

  s3_endpoint   = var.s3_endpoint
  s3_secret_key = var.s3_secret_key
  s3_access_key = var.s3_access_key

  alertmanager            = { units = 1 }
  grafana                 = { units = 1 }
  loki_coordinator        = { units = 1 }
  loki_worker             = { backend_units = 1, read_units = 1, write_units = 1 }
  mimir_coordinator       = { units = 1 }
  mimir_worker            = { backend_units = 1, read_units = 1, write_units = 1 }
  opentelemetry_collector = { units = 1 }
  tempo_coordinator       = { units = 1 }
  tempo_worker            = { compactor_units = 1, distributor_units = 1, ingester_units = 1, metrics_generator_units = 1, querier_units = 1, query_frontend_units = 1 }
  traefik                 = { units = 1 }
}

# This is used by ../risk_upgrades
variable "risk" {
  type    = string
  default = "stable"
}
