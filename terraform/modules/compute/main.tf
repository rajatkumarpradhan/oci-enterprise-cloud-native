# Compute module: instance pool in the private app subnet, registered as
# backends on the load balancer. Instances boot the app via cloud-init.

data "oci_identity_availability_domain" "ad" {
  compartment_id = var.compartment_id
  ad_number      = 1
}

locals {
  cloud_init = base64encode(<<-EOT
    #cloud-config
    packages:
      - python3
    write_files:
      - path: /opt/entapp/app.py
        content: |
          # placeholder; the real app is baked from the repo app/ directory
          # by the CI artifact step in a live deployment
    runcmd:
      - echo "entapp bootstrap (simulation label: wire app/ artifact here)"
  EOT
  )
}

resource "oci_core_instance_configuration" "app" {
  compartment_id = var.compartment_id
  display_name   = "${var.name_prefix}-instance-config"

  instance_details {
    instance_type = "compute"

    launch_details {
      compartment_id = var.compartment_id
      shape          = var.instance_shape
      display_name   = "${var.name_prefix}-app"

      source_details {
        source_type             = "image"
        image_id                = var.image_ocid
        boot_volume_size_in_gbs = 50
      }

      create_vnic_details {
        subnet_id        = var.app_subnet_id
        assign_public_ip = false
        nsg_ids          = [var.app_nsg_id]
      }

      metadata = {
        user_data           = local.cloud_init
        ssh_authorized_keys = var.ssh_public_key
      }
    }
  }
}

resource "oci_core_instance_pool" "app" {
  compartment_id            = var.compartment_id
  display_name              = "${var.name_prefix}-pool"
  instance_configuration_id = oci_core_instance_configuration.app.id
  size                      = var.pool_size

  placement_configurations {
    availability_domain = data.oci_identity_availability_domain.ad.name
    primary_subnet_id   = var.app_subnet_id
  }

  load_balancers {
    load_balancer_id = var.load_balancer_id
    backend_set_name = var.backend_set_name
    port             = var.app_port
    vnic_selection   = "PrimaryVnic"
  }
}
