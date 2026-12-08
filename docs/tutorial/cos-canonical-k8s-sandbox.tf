terraform {
  required_version = ">= 1.11"
  required_providers {
    juju = {
      source  = "juju/juju"
      version = ">= 1.4.0"
    }
  }
}

variable "model" {
  type = string
}

variable "s3_integrator" {
  type = object({
    endpoint   = string
    access_key = string
    secret_key = string
    buckets = optional(object({
      loki  = optional(string)
      mimir = optional(string)
      tempo = optional(string)
    }))
  })
  sensitive = true
}

data "juju_model" "cos" {
  name  = var.model
  owner = "admin"
}

module "cos" {
  source        = "git::https://github.com/canonical/observability-stack//terraform/cos?ref=main"
  model         = { uuid = data.juju_model.cos.uuid }
  risk          = "edge"
  internal_tls  = true
  s3_integrator = var.s3_integrator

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
