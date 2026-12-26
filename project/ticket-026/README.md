# Ticket 026: Render the adopted DSL manifest for the current DSL revision

- **ID**: ticket-026
- **Owner**: unresolved:human
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-26

## Goal and scope

`dsl-manifest.json` moved to wellmanifest/dsl `c9b44856` in ticket-025, but
`.governance/dsl-manifest.json` is rendered from the lock by `render_dsl_manifest.py`, which
still used the older revision and no `llm.decisionProtocol`. The CI job `test` failed on it.
The renderer now writes both values. `.governance/manifest.lock.json` does not change.

SESSION_EXECUTION_AUTHORIZATION: on 2026-12-26 the user approved this fix and taking over
ticket-020, whose reservation of `.governance/**` blocked it. Its files are archived in
`.subactor/recovery/ticket-020-takeover-20261226` and follow in a separate pull request.

## Acceptance criteria

- [x] AC-01: The DSL validator reports no errors for the whole repository.
- [x] AC-02: The rendered file is current and the projection tests pass.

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
| Estimated effort | 47 min |
| Planning budget | 30 min |
| Split recommended | yes |

Diagnostics: RADAR-ACCEPTANCE-MISSING, RADAR-BUDGET-EXCEEDED.
<!-- ticket-radar:end -->
