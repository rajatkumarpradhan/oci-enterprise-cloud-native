# Backup and DR runbook (documented procedures, not live resources)

## Backup posture

- **Boot/block volumes**: `oci_core_volume_backup_policy` (module `backup`):
  daily incremental, 7-day retention; weekly full, 30-day retention.
- **Autonomous Database**: OCI-managed automatic backups are enabled on every
  ADB. Point-in-time restore is available within the retention window via
  `oci_database_autonomous_database_backup` / console restore.

## Restore procedures

1. **App instance volume**: create a boot-volume backup clone from the latest
   incremental, swap it onto a replacement instance, re-register with the
   instance pool.
2. **Database point-in-time**: console -> Autonomous Database -> More Actions
   -> Restore, pick timestamp inside the retention window. A new clone is
   created; re-point the app DSN and cut over.
3. **Vault secret rotation**: create a new secret version; instances pick it
   up on next read (dynamic group policy permits `read secret-bundles`).

## DR (cross-region) posture

- The stack is single-region by design at this stage.
- Documented upgrade path: standby ADB via Autonomous Data Guard, object
  storage cross-region replication for backups, Terraform re-apply into the
  DR region from the same modules with a second tfvars.
- RPO/RTO targets are NOT committed until a real deployment measures them.
