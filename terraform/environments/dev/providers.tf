# Authentication is the standard OCI provider chain (API key, instance
# principal, or Resource Manager). No credentials live in this repo.
provider "oci" {
  region = var.region
}
