locals {
  loki_workers = {
    for role, worker in {
      all = {
        units              = 1
        config             = var.loki_worker.all_config
        storage_directives = var.loki_worker.all_storage_directives
      }
      backend = {
        units              = var.loki_worker.backend_units
        config             = var.loki_worker.backend_config
        storage_directives = var.loki_worker.backend_storage_directives
      }
      read = {
        units              = var.loki_worker.read_units
        config             = var.loki_worker.read_config
        storage_directives = var.loki_worker.read_storage_directives
      }
      write = {
        units              = var.loki_worker.write_units
        config             = var.loki_worker.write_config
        storage_directives = var.loki_worker.write_storage_directives
      }
    } : role => merge(worker, { constraints = var.loki_worker.constraints }) if var.monolithic ? role == "all" : role != "all"
  }

  mimir_workers = {
    for role, worker in {
      all = {
        units              = 1
        config             = var.mimir_worker.all_config
        storage_directives = var.mimir_worker.all_storage_directives
      }
      backend = {
        units              = var.mimir_worker.backend_units
        config             = var.mimir_worker.backend_config
        storage_directives = var.mimir_worker.backend_storage_directives
      }
      read = {
        units              = var.mimir_worker.read_units
        config             = var.mimir_worker.read_config
        storage_directives = var.mimir_worker.read_storage_directives
      }
      write = {
        units              = var.mimir_worker.write_units
        config             = var.mimir_worker.write_config
        storage_directives = var.mimir_worker.write_storage_directives
      }
    } : role => merge(worker, { constraints = var.mimir_worker.constraints }) if var.monolithic ? role == "all" : role != "all"
  }

  tempo_workers = {
    for role, worker in {
      all = {
        units              = 1
        config             = var.tempo_worker.all_config
        storage_directives = var.tempo_worker.all_storage_directives
      }
      compactor = {
        units              = var.tempo_worker.compactor_units
        config             = var.tempo_worker.compactor_config
        storage_directives = var.tempo_worker.compactor_worker_storage_directives
      }
      distributor = {
        units              = var.tempo_worker.distributor_units
        config             = var.tempo_worker.distributor_config
        storage_directives = var.tempo_worker.distributor_worker_storage_directives
      }
      ingester = {
        units              = var.tempo_worker.ingester_units
        config             = var.tempo_worker.ingester_config
        storage_directives = var.tempo_worker.ingester_worker_storage_directives
      }
      "metrics-generator" = {
        units              = var.tempo_worker.metrics_generator_units
        config             = var.tempo_worker.metrics_generator_config
        storage_directives = var.tempo_worker.metrics_generator_worker_storage_directives
      }
      querier = {
        units              = var.tempo_worker.querier_units
        config             = var.tempo_worker.querier_config
        storage_directives = var.tempo_worker.querier_worker_storage_directives
      }
      "query-frontend" = {
        units              = var.tempo_worker.query_frontend_units
        config             = var.tempo_worker.query_frontend_config
        storage_directives = var.tempo_worker.query_frontend_worker_storage_directives
      }
    } : role => merge(worker, { constraints = var.tempo_worker.constraints }) if var.monolithic ? role == "all" : role != "all"
  }
}
