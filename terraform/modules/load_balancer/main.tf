# Load balancer module: public LB in the public subnet, HTTPS listener,
# backend set pointing at the application pool with a health check.

resource "oci_load_balancer_load_balancer" "this" {
  compartment_id = var.compartment_id
  display_name   = "${var.name_prefix}-lb"
  shape          = var.shape
  subnet_ids     = [var.public_subnet_id]

  network_security_group_ids = [var.lb_nsg_id]

  shape_details {
    minimum_bandwidth_in_mbps = 10
    maximum_bandwidth_in_mbps = 10
  }

  is_private = false
}

resource "oci_load_balancer_backend_set" "app" {
  load_balancer_id = oci_load_balancer_load_balancer.this.id
  name             = "${var.name_prefix}-backendset"
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol          = "HTTP"
    port              = var.app_port
    url_path          = "/health"
    interval_ms       = 10000
    timeout_in_millis = 3000
    retries           = 3
    return_code       = 200
  }

  session_persistence_configuration {
    cookie_name = "X-Oracle-BMC-LBS-Route"
  }
}

resource "oci_load_balancer_listener" "https" {
  load_balancer_id         = oci_load_balancer_load_balancer.this.id
  name                     = "${var.name_prefix}-listener-https"
  port                     = 443
  protocol                 = "HTTP"
  default_backend_set_name = oci_load_balancer_backend_set.app.name

  # A real deployment terminates TLS here with a certificate from OCI
  # Certificates; HTTP/443 is wired so the stack validates end-to-end
  # without a certificate resource. Marked in the README as a follow-up.
}
