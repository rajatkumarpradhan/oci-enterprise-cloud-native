# Composition root for the dev environment. Module wiring order:
# IAM (compartment) -> network -> vault -> database -> compute -> LB ->
# monitoring -> backup.

locals {
  name_prefix      = "entapp-dev"
  compartment_name = "entapp-dev"
}

module "iam" {
  source = "../../modules/iam"

  tenancy_ocid     = var.tenancy_ocid
  compartment_name = local.compartment_name
  name_prefix      = local.name_prefix
}

module "network" {
  source = "../../modules/network"

  compartment_id  = module.iam.compartment_id
  name_prefix     = local.name_prefix
  lb_ingress_cidr = var.lb_ingress_cidr
}

module "vault" {
  source = "../../modules/vault"

  compartment_id    = module.iam.compartment_id
  name_prefix       = local.name_prefix
  db_admin_password = var.db_admin_password
}

module "database" {
  source = "../../modules/database"

  compartment_id    = module.iam.compartment_id
  db_subnet_id      = module.network.db_subnet_id
  db_nsg_id         = module.network.db_nsg_id
  name_prefix       = local.name_prefix
  db_admin_password = var.db_admin_password
}

module "load_balancer" {
  source = "../../modules/load_balancer"

  compartment_id   = module.iam.compartment_id
  public_subnet_id = module.network.public_subnet_id
  lb_nsg_id        = module.network.lb_nsg_id
  name_prefix      = local.name_prefix
}

module "compute" {
  source = "../../modules/compute"

  compartment_id   = module.iam.compartment_id
  app_subnet_id    = module.network.app_subnet_id
  app_nsg_id       = module.network.app_nsg_id
  load_balancer_id = module.load_balancer.load_balancer_id
  backend_set_name = module.load_balancer.backend_set_name
  name_prefix      = local.name_prefix
  image_ocid       = var.image_ocid
  ssh_public_key   = var.ssh_public_key
}

module "monitoring" {
  source = "../../modules/monitoring"

  compartment_id   = module.iam.compartment_id
  name_prefix      = local.name_prefix
  alarm_email      = var.alarm_email
  instance_pool_id = module.compute.instance_pool_id
}

module "backup" {
  source = "../../modules/backup"

  compartment_id = module.iam.compartment_id
  name_prefix    = local.name_prefix
}
