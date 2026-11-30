output "alarm_topic_id" {
  value = oci_ons_notification_topic.alarms.id
}

output "log_group_id" {
  value = oci_logging_log_group.app.id
}
