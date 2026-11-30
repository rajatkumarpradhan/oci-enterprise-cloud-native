variable "compartment_id" { type = string }
variable "name_prefix" { type = string }

variable "db_admin_password" {
  description = "Autonomous Database ADMIN password, stored as a Vault secret. Marked sensitive; never committed."
  type        = string
  sensitive   = true
}
