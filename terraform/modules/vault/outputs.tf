output "vault_id" {
  value = oci_kms_vault.this.id
}

output "key_id" {
  value = oci_kms_key.app.id
}

output "db_admin_secret_id" {
  value = oci_vault_secret.db_admin.id
}

output "test_surface" {
  value = {
    secret_vault_id = oci_vault_secret.db_admin.vault_id
    vault_id        = oci_kms_vault.this.id
  }
}
