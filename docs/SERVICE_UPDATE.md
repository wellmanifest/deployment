# SERVICE UPDATE POLICY (`wellmanifest.service-update-policy/v1`)

## Purpose and Scope

This specification defines the normative rules for **updating and restarting a running service safely after an integrated code change in its project package**, complementing `wellmanifest.deployment/v1` ([`DEPLOYMENT.md`](DEPLOYMENT.md)) and its companion schema [`schemas/service-update-policy.schema.json`](../schemas/service-update-policy.schema.json).

It applies to daemons, workers, container groups, and qualification runners executed via `systemd`, `docker-compose`, or equivalent host/cluster process supervisors. Its purpose is to eliminate runtime-vs-repository split-brain, silent contract drops, stale container/revision pins, unverified restarts directly on mutable checkouts, and shared-journal corruption.

Normative keywords MUST, MUST NOT, REQUIRED, SHOULD, SHOULD NOT, and MAY follow RFC 2119.

---

## Normative Invariants

1. **`service-update-no-mutable-checkout`**
   Running services MUST execute from an immutable release boundary (`immutable-symlink`, `immutable-slot`, `pinned-image-digest`, or `qualification-profile` archive) (`mutableCheckoutExecutionForbidden: true`), NEVER directly from a mutable integration branch such as `main`. Performing `git pull` on a working tree while a live daemon imports from it creates torn module/contract reloads.

2. **`service-update-no-raw-git-hook`**
   Raw Git hooks (`post-merge`, `post-checkout`, `post-rewrite`) and raw `.git/` filesystem watchers MUST NOT trigger direct service restarts (`rawGitHookRestartForbidden: true`). Un-gated hooks restart processes mid-sync, bypass smoke verification, and ignore coupled container rebuilds.

3. **`service-update-attested-trigger`**
   Automated update discovery (`reconciler-timer`, `validator-merge-receipt`, or `verified-marker-path`) MUST verify independent source attestation (`requireSourceAttestation: true` — Validator merge receipt or explicit `manual-owner-override` provenance) and MUST hold an exclusive singleflight lock (`singleflightLockRequired: true`) before promoting or restarting any unit.

4. **`service-update-atomic-group`**
   When host services and containers (or multiple services) share a versioned runtime contract, queue protocol, or `RELEASE` identifier, they MUST be declared as a `coupled-atomic-group` with `contractVersionRequired: true` and ordered `components`. The reconciler MUST promote containers/dependencies to `healthy` BEFORE switching or restarting dependent host processes (`partialActivationPolicy: "abort-and-rollback"`).

5. **`service-update-loud-mismatch`**
   Runtime components that detect a contract/release/pin mismatch or stale active revision MUST fail loudly with typed non-secret diagnostics (`mismatchBehavior: "fail-loud-and-report"`, including `release_mismatch` and `revision_drift`). Silent early-return or no-op ignore loops on version mismatch are forbidden.

6. **`service-update-verified-pin-refresh`**
   Whenever container replacement or `main` advancement invalidates a downstream static pin (`dependentPins`: `container-id-for-image-digest`, `qualification-profile-head`, `release-env-pointer`), the reconciler MUST verify declared invariants (e.g. `image-digest-match`, `network-none`, `dry-run-suite-pass`, `validator-attested-sdk`, `file-mode-0600`) and run a full dry-run BEFORE atomically replacing the target pin (`atomicWriteRequired: true`, `dryRunBeforeInstall: true`).

7. **`service-update-post-restart-attestation`**
   Pre-activation smoke tests MUST pass before switching the release pointer (`preActivationSmokeRequired: true`), and previous artifacts/images MUST be retained (`retainRollbackArtifact: true`). After restart, verification MUST prove BOTH health/liveness AND that the running process executes the target revision (`requireActiveRevisionMatch: true`, `requireHealthProbe: true`). On verification failure, automatic rollback MUST restore the previous release and verify the restored runtime (`needs_human` if rollback fails).

