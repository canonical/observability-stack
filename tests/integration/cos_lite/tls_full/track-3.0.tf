terraform {
  required_version = ">= 1.5"
  required_providers {
    juju = {
      source  = "juju/juju"
      version = ">= 1.0"
    }
  }
}

variable "ca_model" {
  type = string
}

variable "cos_model" {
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

module "ssc" {
  source     = "git::https://github.com/canonical/self-signed-certificates-operator//terraform"
  model_uuid = data.juju_model.ca-model.uuid

  offered_endpoints = ["certificates", "send-ca-cert"]
}

module "cos-lite" {
  source     = "git::https://github.com/canonical/observability-stack//terraform/cos-lite?ref=track/3.0"
  depends_on = [module.ssc] # Ensure the CA model's offers exist before COS consumes them.

  model                           = { uuid = data.juju_model.cos-model.uuid }
  risk                            = var.risk
  internal_tls                    = true
  external_certificates_offer_url = "admin/${var.ca_model}.self-signed-certificates-certificates"
  external_ca_cert_offer_url      = "admin/${var.ca_model}.self-signed-certificates-send-ca-cert"
}

# This is used by ../risk_upgrades
variable "risk" {
  type    = string
  default = "stable"
}
