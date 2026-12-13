# DEPLOYMENT

## Purpose

`DEPLOYMENT` describes how a project may be deployed without embedding a
machine-specific path, raw target coordinates, credentials, or an authorization
decision in the project repository. The canonical representation is a JSON
document conforming to `wellmanifest.deployment/v1`.

The language standardizes the boundary between a project and any executor. It
does not implement SSH, Plesk, Kubernetes, Docker Compose, a cloud API, or DNS.
Those operations belong to adapters such as `semcod/redeploy`, URI-run
connectors, or platform-native deployment controllers.

Normative terms MUST, MUST NOT, REQUIRED, SHOULD, SHOULD NOT, and MAY have their
usual RFC 2119 meaning.

## Syntax

The canonical document is a closed JSON AST. Unknown fields are invalid. This
compact notation is an explanatory projection; JSON remains authoritative:

```deployment
DEPLOYMENT {
  schema: wellmanifest.deployment/v1
  id: docs.production
  version: 1.0.0
  environment: production

  source: exact repository + revision + artifactDigest + entrypoint
  target: exact bindingRef + bindingDigest
  strategy: immutable release + atomic | blue-green | canary | rolling
  preflight: capability checks + isolated twin + dry-run + planHash
  authority: external single-use grant bound to exact planHash
  apply: executor adapter + capabilities + idempotency + attempt budget
  verify: origin + public + source content digest
  rollback: activate previous release + verify + escalate on failure
  secrets: opaque executor-vault references only
  receipt: exact input hash + redacted evidence + typed outcome
}
```

The authoritative field constraints are in
[`../schemas/deployment.schema.json`](../schemas/deployment.schema.json). The
schema includes canonical atomic and canary examples.

### Core invariants

`deploy-source-exact`
: `source.revision` is a full immutable Git revision and `artifactDigest` binds
  the bytes selected by `source.ref`. An executor MUST resolve the logical ref
  in a trusted local inventory and MUST reject another physical source path.

`deploy-target-exact`
: `target.bindingRef` and `bindingDigest` form one atomic source-to-destination
  decision. A project MUST NOT replace them with a free-form host, domain,
  docroot, namespace, or username. The executor independently loads the same
  binding and compares its digest before planning and again before apply.

`deploy-plan-current`
: Dry-run produces a canonical plan and SHA-256 `planHash`. A change to the
  source revision/digest, binding ref/digest, strategy, checks, secret scope, or
  executor capability set invalidates the plan, grant, and prior approval.

`deploy-authority-external`
: The definition, an LLM, a planner, and an executor cannot mint deployment
  authority. Apply requires a single-use external grant bound to the exact
  current `planHash`. A dry-run, form submission, pull-request merge, or healthy
  credential integration is not that grant unless the external authority
  contract explicitly says so.

`deploy-release-based`
: Mutable synchronization directly into the active destination is not a
  conforming production strategy. Upload or construct an immutable release,
  verify it, and activate it atomically or through an explicit rollout strategy.

`deploy-verify-content`
: HTTP 200 or process liveness alone MUST NOT produce `verified`. Origin and
  public checks run separately, and the selected entrypoint must match the
  source SHA-256. A successful apply followed by failed or stale verification
  yields `applied_unverified`.

`deploy-verify-active-runtime`
: A valid build, merged revision, release directory, or direct checkout smoke
  MUST NOT prove what the operator actually runs. Verification resolves the
  active process/image/launcher identity, proves its revision and entrypoint
  against `source`, then executes a bounded behavior contract through that same
  operator-facing entrypoint. Dirty, detached, stale, unknown, or mismatched
  activation yields `applied_unverified`; do not silently fall back to testing
  the candidate checkout.

`deploy-rollback-honest`
: Content rollback activates the previous release and is itself verified.
  Success yields `rolled_back`, never `verified`. Exhausted or failed rollback
  yields `rollback_failed` or `needs_human`; it MUST NOT be rewritten as a
  successful deployment. DNS/boundary rollback remains a separate human-only
  decision.

