variable "compartment_id" { type = string }
variable "app_subnet_id" { type = string }
variable "app_nsg_id" { type = string }
variable "load_balancer_id" { type = string }
variable "backend_set_name" { type = string }
variable "name_prefix" { type = string }

variable "app_port" {
  type    = number
  default = 8080
}

variable "instance_shape" {
  description = "Compute shape. VM.Standard.E2.1.Micro stays inside Always Free."
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "pool_size" {
  description = "Instances in the pool."
  type        = number
  default     = 2
}

variable "image_ocid" {
  description = "OCID of the Oracle Linux image for the region. Resolved by the operator; data-source lookup is a follow-up."
  type        = string
}

variable "ssh_public_key" {
  description = "Operator SSH public key for break-glass access via bastion."
  type        = string
  default     = ""
}
