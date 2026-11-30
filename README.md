# oci-enterprise-cloud-native

**Enterprise-grade cloud-native application stack on Oracle Cloud
Infrastructure, expressed as tested Terraform modules plus a small Python
service.** Built from the ground up for this portfolio. Oracle's published
"Production-Ready APEX Architecture" informed the design at a high level;
**this is not an official Oracle implementation** and shares no code with
any Oracle asset.

## Deployment status (read this first)

**Nothing in this repo has been applied to a live OCI tenancy.** What has
actually run, in CI and locally:

- `terraform fmt -check`, `terraform init -backend=false`, `terraform validate`
  against the real OCI provider schema
- 7 `terraform test` runs (22 assertions) against a **mocked** OCI provider:
  private tiers, NSG scoping, private-endpoint ATP, mTLS, health checks,
  backup schedules, least-privilege policies, cross-module wiring
- 15 Python unit/hygiene tests (app endpoints, no-secrets, structure)
- App smoke test: live HTTP server, `/health`, `/ready`, 404 handling

Deploying for real needs a tenancy, credentials, and the operator's own
review of every paid resource. That step has NOT happened yet.

## Architecture

```
                     internet
                        |
              [ Load Balancer :443 ]        <- public subnet, NSG: 443 from operator CIDR
                        |
              [ Instance Pool :8080 ]       <- private app subnet, NSG: 8080 from LB NSG
                        |  (Python service, /health /ready /db-status)
                        |
              [ Autonomous DB (ATP) ]       <- private db subnet, NSG: 1522 from app NSG
                 APEX + ORDS over the private endpoint, mTLS required
```

Modules under `terraform/modules/`:

| Module | What it builds |
| --- | --- |
| `network` | VCN, public + 2 private subnets, IGW/NAT/service gateways, route tables, 3 least-privilege NSGs |
| `iam` | Application compartment, dynamic group for instances, admin group, compartment-scoped policy |
| `vault` | OCI Vault (KMS), AES key, DB admin password as a Vault secret |
| `database` | Autonomous Transaction Processing DB, private endpoint, mTLS, APEX/ORDS over the endpoint |
| `load_balancer` | Public flexible LB (capped 10 Mbps), backend set with `/health` checks, :443 listener |
| `compute` | Always-Free-shape instance pool in the private subnet, cloud-init bootstrap |
| `monitoring` | Alarm topic + email subscription, unhealthy-backend alarm, log group + custom log |
| `backup` | Volume backup policy: daily incremental (7d), weekly full (30d) |

## Repository layout

```
terraform/modules/        8 composable modules, each with versions/variables/outputs
terraform/environments/dev/  composition root + plan/apply test suite (mocked provider)
app/                      Python stdlib HTTP service (health, readiness, db-status)
tests/                    Python unit tests + Terraform hygiene tests
docs/dr-runbook.md        backup/restore and DR procedures (documented, not live resources)
```

## Run the checks

```
python -m unittest discover -s tests -v
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/dev test
```

## Deploy (when a tenancy is available)

1. `cp terraform/environments/dev/terraform.tfvars.example terraform.tfvars` and fill it in
2. Review cost: LB (paid, smallest flexible shape), Compute (Always-Free
   shapes selectable), ATP (Always-Free eligible at 1 OCPU/1TB), Vault
   (key versions are paid). Get approval before applying anything paid.
3. `terraform -chdir=terraform/environments/dev plan` and read every line
4. `terraform -chdir=terraform/environments/dev apply`

## Honest limits

- TLS termination on the LB needs an OCI Certificates resource; the listener
  is wired on :443 so the stack validates end-to-end first.
- The instance image OCID and region come from tfvars; there is no data-source
  image lookup yet.
- The mocked `terraform test` runs prove wiring and settings, not real
  provisioning. First real `plan` output will be pasted into the README when
  a tenancy run happens.
- APEX workspace/app development happens in the console after the database
  exists; this repo provisions the infrastructure it runs on.