`deploy-running-attestable`
: A deployed unit MUST be able to state the exact revision it is running, and
  that statement MUST be comparable to the revision the repository has merged.
  A receipt that is written and never read back is not attestation. Verification
  at apply time does not answer this question: drift appears afterwards, when the
  repository advances and the running artifact does not. An executor MUST NOT
  report a merged change as delivered until the running revision is observed to
  contain it.

`deploy-secrets-opaque`
: Only opaque names, references, and scopes may appear in the document. Secret
  values are resolved in executor-owned Vault and redacted from plans, logs,
  findings, and receipts.

`deploy-bastion-asymmetric`
: Management control planes MUST use an isolated asymmetric bastion topology.
  Management servers do not expose public inbound ports, communicate with worker
  nodes via outbound-only push vectors (SSH/mTLS), and worker nodes possess zero
  credentials or routes to the bastion, eliminating lateral movement.
  See [`ZERO_TRUST_BASTION_AND_KORU_REMEDIATION.md`](ZERO_TRUST_BASTION_AND_KORU_REMEDIATION.md).

`deploy-twin-safe-upgrade`
: Production rollouts MUST execute the 5-step verified upgrade pipeline: pre-flight
  digital twin testing, pre-deployment atomic dual database snapshot (PostgreSQL WAL + SQLite),
  rolling container rebuild, post-deployment live synthetic E2E verification, and
  automated rollback on failure with fail-closed urirun-mail notification.

`deploy-ssh-orchestrated-not-direct-llm`
: Coding and operational LLMs MUST NOT open ad-hoc direct `ssh`/`scp`/`rsync`
  sessions against production hosts. All remote host inspection and mutation
  MUST flow through an auditable orchestrator (`LLM + cotutorial`) gated by a
  `uritime.contract-mandate/v1` contract, independent approval (`tmrcpt1.` /
  `dec_<16hex>`), an ephemeral `OperationLease`, and hardened SSH transport
  options (`BatchMode=yes`, `IdentitiesOnly=yes`, `StrictHostKeyChecking=yes` or
  `accept-new`, `ForwardAgent=no`, `PermitLocalCommand=no`).
  See [`SSH_AND_HOST_PERMISSIONS.md`](SSH_AND_HOST_PERMISSIONS.md).

`deploy-fs-ownership-least-privilege`
: Executors MUST NOT sync files across UID namespaces with `rsync -a`/`-o`/`-g`/`-p`,
  apply world-writable (`0777`/`0666`/`o+w`) or owner-unreadable permissions,
  write `chown root`/`www-data` into tenant docroots (`/var/www/vhosts/`), or
  place container bind-mounts inside virtual host webroots. Verify filesystem
  and ingress limits fail-closed (never `|| true`).
  See [`SSH_AND_HOST_PERMISSIONS.md`](SSH_AND_HOST_PERMISSIONS.md).

`deploy-probe-origin-circuit-breaker`
: Multi-domain verification and passive security probes against shared origin
  IPs MUST rate-limit per resolved origin IP (`<= 1.0 QPS` default), trip an
  `OriginCircuitBreaker` on repeated `Connection refused` or `HTTP 403`/`429`
  responses, avoid unapproved dotfile probes (`--skip-sensitive-paths`) on WAF
  origins, and surface `PT-WAF-001` alerts instead of triggering Fail2Ban SSH
  lockouts. See [`SSH_AND_HOST_PERMISSIONS.md`](SSH_AND_HOST_PERMISSIONS.md).

## Inputs

A conforming definition supplies:

| Input | Required meaning |
| --- | --- |
| `id`, `version`, `environment` | Stable identity, SemVer contract version, and explicit lifecycle environment. |
| `source` | Logical source ref plus repository, exact revision, byte digest, and repository-relative verification entrypoint. |
| `target` | Logical deployment binding and SHA-256 of its exact versioned record. |
| `strategy` | Immutable-release rollout type, health stabilization, availability bound, and failure behavior. |
| `preflight` | Named deterministic checks, isolated Digital Twin posture, fail-closed dry-run, and SHA-256 plan hashing. |
| `authority` | External issuer and mandatory exact, fresh, single-use plan binding. |
| `apply` | Adapter identity, required capabilities, idempotency policy, timeout, and retry budget. |
| `verify` | Active-runtime identity and behavior smoke, origin/public probes, plus source-content identity; HTTP status or candidate-checkout tests alone are explicitly insufficient. |
| `rollback` | Previous-release activation, triggers, retry budget, post-rollback verification, and human escalation. |
| `secrets` | Executor-Vault resolution and optional opaque scoped references; values are forbidden. |
| `receipt` | Required non-secret result contract and complete typed outcome vocabulary. |

