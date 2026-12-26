# Ticket 028: Give the conformance container the complete DSL checker

- **ID**: ticket-028
- **Owner**: unresolved:human
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-26

## Goal and scope

Since #30 the container supports wellmanifest/dsl `c9b44856`, but it fetched only
`dsl_check.py`. That revision imports ten more modules, so the container stopped with
`ModuleNotFoundError: dsl_findings` and the CI job `test` stayed red.

Each revision is now fetched as a complete source directory by its commit SHA. The three
`dsl_check.py` files have the same SHA-256 as the ones pinned before.

SESSION_EXECUTION_AUTHORIZATION: on 2026-12-26 the user approved finishing the manifest
migration of this repository; this error blocked its CI.

## Acceptance criteria

- [x] AC-01: The container accepts the current manifest without network access.
- [x] AC-02: It refuses a broken manifest and an unknown schema revision.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.

<!-- ticket-radar:start -->
## Ticket Radar

Initial planned-scope estimate; advisory only, not execution or merge approval.

| Measure | Initial assessment |
| --- | --- |
| Impact score | 40/100 |
| Complexity | M |
| Estimated effort | 40 min |
| Planning budget | 30 min |
| Split recommended | yes |

Diagnostics: RADAR-ACCEPTANCE-MISSING, RADAR-BUDGET-EXCEEDED.
<!-- ticket-radar:end -->
