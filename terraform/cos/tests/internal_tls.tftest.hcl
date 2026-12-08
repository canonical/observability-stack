mock_provider "juju" {}

variables {
  s3_connection           = { endpoint = "https://s3.example.com", access_key = "foo", secret_key = "foo" }
  postgresql_offer_url    = "admin/postgresql.database"
  grafana                 = { storage_directives = { "foo" = "1G" } }
  loki_worker             = { write_storage_directives = { "foo" = "1G" } }
  mimir_worker            = { write_storage_directives = { "foo" = "1G" }, backend_storage_directives = { "foo" = "1G" } }
  tempo_worker            = { ingester_worker_storage_directives = { "foo" = "1G" } }
  opentelemetry_collector = { storage_directives = { "foo" = "1G" } }
}

# --- default: internal_tls enabled ---

run "internal_tls_enabled" {
  command = plan

  assert {
    condition     = length(module.ssc) == 1
    error_message = "Expected ssc module when internal_tls is enabled"
  }

  assert {
    condition     = length(juju_integration.internal_certificates) == 7
    error_message = "Unexpected internal_certificates integrations when internal_tls is enabled"
  }

  assert {
    condition     = length(juju_integration.traefik_receive_ca_certificate) == 1
    error_message = "Unexpected traefik_receive_ca_certificate integrations when internal_tls is enabled"
  }
}

# --- internal_tls disabled: no ingress via traefik ---

run "internal_tls_disabled" {
  command = plan

  variables { internal_tls = false }

  assert {
    condition     = length(module.ssc) == 0
    error_message = "Expected no self-signed-certificates module when internal_tls is disabled"
  }

  assert {
    condition     = length(juju_integration.internal_certificates) == 0
    error_message = "Unexpected internal_certificates integrations when internal_tls is disabled"
  }

  assert {
    condition     = length(juju_integration.traefik_receive_ca_certificate) == 0
    error_message = "Unexpected traefik_receive_ca_certificate integrations when internal_tls is disabled"
  }
}
