terraform {
  required_version = ">= 1.5"
  required_providers {
    juju = {
      source  = "juju/juju"
      version = ">= 1.0"
    }
  }
}

variable "model" {
  type = string
}

data "juju_model" "model" {
  name  = var.model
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

module "cos" {
  source       = "git::https://github.com/canonical/observability-stack//terraform/cos"
  model        = { uuid = data.juju_model.model.uuid }
  risk         = "edge"
  internal_tls = false

  s3_connection = {
    endpoint   = var.s3_endpoint
    access_key = var.s3_access_key
    secret_key = var.s3_secret_key
  }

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

