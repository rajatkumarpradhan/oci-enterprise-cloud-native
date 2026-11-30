variable "tenancy_ocid" {
  description = "OCID of the tenancy (policy statements are scoped here)."
  type        = string
}

variable "compartment_name" {
  description = "Name of the application compartment to create."
  type        = string
}

variable "name_prefix" {
  type = string
}
