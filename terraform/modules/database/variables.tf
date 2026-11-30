variable "compartment_id" { type = string }
variable "db_subnet_id" { type = string }
variable "db_nsg_id" { type = string }
variable "name_prefix" { type = string }

variable "db_admin_password" {
  type      = string
  sensitive = true
}

variable "db_name" {
  description = "Database name (letters and digits only)."
  type        = string
  default     = "entappdb"
}

variable "cpu_core_count" {
  description = "OCPUs for the Autonomous Database. 1 stays inside Always Free."
  type        = number
  default     = 1
}

variable "data_storage_size_in_tbs" {
  description = "Storage in TB. 1 stays inside Always Free."
  type        = number
  default     = 1
}
