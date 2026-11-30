# Monitoring module: notification topic + subscription, an alarm on instance
# pool health, and a log group with a custom application log.

resource "oci_ons_notification_topic" "alarms" {
  compartment_id = var.compartment_id
  name           = "${var.name_prefix}-alarms"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_id
  topic_id       = oci_ons_notification_topic.alarms.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "unhealthy_backends" {
  compartment_id        = var.compartment_id
  display_name          = "${var.name_prefix}-unhealthy-backends"
  metric_compartment_id = var.compartment_id
  namespace             = "oci_lbaas"
  query                 = "UnHealthyBackendServers[1m].mean() > 0"
  severity              = "CRITICAL"
  body                  = "One or more application backends failed their health check."
  destinations          = [oci_ons_notification_topic.alarms.id]
  is_enabled            = true

  pending_duration             = "PT5M"
  message_format               = "RAW"
  repeat_notification_duration = "PT2H"
}

resource "oci_logging_log_group" "app" {
  compartment_id = var.compartment_id
  display_name   = "${var.name_prefix}-logs"
}

resource "oci_logging_log" "app" {
  log_group_id = oci_logging_log_group.app.id
  display_name = "${var.name_prefix}-app"
  log_type     = "CUSTOM"

  retention_duration = 30
}
