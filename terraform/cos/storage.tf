locals {
  manage_s3_integrators = nonsensitive(var.s3_integrator != null)
  # The child modules use endpoint presence to decide resource counts. The
  # endpoint is not a credential, but inherits sensitivity from the input object.
  s3_endpoint   = local.manage_s3_integrators ? nonsensitive(var.s3_integrator.endpoint) : null
  s3_access_key = try(var.s3_integrator.access_key, null)
  s3_secret_key = try(var.s3_integrator.secret_key, null)
  s3_buckets    = try(var.s3_integrator.buckets, null)

  s3_coordinators = {
    loki  = { name = module.loki.app_names.loki_coordinator, endpoint = module.loki.requires.s3 }
    mimir = { name = module.mimir.app_names.mimir_coordinator, endpoint = module.mimir.requires.s3 }
    tempo = { name = module.tempo.app_names.tempo_coordinator, endpoint = module.tempo.requires.s3 }
  }
}

resource "juju_integration" "external_s3" {
  for_each   = var.s3_provider == null ? {} : local.s3_coordinators
  model_uuid = local.model_uuid

  application {
    name      = var.s3_provider.app_name
    offer_url = var.s3_provider.offer_url
    endpoint  = var.s3_provider.relation_endpoint
  }

  application {
    name     = each.value.name
    endpoint = each.value.endpoint
  }
}
