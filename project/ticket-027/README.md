# Ticket 027: Declare documentation, publication and process contracts

- **ID**: ticket-027
- **Owner**: unresolved:human
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-26

## Goal and scope

Continues ticket-020, which an agent prepared on 2026-12-11 and never committed.
`docs.json` and `local-ci-publication.json` are its files, unchanged.

- `poa.json` describes the only process of this repository: verifying the standard. The
  repository performs no deployment.
- `errors/**` gets an owning workstream, because no ticket could add the error catalog.

SESSION_EXECUTION_AUTHORIZATION: on 2026-12-26 the user approved taking over ticket-020 and
finishing its configuration files in a separate pull request.

## Acceptance criteria

- [x] AC-01: `wellman check` reports no errors.
- [x] AC-02: The governance gate passes.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.

<!-- ticket-radar:start -->
## Ticket Radar

Initial planned-scope estimate; advisory only, not execution or merge approval.

| Measure | Initial assessment |
| --- | --- |
| Impact score | 52/100 |
| Complexity | M |
| Estimated effort | 53 min |
| Planning budget | 30 min |
| Split recommended | yes |

Diagnostics: RADAR-ACCEPTANCE-MISSING, RADAR-BUDGET-EXCEEDED.
<!-- ticket-radar:end -->
