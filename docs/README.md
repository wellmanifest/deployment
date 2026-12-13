# Deployment contracts

- [Deployment DSL](DEPLOYMENT.md) — executor-neutral deployment contract.
- [SSH Transport & Host Filesystem Permissions](SSH_AND_HOST_PERMISSIONS.md) —
  CI-gated `LLM + cotutorial` SSH orchestration (no direct `LLM + ssh`) and
  least-privilege host filesystem ownership invariants.
- [Service Update Policy](SERVICE_UPDATE.md) — normative companion specification
  (`wellmanifest.service-update-policy/v1`) for updating and restarting services
  safely after package code changes.
- [Service update schema](../schemas/service-update-policy.schema.json) —
  Draft 2020-12 rules for immutable release boundaries, coupled atomic groups,
  verified pin refresh, post-restart revision attestation, and isolated URTLog sinks.
- [Service update canaries](../schemas/service-update-policy.cases.json) — valid
  and invalid policy examples covering `reconciler-timer`, `coupled-atomic-group`,
  and `verified-marker-path`.
- [Firmware flash backup policy](firmware-flash-policy.json) — canonical rules:
  development flashing forbids device backups; production requires verified
  recovery before any write. Unknown target lifecycle is rejected.
- [Flash admission schema](../schemas/firmware-flash-policy.schema.json) —
  structural checks for independently verified executor observations.
- [Admission canaries](../schemas/firmware-flash-policy.cases.json) — positive
  and negative cases shared by product adapters; no hardware access.

The firmware policy is a candidate, not a published or deployed fleet standard.
Product adapters must pin its published revision and enforce its rules in their
USB and OTA entrypoints. A valid receipt alone does not prove those entrypoints
are wired, and does not authorize flashing.
