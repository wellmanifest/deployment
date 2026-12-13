# CI-Gated SSH Transport & Least-Privilege Host Filesystem Ownership

Companion normative specification to [`DEPLOYMENT.md`](DEPLOYMENT.md) defining
fail-closed transport, credential-lease, and filesystem ownership controls for
multi-tenant hosts (including Plesk virtual hosts and containerized backends).

## 1. No direct `LLM + ssh` (`deploy-ssh-orchestrated-not-direct-llm`)

Coding and operational LLMs MUST NOT open ad-hoc direct `ssh`, `scp`, or `rsync`
sessions (especially `root@`) against production hosts. Every remote host
inspection or mutation MUST traverse an auditable `LLM + cotutorial` orchestrator
pipeline bound to `uritime.contract-mandate/v1` and a short-lived Lockerless
`OperationLease`, mirroring CI branch protection:

1. **Probe (read-only)** — Execute non-mutating diagnostics first (for example
   `plesk repair fs -n`, `nginx-config -t`, `apache2ctl -t`).
2. **Plan (`CONTRACT` + `planHash`)** — Compile the canonical, secret-free plan
   and bind `resources.allowed_uri_patterns`, `allowed_effects`, `max_risk_class`,
   and `allowed_credential_refs`.
3. **Gate (policy + human/TellMesh boundary)** — Deterministic transport and
   filesystem checks fail closed on unsafe SSH flags, world-writable modes, or
   suppressed errors (`|| true`); mutating `write` / `root` / `deploy` steps pause
   for an independent TellMesh / human approval (`tmrcpt1.` / `dec_<16hex>`).
4. **Lease (`OperationLease`)** — Request an ephemeral Lockerless lease
   (`ttl` 60–120 s) in-memory at execution time; never expose static private keys
   (`~/.ssh/id_*`) in LLM context, chat transcripts, or command arguments.
5. **Apply (hardened transport)** — Invoke SSH/SCP strictly with:
   - `BatchMode=yes`
   - `IdentitiesOnly=yes`
   - `StrictHostKeyChecking=yes` (or pinned `accept-new`)
   - `ForwardAgent=no`
   - `PermitLocalCommand=no`
   Forbid `StrictHostKeyChecking=no`, `UserKnownHostsFile=/dev/null`, and
   `sshpass`.
6. **Verify + Receipt** — Re-run independent read-only probes after mutation
   and record per-actor provenance (`awaiting_human -> approved -> deployed ->
   verified`) in the UriBus / receipt trail.

## 2. Least-privilege host filesystem ownership (`deploy-fs-ownership-least-privilege`)

Synchronizing code or mounting containers directly as `root`, `www-data`, or a
developer UID corrupts multi-tenant webroot permissions and triggers security
breach warnings (`plesk repair fs` `[ERROR]` / `[INFO]`):

- **Preserve tenant UID/GID on sync:** Never run `rsync -a` / `-o` / `-g` / `-p`
  as root or across differing UID namespaces directly into `/var/www/vhosts/`
  or `httpdocs/`. Use subscription-user API upload or
  `rsync -rlzt --no-owner --no-group --no-perms --omit-dir-times` into staged
  immutable releases (`deploy-release-based`).
- **Forbid unsafe permissions & wrong owners:** Never create world-writable files
  or directories (`0777`, `0666`, `o+w`), owner-unreadable files, or `chown
  root` / `chown www-data` inside tenant docroots (Plesk requires
  `<sub_user>:psaserv` `0750` on `httpdocs/` and `<sub_user>:psacln`
  `0755`/`0644` inside).
- **Isolate container mounts from vhost roots:** Keep Docker Compose projects,
  bind mounts, and container volumes under dedicated host service roots (for
  example `/opt/<service>`) or named Docker volumes rather than inside
  `/var/www/vhosts/<domain>/`, and expose them over loopback behind the host
  reverse proxy.
- **Scale ingress limits alongside tenant count:** Hosts serving 100+ domains
  MUST raise nginx `LimitNOFILE` / `worker_rlimit_nofile` explicitly before
  descriptor exhaustion.
- **Fail closed on repair & reconfiguration:** Never mask `plesk repair` or
  `httpdmng` / `nginx-config -t` failures with `|| true`. Verify clean check
  output before reloading `apache2` and `nginx`.

## 3. Automated Probe & Fail2Ban Self-Lockout Guardrails (`deploy-probe-origin-circuit-breaker`)

Passive multi-domain verification and security probes sharing a single
underlying Plesk or reverse-proxy origin IP MUST NOT exhaust WAF/ModSecurity or
Fail2Ban jails and lock out the operator workstation:

- **Throttle per resolved origin IP (`<= 1.0 QPS` default):** Rate-limit HTTP
  and dotfile probes by resolved origin IP rather than hostname alone so 100+
  vhosts on one server never multiply burst concurrency.
- **Enforce `OriginCircuitBreaker`:** Immediately trip and halt remaining
  probes against an origin after consecutive `Connection refused` (`Errno 111`)
  errors (`>= 2`) or repeated WAF `HTTP 403`/`429` rejections (`>= 5`), raising
  a `PT-WAF-001` alert instead of continuing through the target list.
- **Avoid unauthorized dotfile fuzzing on WAF-protected origins:** Use
  WAF-safe passive mode (`--skip-sensitive-paths`) unless dotfile testing is
  explicitly scoped, and recover cleanly via `fixplesk rescue triage` +
  `fixplesk rescue unban` from KVM/console before resuming orchestrated
  `cotutorial` runs.
