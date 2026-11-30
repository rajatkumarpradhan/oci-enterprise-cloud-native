output "compartment_id" {
  value = oci_identity_compartment.app.id
}

output "app_admins_group_name" {
  value = oci_identity_group.app_admins.name
}

output "test_surface" {
  value = {
    statements = oci_identity_policy.app.statements
  }
}
