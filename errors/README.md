# Error catalog

This repository defines a contract and runs no deployment, so it has no runtime
errors of its own. The catalog lists the code that its own CI and container
return. Codes of other tools stay in their repositories:
[`DSL-*`](https://github.com/wellmanifest/dsl) and
[`GOV-*`](https://github.com/wellmanifest/new-project).

| Code | Returned by | Meaning |
| --- | --- | --- |
| `DSL-MANIFEST-001: unsupported immutable manifest schema` | `.github/workflows/ci.yml`, `Dockerfile` | `$schema` in `dsl-manifest.json` names a wellmanifest/dsl revision that is not on the allowlist. |

## DSL-MANIFEST-001: unsupported immutable manifest schema

The CI job and the container each keep an allowlist of DSL revisions. Both stop
with exit code 1 when the manifest names another one.

1. Check that the revision in `$schema` is a published commit of wellmanifest/dsl.
2. In an infrastructure ticket, add the revision to both allowlists: the `case`
   in `.github/workflows/ci.yml`, and an `ADD` line with a profile in `Dockerfile`.
   Fetch the complete `src` directory, because the checker has several modules.
3. In an integration ticket, change `$schema` in `dsl-manifest.json`. If the new
   revision requires new fields, `.governance/render_dsl_manifest.py` needs the
   same change first in a governance ticket.
4. Verify with `docker compose run --rm conformance`. It must print `DSL-PASS`.

Do not remove the allowlist or replace the commit with a branch name.
