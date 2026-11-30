variable "region" {
  description = "OCI region, e.g. ap-hyderabad-1."
  type        = string
}

variable "tenancy_ocid" {
  type = string
}

variable "db_admin_password" {
  type      = string
  sensitive = true
}

variable "image_ocid" {
  description = "Oracle Linux image OCID for the region."
  type        = string
}

variable "alarm_email" {
  type = string
}

variable "ssh_public_key" {
  type    = string
  default = ""
}

variable "lb_ingress_cidr" {
  description = "CIDR allowed to reach the load balancer on 443."
  type        = string
  default     = "0.0.0.0/0"
}
