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
  type    = string
  default = null
}

data "juju_model" "model" {
  count = var.model == null ? 0 : 1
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
  source       = "../../../../terraform/cos"
  model        = var.model == null ? {} : { uuid = data.juju_model.model[0].uuid }
  risk         = "edge"
  internal_tls = true

  s3_integrator = {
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
