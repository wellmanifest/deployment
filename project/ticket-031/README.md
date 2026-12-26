# Ticket 031: Drop --changed-file project/TICKETS.md in repositoryMode CI

- **ID**: ticket-031
- **Owner**: agent:antigravity
- **Status**: IN_PROGRESS
- **Workflow state**: VALIDATION
- **Created**: 2026-12-26

## Goal and scope

Fix the push-to-`main` failure (`GOV-MATERIAL-001`) observed on `b6f09efb` (run `51996592665`).
In `.github/workflows/ci.yml`, both the Linux `test` job (line 160) and the Windows `windows-governance` job (line 200) pass `--changed-file project/TICKETS.md` in repository mode, causing `.governance/governance_check.py` to report `Changed paths contain only ticket tracking carriers`.

Removing `--changed-file project/TICKETS.md` in repository mode lets push-to-`main` CI run full repository-level governance checks without modifying PR range validation (`--base`/`--head`) or any governance rule.

## Acceptance criteria

- [x] AC-01: Remove `--changed-file project/TICKETS.md` from repository mode in both `test` and `windows-governance` jobs of `.github/workflows/ci.yml`.
- [x] AC-02: Repository-mode `governance_check.py --actor ci --no-cache` and ticket-range `governance-check.sh --infer-ticket-base --no-cache` pass with 0 errors.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.

<!-- ticket-radar:start -->
## Ticket Radar

Initial planned-scope estimate; advisory only, not execution or merge approval.

| Measure | Initial assessment |
| --- | --- |
| Impact score | 48/100 |
| Complexity | M |
| Estimated effort | 44 min |
| Planning budget | 30 min |
| Split recommended | yes |

Diagnostics: RADAR-ACCEPTANCE-MISSING, RADAR-BUDGET-EXCEEDED.
<!-- ticket-radar:end -->
