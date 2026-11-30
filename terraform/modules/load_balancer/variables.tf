variable "compartment_id" { type = string }
variable "public_subnet_id" { type = string }
variable "lb_nsg_id" { type = string }
variable "name_prefix" { type = string }

variable "app_port" {
  description = "Port the application listens on."
  type        = number
  default     = 8080
}

variable "shape" {
  description = "LB shape. flexible 10 Mbps is the smallest billable shape."
  type        = string
  default     = "flexible"
}
