# IAM module: application compartment, least-privilege groups and policies,
# and a dynamic group for the application instances.

resource "oci_identity_compartment" "app" {
  compartment_id = var.tenancy_ocid
  name           = var.compartment_name
  description    = "Compartment for the ${var.name_prefix} enterprise application stack."
  enable_delete  = false
}

resource "oci_identity_dynamic_group" "app_instances" {
  compartment_id = var.tenancy_ocid
  name           = "${var.name_prefix}-app-instances"
  description    = "Application compute instances in the ${oci_identity_compartment.app.name} compartment."
  matching_rule  = "ALL {instance.compartment.id = '${oci_identity_compartment.app.id}'}"
}

resource "oci_identity_group" "app_admins" {
  compartment_id = var.tenancy_ocid
  name           = "${var.name_prefix}-app-admins"
  description    = "Operators of the ${var.name_prefix} stack."
}

resource "oci_identity_policy" "app" {
  compartment_id = var.tenancy_ocid
  name           = "${var.name_prefix}-app-policy"
  description    = "Least-privilege policy for the ${var.name_prefix} stack."

  statements = [
    # Instances read their own secrets and write their own logs/metrics.
    "Allow dynamic-group ${oci_identity_dynamic_group.app_instances.name} to read secret-bundles in compartment ${oci_identity_compartment.app.name}",
    "Allow dynamic-group ${oci_identity_dynamic_group.app_instances.name} to use log-content in compartment ${oci_identity_compartment.app.name}",
    "Allow dynamic-group ${oci_identity_dynamic_group.app_instances.name} to use metrics in compartment ${oci_identity_compartment.app.name}",
    # Operators manage the stack inside its compartment only.
    "Allow group ${oci_identity_group.app_admins.name} to manage all-resources in compartment ${oci_identity_compartment.app.name}",
  ]
}
