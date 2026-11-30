output "autonomous_database_id" {
  value = oci_database_autonomous_database.atp.id
}

output "private_endpoint_ip" {
  value = oci_database_autonomous_database.atp.private_endpoint_ip
}

output "connection_strings" {
  value     = oci_database_autonomous_database.atp.connection_strings
  sensitive = true
}

output "apex_console_hint" {
  value = "https://${oci_database_autonomous_database.atp.private_endpoint}/ords/apex_admin (private endpoint, via VPN/bastion only)"
}

output "test_surface" {
  value = {
    whitelisted_ips      = oci_database_autonomous_database.atp.whitelisted_ips
    mtls_required        = oci_database_autonomous_database.atp.is_mtls_connection_required
    workload             = oci_database_autonomous_database.atp.db_workload
    nsg_count            = length(oci_database_autonomous_database.atp.nsg_ids)
    subnet_id            = oci_database_autonomous_database.atp.subnet_id
    is_free_tier         = oci_database_autonomous_database.atp.is_free_tier
    private_endpoint_set = oci_database_autonomous_database.atp.private_endpoint_label != ""
  }
}
