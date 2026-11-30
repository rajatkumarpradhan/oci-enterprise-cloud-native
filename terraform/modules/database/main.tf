# Database module: Autonomous Transaction Processing database with a PRIVATE
# endpoint in the database subnet and APEX/ORDS available over that private
# endpoint. No public access: whitelisted_ips is intentionally unset.

resource "oci_database_autonomous_database" "atp" {
  compartment_id = var.compartment_id
  db_name        = var.db_name
  display_name   = "${var.name_prefix}-atp"
  admin_password = var.db_admin_password

  db_workload              = "TP"
  is_free_tier             = true
  cpu_core_count           = var.cpu_core_count
  data_storage_size_in_tbs = var.data_storage_size_in_tbs
  db_version               = "19c"
  license_model            = "LICENSE_INCLUDED"

  # Private endpoint only: reachable from the VCN, never from the internet.
  subnet_id                   = var.db_subnet_id
  nsg_ids                     = [var.db_nsg_id]
  private_endpoint_label      = "atp"
  is_mtls_connection_required = true

  is_auto_scaling_enabled = false
  # APEX and ORDS are provisioned with the database by default on private
  # endpoints; the APEX admin console is reached through the private LB path.
}