Target bindings SHOULD be stored in a separate, versioned, non-secret registry.
A binding may contain provider-specific domain, webspace, namespace, remote path,
or credential references, but project deployment definitions address the whole
record only through `bindingRef` plus `bindingDigest`.

### Strategy rules

- `atomic` switches from the previous immutable release to the candidate as one
  activation step and requires `maxUnavailablePercent: 0`.
- `blue-green` prepares the inactive color, verifies it, switches routing, and
  retains the previous color as rollback target.
- `canary` requires strictly increasing, unique `stages` ending at `100`. Every
  stage must satisfy the same stabilization and verification policy before the
  next stage.
- `rolling` replaces bounded portions while honoring
  `maxUnavailablePercent`; it does not waive exact source identity or rollback.

The schema validates range and structural requirements. A deterministic adapter
MUST additionally check semantic ordering of canary stages and declared
capability availability.

## Outputs

Planning produces a canonical non-secret plan with an exact `inputHash` and
`planHash`. Execution produces a receipt conforming to
`wellmanifest.deployment-receipt/v1`. The receipt SHOULD include the definition
ID/version, source and binding digests, plan hash, external grant identity,
executor/adapter version, per-stage evidence, activated release, previous
release, resolved active revision and entrypoint, operator-contract smoke
evidence, verification evidence digests, timestamps, and final outcome.

The only allowed final outcomes are:

| Outcome | Meaning |
| --- | --- |
| `verified` | Apply completed and every required origin, public, and content check passed for the exact candidate. |
| `denied` | External authority or exact-plan binding rejected apply before mutation. |
| `preflight_failed` | Required binding, source, capability, twin, or dry-run evidence was absent or red. |
| `applied_unverified` | Mutation happened, but required verification did not prove the candidate. |
| `rolled_back` | Previous release was restored and rollback verification passed; overall deployment remains unsuccessful. |
| `rollback_failed` | Compensation was attempted but could not be completed or verified. |
| `needs_human` | Safe automated progress ended and an authorized human must decide the next action. |

The receipt MUST retain `ok: false` semantics for every outcome except
`verified`, even if rollback itself succeeded.

## Errors

Implementations SHOULD expose stable adapter-specific error codes while mapping
them to the outcomes above. At minimum they must distinguish invalid schema,
unknown fields, stale source, stale binding, missing capability, unevaluable
preflight, stale plan hash, missing/invalid grant, apply failure, origin/public
verification failure, content mismatch, rollback failure, and secret leakage.

An unevaluable required check fails closed. Errors MUST include a non-secret
reason and evidence reference; they MUST NOT copy credential values or local
absolute paths. No ordinary error code is currently part of the language's
stable public catalog; adapters own their codes and document their mapping.

## Examples

### Project definition

The first `examples` entry in the schema is an atomic production website
release. It demonstrates the important distinction between a logical source and
binding versus environment-specific details:

```json
{
  "$schema": "https://wellmanifest.dev/schemas/deployment/v1",
  "schema": "wellmanifest.deployment/v1",
  "id": "docs.production",
  "version": "1.0.0",
  "environment": "production",
  "source": {
    "ref": "workspace:docs",
    "repository": "https://github.com/example/docs",
    "revision": "1111111111111111111111111111111111111111",
    "artifactDigest": "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "entrypoint": "public/index.html"
  },
  "target": {
    "bindingRef": "docs-production",
    "bindingDigest": "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  }
}
```

The shortened fragment is intentionally not a standalone valid document; use
the complete schema example as the copyable baseline.

### Mapping to `redeploy`

A `redeploy` adapter may map `strategy.type` to its existing patterns:

