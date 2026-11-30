output "backup_policy_id" {
  value = oci_core_volume_backup_policy.daily.id
}

output "test_surface" {
  value = {
    schedule_count = length(oci_core_volume_backup_policy.daily.schedules)
    schedule_types = sort([for s in oci_core_volume_backup_policy.daily.schedules : s.backup_type])
  }
}
