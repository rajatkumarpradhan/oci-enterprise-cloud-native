output "load_balancer_id" {
  value = oci_load_balancer_load_balancer.this.id
}

output "public_ip" {
  value = try([for ip in oci_load_balancer_load_balancer.this.ip_address_details : ip.ip_address if ip.is_public][0], "pending")
}

output "backend_set_name" {
  value = oci_load_balancer_backend_set.app.name
}

output "test_surface" {
  value = {
    is_private       = oci_load_balancer_load_balancer.this.is_private
    health_path      = oci_load_balancer_backend_set.app.health_checker[0].url_path
    listener_port    = oci_load_balancer_listener.https.port
    subnet_ids       = oci_load_balancer_load_balancer.this.subnet_ids
    has_flexible_cap = oci_load_balancer_load_balancer.this.shape_details[0].maximum_bandwidth_in_mbps == 10
  }
}
