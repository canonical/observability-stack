Feature: Log collection
  The logs backend ingests logs from every component that ships them.

  Background:
    Given the solution has been deployed
    And the model is healthy

  Scenario Outline: Loki collects logs forwarded by OpenTelemetry Collector
    Then Loki has logs from the "<application>" application

    Examples:
      | application  |
      | alertmanager |
      | grafana      |
      | otelcol      |

    # FIXME: With an external CA, these can't trust Traefik's certificate, so their logs never
    # arrive. See https://github.com/canonical/observability-stack/issues/621
    @xfail_with_external_ca
    Examples:
      | application |
      | loki        |
      | mimir       |
      | tempo       |
