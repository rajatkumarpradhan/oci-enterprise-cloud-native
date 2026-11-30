# Architecture tests. The OCI provider is MOCKED: no tenancy, no credentials,
# no live resources. Plan runs verify literal settings (private tiers, ports,
# mTLS); an apply run against the mock verifies cross-resource wiring.
# Modules expose a test_surface output carrying the asserted attributes.

mock_provider "oci" {
  override_data {
    target = module.network.data.oci_core_services.all
    values = {
      services = [{
        id         = "ocid1.service.oc1..mock"
        cidr_block = "all-mock-services-in-oracle-services-network"
        name       = "All Mock Services In Oracle Services Network"
      }]
    }
  }
}

variables {
  region            = "ap-hyderabad-1"
  tenancy_ocid      = "ocid1.tenancy.oc1..test"
  db_admin_password = "test-password-not-real-123"
  image_ocid        = "ocid1.image.oc1.ap-hyderabad-1.test"
  alarm_email       = "ops@example.com"
}

run "private_tiers_have_no_public_ips" {
  command = plan

  assert {
    condition     = module.network.test_surface.app_subnet_prohibits_public_ip == true
    error_message = "Application subnet must prohibit public IPs."
  }

  assert {
    condition     = module.network.test_surface.db_subnet_prohibits_public_ip == true
    error_message = "Database subnet must prohibit public IPs."
  }

  assert {
    condition     = module.network.test_surface.public_subnet_prohibits_public_ip == false
    error_message = "Public subnet must allow the load balancer's public IP."
  }

  assert {
    condition     = module.load_balancer.test_surface.is_private == false
    error_message = "Load balancer must be public-facing."
  }
}

run "database_settings" {
  command = plan

  assert {
    condition     = module.database.test_surface.whitelisted_ips == null
    error_message = "ATP database must not whitelist public IPs (private endpoint only)."
  }

  assert {
    condition     = module.database.test_surface.mtls_required == true
    error_message = "ATP database must require mTLS wallet connections."
  }

  assert {
    condition     = module.database.test_surface.workload == "TP"
    error_message = "Database workload must be Transaction Processing."
  }

  assert {
    condition     = module.database.test_surface.nsg_count == 1
    error_message = "ATP database must sit behind exactly the database NSG."
  }

  assert {
    condition     = module.database.test_surface.private_endpoint_set == true
    error_message = "ATP database must use a private endpoint label."
  }
}

run "network_security_scoping" {
  command = plan

  assert {
    condition     = module.network.test_surface.db_ingress_source_type == "NETWORK_SECURITY_GROUP"
    error_message = "DB ingress must be scoped to the app NSG, not a CIDR."
  }

  assert {
    condition     = module.network.test_surface.db_ingress_min_port == 1522
    error_message = "DB ingress must be SQL*Net (1522) only."
  }

  assert {
    condition     = module.network.test_surface.app_ingress_source_type == "NETWORK_SECURITY_GROUP"
    error_message = "App ingress must be scoped to the LB NSG, not a CIDR."
  }

  assert {
    condition     = module.network.test_surface.app_ingress_min_port == 8080
    error_message = "App ingress must be the application port only."
  }
}

run "load_balancer_health_checks_app" {
  command = plan

  assert {
    condition     = module.load_balancer.test_surface.health_path == "/health"
    error_message = "Backend set must health-check the app's /health endpoint."
  }

  assert {
    condition     = module.load_balancer.test_surface.listener_port == 443
    error_message = "Listener must be on 443."
  }

  assert {
    condition     = module.load_balancer.test_surface.has_flexible_cap == true
    error_message = "LB bandwidth must be capped at the smallest flexible shape."
  }
}

run "backup_policy_has_daily_and_weekly" {
  command = plan

  assert {
    condition     = module.backup.test_surface.schedule_count == 2
    error_message = "Backup policy must carry daily incremental and weekly full schedules."
  }

  assert {
    condition     = module.backup.test_surface.schedule_types == tolist(["FULL", "INCREMENTAL"])
    error_message = "Backup policy must mix FULL (weekly) and INCREMENTAL (daily)."
  }
}

run "iam_policy_is_least_privilege_scoped" {
  command = plan

  assert {
    condition     = length([for s in module.iam.test_surface.statements : s if can(regex("in compartment", s))]) == length(module.iam.test_surface.statements)
    error_message = "Every policy statement must be compartment-scoped, never tenancy-wide."
  }
}

# Apply against the mock makes computed IDs known, so cross-resource wiring
# can be asserted. Still fully offline: the mock never touches a tenancy.
run "wiring_apply" {
  command = apply

  assert {
    condition     = module.database.test_surface.subnet_id == module.network.db_subnet_id
    error_message = "ATP database must be placed in the database subnet."
  }

  assert {
    condition     = module.compute.test_surface.primary_subnet_id == module.network.app_subnet_id
    error_message = "Instance pool must be placed in the application subnet."
  }

  assert {
    condition     = module.load_balancer.test_surface.subnet_ids == tolist([module.network.public_subnet_id])
    error_message = "Load balancer must sit in the public subnet only."
  }

  assert {
    condition     = module.vault.test_surface.secret_vault_id == module.vault.test_surface.vault_id
    error_message = "Database admin secret must live in the stack's vault."
  }
}
