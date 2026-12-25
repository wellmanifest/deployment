# Ticket 023: Allow wellmanifest/dsl c9b44856 schema revision in CI

- **ID**: ticket-023
- **Owner**: unresolved:human
- **Status**: IN_PROGRESS
- **Workflow state**: EDIT
- **Created**: 2026-12-25

## Goal and scope

Step 1/2 of `wellmanifest/deployment/manifest-migration-01`
(`Scope-Ecosystem-Atlas-r6.1-full`): add immutable
`wellmanifest/dsl@c9b44856168e80a0738342d0551c0f2ff64012c2` to the
`Resolve immutable DSL standard` allowlist in `.github/workflows/ci.yml` and
the networkless conformance image `Dockerfile` (`sha256:ad4f3736a364a63686bd938cc0edebacbf4b929dc8f8fd96bcf2c92683cfb6fa`).

Existing `550e5f44` and `b7d0595c` entries are preserved unchanged.
A follow-up `integration` ticket will move `dsl-manifest.json` to `c9b44856`
together with `$.llm.decisionProtocol: "none"` and `wellmanifest.com` host refs.

## Acceptance criteria

- [x] AC-01: `.github/workflows/ci.yml` accepts `c9b44856168e80a0738342d0551c0f2ff64012c2` while retaining `550e5f44` and `b7d0595c`.
- [x] AC-02: YAML parses cleanly and `./project/governance-check.sh --actor agent` passes.

## Tracking boundary

This directory contains the minimal reviewed intent. Optional participant prose
and raw command logs are not required delivery output.
