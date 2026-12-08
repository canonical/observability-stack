mock_provider "juju" {}

variables {
  grafana                 = { units = 1, storage_directives = { data = "1G" } }
  loki_worker             = { write_storage_directives = { data = "1G" } }
  mimir_worker            = { write_storage_directives = { data = "1G" }, backend_storage_directives = { data = "1G" } }
  tempo_worker            = { ingester_worker_storage_directives = { data = "1G" } }
  opentelemetry_collector = { storage_directives = { data = "1G" } }
}

run "managed_s3" {
  command = plan

  variables {
    s3_integrator = {
      endpoint   = "https://s3.example.com"
      access_key = "access-key"
      secret_key = "secret-key"
      buckets    = { loki = "another-loki-bucket" }
    }
  }

  assert {
    condition = (
      module.loki.app_names.loki_s3_integrator == "loki-s3-integrator" &&
      module.mimir.app_names.mimir_s3_integrator == "mimir-s3-integrator" &&
      module.tempo.app_names.tempo_s3_integrator == "tempo-s3-integrator" &&
      length(juju_integration.external_s3) == 0
    )
    error_message = "COS should deploy only the three component-managed S3 integrators."
  }

  assert {
    condition = (
      var.s3_integrator.buckets.loki == "another-loki-bucket" &&
      var.s3_integrator.buckets.mimir == "mimir" &&
      var.s3_integrator.buckets.tempo == "tempo"
    )
    error_message = "A bucket override should not change the other component defaults."
  }
}

run "s3_application" {
  command = plan

  variables {
    s3_provider = { app_name = "storage", relation_endpoint = "s3-credentials" }
  }

  assert {
    condition = (
      !contains(keys(module.loki.app_names), "loki_s3_integrator") &&
      !contains(keys(module.mimir.app_names), "mimir_s3_integrator") &&
      !contains(keys(module.tempo.app_names), "tempo_s3_integrator") &&
      length(data.juju_charm.s3_integrator_info) == 0
    )
    error_message = "An external S3 provider should not deploy or look up the S3 integrator."
  }

  assert {
    condition = alltrue([
      for component, relation in juju_integration.external_s3 :
      toset([for app in relation.application : "${app.name}:${app.endpoint}"]) == toset(["${component}:s3", "storage:s3-credentials"])
    ]) && length(juju_integration.external_s3) == 3
    error_message = "Each coordinator's s3 endpoint should relate to the external application's s3-credentials endpoint."
  }
}

run "s3_offer" {
  command = plan

  variables {
    s3_provider = { offer_url = "admin/storage.s3" }
  }

  assert {
    condition = alltrue([
      for relation in values(juju_integration.external_s3) :
      contains([for app in relation.application : app.offer_url], "admin/storage.s3")
    ]) && length(juju_integration.external_s3) == 3
    error_message = "Every coordinator should integrate with the same S3 offer."
  }
}

run "s3_offer_with_endpoint" {
  command = plan

  variables {
    s3_provider = { offer_url = "admin/storage.s3", relation_endpoint = "s3-credentials" }
  }

  assert {
    condition = alltrue([
      for relation in values(juju_integration.external_s3) :
      toset([for app in relation.application : app.endpoint]) == toset(["s3", "s3-credentials"])
    ]) && length(juju_integration.external_s3) == 3
    error_message = "An explicit offer endpoint should be passed to each integration."
  }
}

run "no_s3_source" {
  command         = plan
  expect_failures = [var.s3_integrator]
}

run "both_s3_sources" {
  command         = plan
  expect_failures = [var.s3_integrator]

  variables {
    s3_integrator = { endpoint = "https://s3.example.com", access_key = "access-key", secret_key = "secret-key" }
    s3_provider   = { app_name = "storage" }
  }
}

run "ambiguous_s3_provider" {
  command         = plan
  expect_failures = [var.s3_provider]

  variables {
    s3_provider = { app_name = "storage", offer_url = "admin/storage.s3" }
  }
}

run "shared_bucket" {
  command         = plan
  expect_failures = [var.s3_integrator]

  variables {
    s3_integrator = {
      endpoint   = "https://s3.example.com"
      access_key = "access-key"
      secret_key = "secret-key"
      buckets    = { loki = "mimir" }
    }
  }
}
