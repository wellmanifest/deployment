# Ticket 025: Upgrade dsl-manifest to c9b44856, decisionProtocol none, and wellmanifest.com

- **ID**: ticket-025
- **Owner**: unresolved:human
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-25

## Goal and scope

Completes `wellmanifest/deployment/manifest-migration-01`
(`Scope-Ecosystem-Atlas-r6.1-full`) after `#31` (`ticket-024`, stale
`docs/DEPLOYMENT.md` digest) and `#30` (`ticket-023`, allowing
`wellmanifest/dsl@c9b44856` in `.github/workflows/ci.yml` and `Dockerfile`):

- Pin `$schema`, `mappings[0].uri`, and `standardsLock.entries[0].revision` to
  immutable `wellmanifest/dsl@c9b44856168e80a0738342d0551c0f2ff64012c2`
  (`digest: sha256:e64b59c27c6ae20b7a889b03a33eddaab80c29d93492ac838bd6e06e6a74cf15`).
- Set `$.llm.decisionProtocol` to `"none"`.
- Replace legacy `wellmanifest.dev` refs in `namespaces[0].uri` and
  `standardsLock.entries[0].contracts[0].ref` with `wellmanifest.com`.

## Acceptance criteria

- [x] AC-01: `dsl-manifest.json` pins `c9b44856`, sets `decisionProtocol: "none"`, and uses `wellmanifest.com`.
- [x] AC-02: `dsl_check.py validate`, `jsonschema` Draft 2020-12, all 15 artifact hashes, and `./project/governance-check.sh --actor agent` pass.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.
