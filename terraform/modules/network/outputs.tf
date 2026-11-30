output "vcn_id" {
  value = oci_core_vcn.this.id
}

output "public_subnet_id" {
  value = oci_core_subnet.public.id
}

output "app_subnet_id" {
  value = oci_core_subnet.app.id
}

output "db_subnet_id" {
  value = oci_core_subnet.db.id
}

output "lb_nsg_id" {
  value = oci_core_network_security_group.lb.id
}

output "app_nsg_id" {
  value = oci_core_network_security_group.app.id
}

output "db_nsg_id" {
  value = oci_core_network_security_group.db.id
}

# Test surface: attributes the architecture tests assert on.
output "test_surface" {
  value = {
    app_subnet_prohibits_public_ip    = oci_core_subnet.app.prohibit_public_ip_on_vnic
    db_subnet_prohibits_public_ip     = oci_core_subnet.db.prohibit_public_ip_on_vnic
    public_subnet_prohibits_public_ip = oci_core_subnet.public.prohibit_public_ip_on_vnic
    db_ingress_source_type            = oci_core_network_security_group_security_rule.db_in_from_app.source_type
    db_ingress_min_port               = oci_core_network_security_group_security_rule.db_in_from_app.tcp_options[0].destination_port_range[0].min
    app_ingress_source_type           = oci_core_network_security_group_security_rule.app_in_from_lb.source_type
    app_ingress_min_port              = oci_core_network_security_group_security_rule.app_in_from_lb.tcp_options[0].destination_port_range[0].min
  }
}
