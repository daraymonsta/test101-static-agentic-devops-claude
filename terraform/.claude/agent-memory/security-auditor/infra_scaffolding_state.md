---
name: infra-scaffolding-state
description: Current state of terraform/ scaffolding (which files/resources exist) as of last audit, to avoid false "missing IAM audit" confusion
metadata:
  type: project
---

As of 2026-08-14 (re-confirmed, unchanged from 2026-08-13), `terraform/`
contains only main.tf, variables.tf, providers.tf, backend.tf, outputs.tf —
S3 (private, OAC-based) + CloudFront distribution only. No IAM roles, no
GitHub OIDC provider/trust policy, no CI/CD IAM files exist yet (CI/CD has
not been scaffolded via `/scaffold-cicd`). backend.tf's S3/DynamoDB
remote-state block is intentionally commented out pending bootstrap.

However, `.github/workflows/deploy.yml` already exists and is *not* just a
placeholder — it references a live IAM role ARN, live S3 bucket name, and
live CloudFront distribution ID, none of which correspond to what the
current Terraform config would produce (see naming-mismatch note in
[[recurring-findings]]). So while IAM/OIDC is absent from Terraform, it is
NOT absent from the deployed environment — the two-phase rollout assumption
(no IAM findings until `/scaffold-cicd` runs) needs a caveat: check
`.github/workflows/` too, since it can get ahead of the Terraform scaffolding.

**Why:** The project's CLAUDE.md documents a two-phase rollout — Terraform
scaffolding first (`/scaffold-terraform`), CI/CD + OIDC IAM role second
(`/scaffold-cicd [aws-account-id]`). Absence of IAM/OIDC resources is expected
at this stage, not a gap to flag as CRITICAL.

**How to apply:** When auditing, do not report "no IAM policy found" as a
finding if no IAM/OIDC files exist in the directory — instead note it's out of
scope until `/scaffold-cicd` runs, and re-check IAM/OIDC scoping (repo/branch
conditions, no wildcards) once those files appear. Re-verify this memory each
audit since scaffolding state changes over time — check `Glob *.tf` first
rather than trusting this snapshot blindly. See [[recurring-findings]].