8. **`service-update-isolated-audit-sink`**
   Service lifecycle telemetry MUST emit URTLog receipts (`emitUrtlogReceipt: true`) through the store's transactional API or to an isolated sink (`isolatedEventSinkRequired: true`, e.g. `supervisor-events.jsonl`). Ad-hoc raw appends into another URTLog store's SQLite-managed `events.jsonl` are forbidden.

---

## Reference Adoption Patterns (Non-Normative)

### Pattern A: `deploy-reconciler.timer` (Recommended for Git + Validator fleets)

1. A periodic `systemd` timer (`pollIntervalSeconds` under `flock`) queries `origin/<targetBranch>` for each registered service.
2. When upstream `HEAD` carries a verified Validator merge receipt (or explicit `manual-owner-override`) newer than the active runtime revision:
   - creates an isolated detached worktree or builds candidate container images (retaining previous release/tags for rollback),
   - executes `preActivationSmoke` against the candidate without touching live traffic,
   - switches the `current` symlink atomically (or upgrades coupled containers to `healthy` first), restarts affected `systemd` units in order,
   - checks health AND verifies the live active SHA/entrypoint, rolling back atomically on failure, and emits an isolated URTLog receipt.

### Pattern B: `systemd.path` on a Post-Verification Atomic Marker

Instead of watching `.git/`, watch a single post-verification marker updated atomically ONLY at the end of a passing `promote-release.sh` run (`trigger.mechanism = "verified-marker-path"`):

- Promotion script writes candidate SHA to `current-sha.tmp` after smoke tests pass and runs `mv -f current-sha.tmp current-sha`.
- A `systemd.path` unit with `PathChanged=%h/.local/share/<app>/current-sha` activates a `oneshot` `systemctl --user restart <app>.service` unit.

### Pattern C: Coupled `docker-compose` + Host `systemd` Worker

For coupled services (`coupling = "coupled-atomic-group"`):

1. Tag current container images with rollback tags before rebuild.
2. Execute container build + wait-for-healthy (`docker compose up -d --build --wait`).
3. Verify contract/release identity parity between container runtime and candidate worker code.
4. Atomically update worker release pointer and restart the host worker unit.

### Pattern D: Verified Refresh of Dependent Pins

- Container-replacement hooks rebind `container-id-for-image-digest` pins only after inspecting the new container to confirm identical `image` digest, `network=none`, and required read-only mounts, then write env files atomically preserving `0600`.
- Qualification profiles (`qualification-profile-head`) re-bundle target sources against the pinned Validator-approved SDK revision, run the full isolated dry-run suite inside an owned recovery directory, and atomically swap `qualified-input.tar` (`0444`) and `profile.json` (`0600`).

---

## Design Provenance (`2026-12-08` Fleet Incidents)

This companion contract captures four verified failure modes observed in live local fleet operation on `2026-12-08`:

1. **SHS host/router `RELEASE` split-brain:** Host `shs-repo-worker.service` ran directly from `main` after PR #52 while `shs-router-1` stayed on a prior image, causing a 3.5-hour silent drop in `backlog_worker.poll()` (`release != policy.RELEASE`). Addressed by `service-update-no-mutable-checkout`, `service-update-atomic-group`, and `service-update-loud-mismatch`.
2. **Stale container ID pin after preserving compose replace:** `safe-compose-up.py` replaced `ifuri-onedev-pr-executor-2`, leaving `/home/tom/.config/onedev-agent/heyasa-ci-lane.env` pinned to the stopped retained container (`isolated_running_executor_required`). Addressed by `service-update-verified-pin-refresh`.
3. **Stale qualification profile on `maskservice/domains` `main` advance:** Valid `main` merges invalidated enrolled revision pins (`product_revision_changed`) until manual rebuild/dry-run/install. Addressed by `service-update-attested-trigger` and `qualification-profile-head`.
4. **Shared `events.jsonl` journal conflict:** Direct raw-append logging from `subactor-supervisor` corrupted the tail offset of `urilog.sqlite3`'s managed `events.jsonl`, cascading across 16 units until moved to `supervisor-events.jsonl`. Addressed by `service-update-isolated-audit-sink`.