| Deployment DSL | `redeploy` experience reused | Required strengthening at the adapter boundary |
| --- | --- | --- |
| `atomic` | plan/apply plus release activation | Resolve exact binding and activate immutable release, not mutable active-dir sync. |
| `blue-green` | `blue_green` | Bind routing switch and both colors to the plan hash; verify content before and after switch. |
| `canary` | `canary` stages | Require ordered stages, per-stage receipts, and stop/rollback on any red verification. |
| rollback policy | `rollback_on_failure` and step rollback commands | Prefer previous-release activation; report `rolled_back`/`rollback_failed` honestly. |

The adapter MAY consume existing `detect → plan → apply` capabilities, health
checks, timeouts, and retry limits. It MUST NOT accept a raw host from the
project definition, silently enable LLM self-healing during an authorized plan,
or change the plan after the grant. A healed or regenerated plan requires a new
hash and fresh external grant.

### Optional adoption profile for addressable updates

Projects can combine the existing deployment contract with Dockuri, Forge and
UrtLog. The Heyasa reference package lives in
`heyasa/forge/packages/forge_update_operations`. Its local pilot exercises
verified activation, rejection of altered bytes and recovery after failed
read-back. The OQLLM Status controller on Orin is a device example of the same
separation between plan and apply.

| Boundary | Evidence |
| --- | --- |
| Operation | Versioned Dockuri URIs for planning and activation. The schedule calls the declared activation URI with a trusted target binding. |
| Artifacts | Forge captures a full Git commit. The selected files are bound by repository, commit, repository-relative path and SHA-256. This applies to shell scripts, Python, JavaScript, APX manifests and configuration. |
| Authority | Resolve the target, record the current running revision and produce the canonical deployment plan. A separate trusted controller grants the exact deployment `planHash`. |
| Before activation | Recheck the running revision and selected artifact bytes under the target lock. Persist the UrtLog event for the validated plan before an effectful step. |
| After activation | Read the running revision and artifact identity, verify health and check them against the plan. If compensation runs, verify the restored revision. Keep the deployment receipt and UrtLog run ID linked. |

The deployment receipt remains the authoritative result for a deployment. Link
it to the UrtLog record so operators can query the operation URI, execution
time, plan hash, artifact URNs and outcome. Do not put secrets, command output
or private target configuration in the event metadata. If the pre-effect
audit write fails, stop before activation. If an audit write fails after
activation, retain the target journal and reconcile against actual state
before retrying.

#### First adoption in `semcod/redeploy`

Start with an exact fixture and `redeploy run SPEC --plan-only`. Record the
normalized plan and preflight evidence. For a later isolated apply, bind the
generated steps and compensation to the deployment `planHash`, and resolve
the host through the existing device inventory. Keep the current executor for
apply and rollback. Add the UrtLog binding around those calls and verify the
deployed artifact revision along with health. A healthy response from the
wrong revision fails the check.

