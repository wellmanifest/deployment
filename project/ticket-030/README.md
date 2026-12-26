# Ticket 030: Close 17 merged tickets blocking main CI and enable idleTakeover

- **ID**: ticket-030
- **Owner**: agent:antigravity
- **Status**: IN_PROGRESS
- **Workflow state**: VALIDATION
- **Created**: 2026-12-26

## Goal and scope

After PRs `#33` (`ticket-026`) and `#34` (`ticket-028`) merged, `deployment-dsl-ci` on `main` (`8c2819ca`)
still fails with 51 `GOV-WORKSTREAM-004` errors because 17 already-merged tickets (`006, 012, 013, 014, 015,
016, 017, 018, 019, 021, 022, 023, 024, 025, 026, 027, 028`) remain `Status: IN_PROGRESS` in their READMEs.
Also add `coordination.idleTakeover` (`enabled: true, idleMinutes: 10, leaseMinutes: 120`) to
`.governance/manifest.json` so expired idle leases do not permanently lock up as `POLICY_DISABLED`.

## Acceptance criteria

- [x] AC-01: All 17 verified-merged tickets are marked `Status: DONE`; `.governance/governance_check.py`, `.governance/render_dsl_manifest.py --check`, and `.governance/test_dsl_projection.py` pass with 0 errors.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.
