# -------------- # Replace triggers -------------- #

# -- Grafana -- #

# [application] Removed the litestream-image resource
#   Given a Juju bug, we need to trigger application replacement, otherwise the upgrade will fail
#   https://github.com/juju/juju/issues/21648
#   https://github.com/juju/juju/issues/22071
resource "terraform_data" "grafana_litestream_resource" {
  triggers_replace = contains(keys(data.juju_charm.grafana_info.resources), "litestream-image")
}

# [integration] Ingress interface changed
#   The ingress endpoint interface changes from traefik_route to ingress_per_app so we need to
#   trigger integration replacement, otherwise the upgrade will fail
#   https://github.com/canonical/observability-stack/issues/165
resource "terraform_data" "grafana_ingress_interface" {
  triggers_replace = lookup(data.juju_charm.grafana_info.requires, "ingress", "")
}

# -------------- # CharmHub API -------------- #

data "juju_charm" "alertmanager_info" {
  charm     = "alertmanager-k8s"
  channel   = local.channels.alertmanager
  base      = local.bases.o11y
  store_url = var.store_url
}

data "juju_charm" "catalogue_info" {
  charm     = "catalogue-k8s"
  channel   = local.channels.catalogue
  base      = local.bases.o11y
  store_url = var.store_url
}

data "juju_charm" "grafana_info" {
  charm     = "grafana-k8s"
  channel   = local.channels.grafana
  base      = local.bases.o11y
  store_url = var.store_url
}

data "juju_charm" "loki_info" {
  charm     = "loki-k8s"
  channel   = local.channels.loki
  base      = local.bases.o11y
  store_url = var.store_url
}

data "juju_charm" "otelcol_info" {
  charm     = "opentelemetry-collector-k8s"
  channel   = local.channels.otelcol
  base      = local.bases.o11y
  store_url = var.store_url
}

data "juju_charm" "prometheus_info" {
  charm     = "prometheus-k8s"
  channel   = local.channels.prometheus
  base      = local.bases.o11y
  store_url = var.store_url
}

data "juju_charm" "ssc_info" {
  charm     = "self-signed-certificates"
  channel   = local.channels.ssc
  base      = local.bases.ssc
  store_url = var.store_url
}

data "juju_charm" "traefik_info" {
  charm     = "traefik-k8s"
  channel   = local.channels.traefik
  base      = local.bases.traefik
  store_url = var.store_url
}

# -------------- # State migrations -------------- #
# There are currently none ...
