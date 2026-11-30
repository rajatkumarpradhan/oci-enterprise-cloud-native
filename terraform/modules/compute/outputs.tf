output "instance_pool_id" {
  value = oci_core_instance_pool.app.id
}

output "test_surface" {
  value = {
    primary_subnet_id = oci_core_instance_pool.app.placement_configurations[0].primary_subnet_id
    pool_size         = oci_core_instance_pool.app.size
  }
}
