Feature: Trace collection
  The traces backend ingests the charm traces emitted by every component that
  is instrumented.

  Background:
    Given the solution has been deployed
    And the model is healthy

  Scenario Outline: Tempo collects traces from a component
    Then Tempo has traces from the "<application>" application

    Examples:
      | application |
      | grafana     |
      | tempo       |

    # FIXME: With an external CA, these can't trust Traefik's certificate, so their charm traces
    # never arrive. See https://github.com/canonical/observability-stack/issues/621
    @xfail_with_external_ca
    Examples:
      | application |
      | loki        |
      | mimir       |
