mock_provider "juju" {}

variables {
  s3_connection        = { endpoint = "https://s3.example.com", access_key = "foo", secret_key = "foo" }
  postgresql_offer_url = "admin/postgresql.database"
}

run "warns_when_grafana_storage_directives_unset_and_database_disabled" {
  command = plan

  variables {
    # No database integration (units = 1, no offer), so storage must be set.
    postgresql_offer_url    = null
    grafana                 = { units = 1 }
    loki_worker             = { write_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { write_storage_directives = { "foo" = "1G" }, backend_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }

  expect_failures = [
    check.grafana_storage_directives,
  ]
}

run "no_warning_when_grafana_storage_unset_but_database_enabled" {
  command = plan

  variables {
    # Database integration enabled (offer set), so Grafana storage is not needed.
    loki_worker             = { write_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { write_storage_directives = { "foo" = "1G" }, backend_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }
}

run "warns_when_loki_worker_write_storage_directives_unset" {
  command = plan

  variables {
    grafana                 = { storage_directives = { "foo" = "1G" } }
    mimir_worker            = { write_storage_directives = { "foo" = "1G" }, backend_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }

  expect_failures = [
    check.loki_worker_write_storage_directives,
  ]
}

run "warns_when_mimir_worker_write_storage_directives_unset" {
  command = plan

  variables {
    grafana                 = { storage_directives = { "foo" = "1G" } }
    loki_worker             = { write_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { backend_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }

  expect_failures = [
    check.mimir_worker_write_storage_directives,
  ]
}

run "warns_when_mimir_worker_backend_storage_directives_unset" {
  command = plan

  variables {
    grafana                 = { storage_directives = { "foo" = "1G" } }
    loki_worker             = { write_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { write_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }

  expect_failures = [
    check.mimir_worker_backend_storage_directives,
  ]
}

run "warns_when_tempo_worker_ingester_storage_directives_unset" {
  command = plan

  variables {
    grafana                 = { storage_directives = { "foo" = "1G" } }
    loki_worker             = { write_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { write_storage_directives = { "foo" = "1G" }, backend_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }

  expect_failures = [
    check.tempo_worker_ingester_storage_directives,
  ]
}

run "warns_when_monolithic_all_storage_directives_unset" {
  command = plan

  variables {
    monolithic              = true
    grafana                 = { storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }

  expect_failures = [
    check.loki_worker_write_storage_directives,
    check.mimir_worker_write_storage_directives,
    check.tempo_worker_ingester_storage_directives,
  ]
}

run "no_warning_when_monolithic_all_storage_directives_set" {
  command = plan

  variables {
    monolithic              = true
    grafana                 = { storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
    loki_worker             = { all_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { all_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { all_storage_directives = { "foo" = "1G" } }
  }
}

run "no_warning_when_all_storage_directives_set" {
  command = plan

  variables {
    grafana                 = { storage_directives = { "foo" = "1G" } }
    loki_worker             = { write_storage_directives = { "foo" = "1G" } }
    mimir_worker            = { write_storage_directives = { "foo" = "1G" }, backend_storage_directives = { "foo" = "1G" } }
    tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
    opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
  }
}
