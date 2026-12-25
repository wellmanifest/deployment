# Ticket 024: Refresh stale docs/DEPLOYMENT.md digest in dsl-manifest.json

- **ID**: ticket-024
- **Owner**: unresolved:human
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-25

## Goal and scope

Fixes `DSL-HASH-001` on `main` (`ad56a73`): `docs/DEPLOYMENT.md` changed in
PR `#28` (`ticket-022`) without updating its SHA-256 digest in
`dsl-manifest.json`. Refreshing this single digest unblocks `test` CI on
`#30` (`ticket-023`, allowing `wellmanifest/dsl@c9b44856`).

Keeps `$schema` pinned at `b7d0595c` so existing `.github/workflows/ci.yml`
continues matching until `#30` lands.

## Acceptance criteria

- [x] AC-01: `docs/DEPLOYMENT.md` digest matches actual SHA-256 (`sha256:c1e2fd47c9f953c337eae05dc586bf070cc13312bdd41e3e8a6b3257275c83f6`).
- [x] AC-02: Schema validation against pinned `b7d0595c`, artifact hash checks, and `./project/governance-check.sh --actor agent` pass.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.
