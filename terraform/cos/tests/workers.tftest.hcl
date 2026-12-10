mock_provider "juju" {}

variables {
  s3_connection = {
    endpoint   = "https://s3.example.com"
    access_key = "mock"
    secret_key = "mock"
  }
  anti_affinity           = false
  postgresql_offer_url    = "admin/postgresql.database"
  opentelemetry_collector = { storage_directives = { "foo" = "1G" } }

  loki_worker = {
    constraints              = "arch=amd64 mem=1G"
    write_units              = 2
    write_config             = { "log-level" = "debug" }
    write_storage_directives = { "foo" = "2G" }
  }
  mimir_worker = {
    constraints                = "arch=amd64 mem=2G"
    backend_units              = 4
    backend_config             = { "log-level" = "debug" }
    backend_storage_directives = { "foo" = "4G" }
    write_storage_directives   = { "foo" = "1G" }
  }
  tempo_worker = {
    constraints                              = "arch=amd64 mem=3G"
    query_frontend_units                     = 5
    query_frontend_config                    = { "log-level" = "debug" }
    query_frontend_worker_storage_directives = { "foo" = "5G" }
    ingester_worker_storage_directives       = { "foo" = "1G" }
  }
}

run "distributed_workers_by_default" {
  command = plan

  assert {
    condition = alltrue([
      [for key, app in module.loki.app_names : app if !contains(["loki_coordinator", "loki_s3_integrator"], key)] == ["loki-backend", "loki-read", "loki-write"],
      [for key, app in module.mimir.app_names : app if !contains(["mimir_coordinator", "mimir_s3_integrator"], key)] == ["mimir-backend", "mimir-read", "mimir-write"],
      [for key, app in module.tempo.app_names : app if !contains(["tempo_coordinator", "tempo_s3_integrator"], key)] == ["tempo-compactor", "tempo-distributor", "tempo-ingester", "tempo-metrics-generator", "tempo-querier", "tempo-query-frontend"],
    ])
    error_message = "Expected all existing distributed worker applications with their original names."
  }

  assert {
    condition = alltrue([
      local.loki_workers.write == {
        units              = var.loki_worker.write_units
        constraints        = var.loki_worker.constraints
        config             = var.loki_worker.write_config
        storage_directives = var.loki_worker.write_storage_directives
      },
      local.mimir_workers.backend == {
        units              = var.mimir_worker.backend_units
        constraints        = var.mimir_worker.constraints
        config             = var.mimir_worker.backend_config
        storage_directives = var.mimir_worker.backend_storage_directives
      },
      local.tempo_workers["query-frontend"] == {
        units              = var.tempo_worker.query_frontend_units
        constraints        = var.tempo_worker.constraints
        config             = var.tempo_worker.query_frontend_config
        storage_directives = var.tempo_worker.query_frontend_worker_storage_directives
      },
      local.tempo_workers["metrics-generator"].units == 3,
    ])
    error_message = "Expected distributed workers to retain their role-specific settings and defaults."
  }
}

run "monolithic_workers" {
  command = plan

  variables {
    monolithic = true
    loki_worker = {
      constraints            = "arch=amd64 mem=1G"
      all_config             = { "log-level" = "debug" }
      all_storage_directives = { "foo" = "1G" }
    }
    mimir_worker = {
      constraints            = "arch=amd64 mem=2G"
      all_config             = { "log-level" = "debug" }
      all_storage_directives = { "foo" = "1G" }
    }
    tempo_worker = {
      constraints            = "arch=amd64 mem=3G"
      all_config             = { "log-level" = "debug" }
      all_storage_directives = { "foo" = "1G" }
    }
  }

  assert {
    condition = alltrue([
      [for key, app in module.loki.app_names : app if !contains(["loki_coordinator", "loki_s3_integrator"], key)] == ["loki-all"],
      [for key, app in module.mimir.app_names : app if !contains(["mimir_coordinator", "mimir_s3_integrator"], key)] == ["mimir-all"],
      [for key, app in module.tempo.app_names : app if !contains(["tempo_coordinator", "tempo_s3_integrator"], key)] == ["tempo-all"],
    ])
    error_message = "Expected only the all-role worker application for each component."
  }

  assert {
    condition = alltrue([
      local.loki_workers == { all = {
        units              = 1
        constraints        = var.loki_worker.constraints
        config             = var.loki_worker.all_config
        storage_directives = var.loki_worker.all_storage_directives
      } },
      local.mimir_workers == { all = {
        units              = 1
        constraints        = var.mimir_worker.constraints
        config             = var.mimir_worker.all_config
        storage_directives = var.mimir_worker.all_storage_directives
      } },
      local.tempo_workers == { all = {
        units              = 1
        constraints        = var.tempo_worker.constraints
        config             = var.tempo_worker.all_config
        storage_directives = var.tempo_worker.all_storage_directives
      } },
    ])
    error_message = "Expected a single all-role unit with shared constraints, all_config, and all_storage_directives, and no distributed settings, for each component."
  }
}

run "warns_when_all_settings_used_in_distributed_mode" {
  command = plan

  variables {
    loki_worker = {
      all_config               = { "log-level" = "debug" }
      all_storage_directives   = { "foo" = "1G" }
      write_storage_directives = { "foo" = "1G" }
    }
    mimir_worker = {
      all_config                 = { "log-level" = "debug" }
      all_storage_directives     = { "foo" = "1G" }
      backend_storage_directives = { "foo" = "1G" }
      write_storage_directives   = { "foo" = "1G" }
    }
    tempo_worker = {
      all_config                         = { "log-level" = "debug" }
      all_storage_directives             = { "foo" = "1G" }
      ingester_worker_storage_directives = { "foo" = "1G" }
    }
  }

  expect_failures = [
    check.loki_worker_all_settings_require_monolithic,
    check.mimir_worker_all_settings_require_monolithic,
    check.tempo_worker_all_settings_require_monolithic,
  ]
}
