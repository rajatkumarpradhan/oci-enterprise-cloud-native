variable "compartment_id" {
  description = "OCID of the compartment that owns the network."
  type        = string
}

variable "vcn_cidr" {
  description = "CIDR block for the VCN."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet (load balancer only)."
  type        = string
  default     = "10.20.1.0/24"
}

variable "app_subnet_cidr" {
  description = "CIDR for the private application subnet."
  type        = string
  default     = "10.20.11.0/24"
}

variable "db_subnet_cidr" {
  description = "CIDR for the private database subnet."
  type        = string
  default     = "10.20.21.0/24"
}

variable "name_prefix" {
  description = "Prefix for display names, e.g. entapp-dev."
  type        = string
}
