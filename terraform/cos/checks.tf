# -------------- # Storage directives for storage-intensive components --------------

check "grafana_storage_directives" {
  assert {
    condition     = local.grafana_db_enabled || length(var.grafana.storage_directives) > 0
    error_message = "grafana.storage_directives ${local.storage_directives_warning}"
  }
}

check "loki_worker_write_storage_directives" {
  assert {
    condition     = var.monolithic ? length(var.loki_worker.all_storage_directives) > 0 : length(var.loki_worker.write_storage_directives) > 0
    error_message = "${var.monolithic ? "loki_worker.all_storage_directives" : "loki_worker.write_storage_directives"} ${local.storage_directives_warning}"
  }
}

check "mimir_worker_write_storage_directives" {
  assert {
    condition     = var.monolithic ? length(var.mimir_worker.all_storage_directives) > 0 : length(var.mimir_worker.write_storage_directives) > 0
    error_message = "${var.monolithic ? "mimir_worker.all_storage_directives" : "mimir_worker.write_storage_directives"} ${local.storage_directives_warning}"
  }
}

check "mimir_worker_backend_storage_directives" {
  assert {
    # The monolithic all-role worker is covered by the write storage check above.
    condition     = var.monolithic || length(var.mimir_worker.backend_storage_directives) > 0
    error_message = "mimir_worker.backend_storage_directives ${local.storage_directives_warning}"
  }
}

check "tempo_worker_ingester_storage_directives" {
  assert {
    condition     = var.monolithic ? length(var.tempo_worker.all_storage_directives) > 0 : length(var.tempo_worker.ingester_worker_storage_directives) > 0
    error_message = "${var.monolithic ? "tempo_worker.all_storage_directives" : "tempo_worker.ingester_worker_storage_directives"} ${local.storage_directives_warning}"
  }
}

# -------------- # Monolithic worker settings --------------

check "loki_worker_all_settings_require_monolithic" {
  assert {
    condition     = var.monolithic || (length(var.loki_worker.all_config) == 0 && length(var.loki_worker.all_storage_directives) == 0)
    error_message = "loki_worker.all_config and loki_worker.all_storage_directives apply only when monolithic is true; they are ignored for distributed workers."
  }
}

check "mimir_worker_all_settings_require_monolithic" {
  assert {
    condition     = var.monolithic || (length(var.mimir_worker.all_config) == 0 && length(var.mimir_worker.all_storage_directives) == 0)
    error_message = "mimir_worker.all_config and mimir_worker.all_storage_directives apply only when monolithic is true; they are ignored for distributed workers."
  }
}

check "tempo_worker_all_settings_require_monolithic" {
  assert {
    condition     = var.monolithic || (length(var.tempo_worker.all_config) == 0 && length(var.tempo_worker.all_storage_directives) == 0)
    error_message = "tempo_worker.all_config and tempo_worker.all_storage_directives apply only when monolithic is true; they are ignored for distributed workers."
  }
}
