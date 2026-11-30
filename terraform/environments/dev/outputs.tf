output "compartment_id" {
  value = module.iam.compartment_id
}

output "load_balancer_public_ip" {
  value = module.load_balancer.public_ip
}

output "database_private_endpoint_ip" {
  value = module.database.private_endpoint_ip
}

output "vault_id" {
  value = module.vault.vault_id
}

output "apex_console_hint" {
  value = module.database.apex_console_hint
}
