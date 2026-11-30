# Backup / DR module: a gold-tier-style volume backup policy for boot and
# block volumes. Autonomous Database backups are managed by OCI with a
# retention window set on the database resource; cross-region DR is a
# documented runbook step (see docs/dr-runbook.md), not a live resource here.

resource "oci_core_volume_backup_policy" "daily" {
  compartment_id = var.compartment_id
  display_name   = "${var.name_prefix}-daily-backups"

  schedules {
    backup_type       = "INCREMENTAL"
    period            = "ONE_DAY"
    retention_seconds = 604800 # 7 days
    time_zone         = "REGIONAL_DATA_CENTER_TIME"
  }

  schedules {
    backup_type       = "FULL"
    period            = "ONE_WEEK"
    retention_seconds = 2592000 # 30 days
    time_zone         = "REGIONAL_DATA_CENTER_TIME"
  }
}
