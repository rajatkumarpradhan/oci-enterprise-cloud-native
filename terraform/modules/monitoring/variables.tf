variable "compartment_id" { type = string }
variable "name_prefix" { type = string }
variable "alarm_email" {
  description = "Operator email for alarm notifications."
  type        = string
}
variable "instance_pool_id" { type = string }
