# Vault module: OCI Vault (KMS) with a customer-managed key and the database
# admin password stored as a secret the app tier reads at runtime.

resource "oci_kms_vault" "this" {
  compartment_id = var.compartment_id
  display_name   = "${var.name_prefix}-vault"
  vault_type     = "DEFAULT"
}

resource "oci_kms_key" "app" {
  compartment_id      = var.compartment_id
  display_name        = "${var.name_prefix}-key"
  management_endpoint = oci_kms_vault.this.management_endpoint

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  protection_mode = "SOFTWARE"
}

resource "oci_vault_secret" "db_admin" {
  compartment_id = var.compartment_id
  vault_id       = oci_kms_vault.this.id
  key_id         = oci_kms_key.app.id
  secret_name    = "${var.name_prefix}-db-admin-password"
  description    = "ADMIN password for the Autonomous Database."

  secret_content {
    content_type = "BASE64"
    content      = base64encode(var.db_admin_password)
  }
}