The first acceptance set includes a healthy candidate, a mismatched artifact
stopped before activation, a failed post-activation probe with verified
rollback, and an unavailable audit sink stopped before the first effect.
This profile is an adoption option for executors. Use the existing
[URIprocess packaging standard](https://github.com/wellmanifest/uriprocess)
for a portable process bundle and keep application manifests compatible with
[Wellmanifest APX](https://github.com/wellmanifest/apx).

### Design provenance

The contract follows the immutable
[`wellmanifest/dsl` kernel](https://github.com/wellmanifest/dsl/tree/550e5f441c709e15f2679c1af151352d1eba2f1e),
reuses rollout patterns from
[`semcod/redeploy`](https://github.com/semcod/redeploy/tree/d9c7dd873cd2cedb6bb082bf2757661f4f3f3da9),
and incorporates the exact-binding and rollback lessons recorded in
[`subactor/platform`](https://github.com/subactor/platform/tree/272fab648a9fb55e54e280fdd895e3f53521dbe2).

`deploy-running-attestable` records a full day of measured operation in that
fleet on 2026-09-09. Every gate there acts at the commit or pull-request
boundary; nothing observes what is running. Measured that day: a service ran
four hours on a command a merged change had superseded, an executor ran a
revision two merges behind while its own fix sat in the default branch, and a
session hit a defect that had been fixed five minutes earlier. Deployment
receipts were produced and parsed, but no consumer compared them to the merged
head, so each drift was rediscovered as a fresh defect. Three separate
investigations that day diagnosed problems that no longer existed, in every case
because a source artifact was read instead of the running one.

### Release-slot and safe-activation sub-contracts (`slotkit` companion schemas)

Runtime libraries (`semcod/slotkit`) and edge/station agents (`heyasa/heyasa`,
`heyasa/heyasa-lab`, `maskservice/bootloader`) adopt four companion JSON Schemas
alongside `deployment.schema.json`:

- [`schemas/slot-manifest.schema.json`](../schemas/slot-manifest.schema.json)
  (`wellmanifest.slot-manifest/v1`) — offline wheelhouse/artifact set binding
  `sourceSha`, semantic `version`, SHA-256 per file, optional monotonic `serial`
  and `keyEpoch`, and optional Ed25519 / Minisign / DSSE signature metadata.
- [`schemas/activation-journal.schema.json`](../schemas/activation-journal.schema.json)
  (`wellmanifest.activation-journal/v1`) — crash-safe slot switch journal
  enforcing `ok: false` whenever `phase` is `activating`, `rolled-back`, or
  `rollback-failed`, plus active process startup attestation (`pid`, `prefix`,
  `startTicks`).
- [`schemas/attempt-singleflight.schema.json`](../schemas/attempt-singleflight.schema.json)
  (`wellmanifest.attempt-singleflight/v1`) — durable singleflight attempt record
  and bounded circuit-breaker state (`consecutiveFailures`, `cooldownUntilEpoch`).
- [`schemas/update-status.schema.json`](../schemas/update-status.schema.json)
  (`wellmanifest.update-status/v1`) — credential-free operator status projection
  mapping typed failure codes to actionable recovery instructions.

## Optional Automation Policy (Autoupdate & Autodeployment)

Repositories adopting `wellmanifest.deployment/v1` may declare an optional
`automation` block inside `deployment.json` to make autoupdate and
autodeployment explicit, auditable, and bounded instead of ad-hoc host timers:

- `mode`: `manual` | `auto-update-pull` (hosts pull verified releases) |
  `auto-deploy-push` (a controller pushes verified releases).
- `trigger`: `manual` | `validator-merge-receipt` | `schedule` (requires
  `scheduleSeconds` between `60` and `86400`).
- `requireValidatorAttestation`: MUST be `true` whenever `mode` is
  `auto-update-pull` or `auto-deploy-push`. A raw `git push` never grants
  deployment authority; activation requires an independent
  `wellmanifest/validation-attestation` / `wellmanifest/merge` receipt.
- `fleetTargets`: explicit heterogeneous runtime bindings (`systemd`,
  `docker-compose`, `plesk`, `edge-slot`, `kubernetes`) and `driftPolicy`
  (`alert` | `reconcile`).
- `guards`: host safety fences (`maxLoadRatio`, `minFreeDiskBytes`, and
  `rollbackOnHealthFail: true`) so automated rollouts defer under CPU/disk
  exhaustion and roll back automatically on failed post-activation verification.
- Hardware/MCU firmware flashing remains strictly separated under
  `wellmanifest/semver` (`SEMVER-018`) and `schemas/firmware-flash-policy.schema.json`.
- Canary examples for multi-node fleets are maintained in
  [`schemas/automation.cases.json`](../schemas/automation.cases.json).

### Service Update & Restart Companion (`wellmanifest.service-update-policy/v1`)

To prevent split-brain between integrated package code changes and live host or
container services (including stale container/qualification pins and shared
journal corruption), services auto-updated or restarted from repository updates
SHOULD declare a companion policy conforming to
[`schemas/service-update-policy.schema.json`](../schemas/service-update-policy.schema.json)
and the normative rules in [`SERVICE_UPDATE.md`](SERVICE_UPDATE.md). Canary valid
and invalid fixtures are maintained in
[`schemas/service-update-policy.cases.json`](../schemas/service-update-policy.cases.json).
