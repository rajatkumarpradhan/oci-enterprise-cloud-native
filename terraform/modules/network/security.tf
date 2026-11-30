# Network security groups: least-privilege between tiers.
# LB NSG   : ingress 443 from the internet (operator-scoped via variable)
# App NSG  : ingress 8080 from the LB NSG only
# DB NSG   : ingress 1522 from the App NSG only (private endpoint SQL*Net)

variable "lb_ingress_cidr" {
  description = "CIDR allowed to reach the load balancer on 443. Scope this to known ranges in real deployments."
  type        = string
  default     = "0.0.0.0/0"
}

resource "oci_core_network_security_group" "lb" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name_prefix}-nsg-lb"
}

resource "oci_core_network_security_group_security_rule" "lb_https_in" {
  network_security_group_id = oci_core_network_security_group.lb.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = var.lb_ingress_cidr
  source_type               = "CIDR_BLOCK"
  description               = "HTTPS to the load balancer"

  tcp_options {
    destination_port_range {
      min = 443
      max = 443
    }
  }
}

resource "oci_core_network_security_group_security_rule" "lb_egress_app" {
  network_security_group_id = oci_core_network_security_group.lb.id
  direction                 = "EGRESS"
  protocol                  = "6"
  destination               = oci_core_network_security_group.app.id
  destination_type          = "NETWORK_SECURITY_GROUP"
  description               = "Forward traffic to the application tier"
}

resource "oci_core_network_security_group" "app" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name_prefix}-nsg-app"
}

resource "oci_core_network_security_group_security_rule" "app_in_from_lb" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = oci_core_network_security_group.lb.id
  source_type               = "NETWORK_SECURITY_GROUP"
  description               = "App port from the load balancer only"

  tcp_options {
    destination_port_range {
      min = 8080
      max = 8080
    }
  }
}

resource "oci_core_network_security_group_security_rule" "app_egress_db" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "EGRESS"
  protocol                  = "6"
  destination               = oci_core_network_security_group.db.id
  destination_type          = "NETWORK_SECURITY_GROUP"
  description               = "SQL*Net to the database tier"
}

resource "oci_core_network_security_group" "db" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name_prefix}-nsg-db"
}

resource "oci_core_network_security_group_security_rule" "db_in_from_app" {
  network_security_group_id = oci_core_network_security_group.db.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = oci_core_network_security_group.app.id
  source_type               = "NETWORK_SECURITY_GROUP"
  description               = "SQL*Net from the application tier only"

  tcp_options {
    destination_port_range {
      min = 1522
      max = 1522
    }
  }
}
