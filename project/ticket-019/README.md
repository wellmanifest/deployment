# Ticket 019: Add service-update-policy standard for safe service activation after package code changes

- **ID**: ticket-019
- **Owner**: agent:antigravity
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-08

## Goal and scope

Extend `wellmanifest/deployment` with a normative companion specification ([`docs/SERVICE_UPDATE.md`](../../docs/SERVICE_UPDATE.md)), a Draft 2020-12 contract schema ([`schemas/service-update-policy.schema.json`](../../schemas/service-update-policy.schema.json)), and positive/negative canary fixtures ([`schemas/service-update-policy.cases.json`](../../schemas/service-update-policy.cases.json)) defining how running services safely detect, promote, restart, verify, and roll back after an integrated code change in their owning package.

## Acceptance criteria

- [x] AC-01: `schemas/service-update-policy.schema.json` enforces immutable release boundaries, attested triggers, coupled atomic release groups, dependent pin dry-run invariants, post-restart revision verification, automatic rollback, and isolated URTLog sinks via Draft 2020-12 closed schemas.
- [x] AC-02: `schemas/service-update-policy.cases.json` supplies valid cases (`reconciler-timer`, `coupled-atomic-group` with `dependentPins`, and `verified-marker-path`) and 11 negative cases rejected by Draft 2020-12 validation.
- [x] AC-03: `docs/SERVICE_UPDATE.md`, `docs/DEPLOYMENT.md`, and `docs/README.md` document the RFC 2119 invariants, reference adoption patterns (`systemd` reconciler timer, `systemd.path`, coupled `docker-compose` + `systemd`, verified pin refresh), and `2026-12-08` fleet provenance.
- [x] AC-04: `dsl-manifest.json` updated digests, `render_dsl_manifest.py --check`, `test_dsl_projection.py`, pinned `wellmanifest/dsl@b7d0595c` validation, networkless Docker conformance, `./project/governance-check.sh --actor agent`, and `wellman check` all pass cleanly.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.
