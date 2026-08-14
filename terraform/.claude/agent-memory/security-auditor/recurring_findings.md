---
name: recurring-findings
description: Security gaps that have recurred across audits of this repo's terraform/ so far — check whether still present each time
metadata:
  type: project
---

Findings observed since the 2026-08-13 audit of main.tf, worth re-checking on
every future pass since they reflect the tf-writer agent's default
scaffolding output rather than one-off mistakes:

1. ~~No S3 server-side encryption configuration~~ — **FIXED as of 2026-08-14**:
   `aws_s3_bucket_server_side_encryption_configuration.site` now present
   (AES256, bucket_key_enabled = true). Drop from future reports.
2. **No CloudFront response headers policy** — still open as of 2026-08-14.
   `aws_cloudfront_distribution.site` default_cache_behavior has no
   `response_headers_policy_id`, so no CSP, X-Frame-Options,
   Strict-Transport-Security, etc. are sent to viewers.
3. **`viewer_certificate.cloudfront_default_certificate = true`** — still open
   as of 2026-08-14. Acceptable only while no custom domain is in use
   (var.domain_name is defined but unused/unwired). Once a custom domain +
   ACM cert is added, minimum_protocol_version should be pinned to
   TLSv1.2_2021. Default cert also caps minimum TLS at TLSv1, out of the
   audit's control until a custom domain + ACM cert is wired in.
4. **No S3 bucket versioning** — still open as of 2026-08-14.
5. **No S3/CloudFront access logging** — still open. No
   `aws_s3_bucket_logging` resource and no `logging_config` block on the
   CloudFront distribution.
6. **No WAF** — still open. No `aws_wafv2_web_acl` / `web_acl_id`.
7. **OIDC/IAM role not codified in Terraform** — still open as of 2026-08-14.
   `terraform/` still has zero IAM/OIDC resources, yet
   `.github/workflows/deploy.yml` already references a live role
   (`arn:aws:iam::533267262133:role/github-actions-deploy`). That role was
   evidently created out-of-band (manually or via console/CLI), which
   violates the repo's own "all infra changes go through Terraform" rule and
   means its trust-policy scoping (repo/branch conditions, wildcards) cannot
   be verified from code.
8. **Hardcoded account ID/ARNs/resource IDs in deploy.yml** — still open:
   account ID `533267262133`, role ARN, S3 bucket name
   `pravinmishradmi-site-production`, and CloudFront distribution ID
   `E3V6O6MRE2E21P` are all hardcoded literals in
   `.github/workflows/deploy.yml` rather than sourced from Terraform outputs
   or repo/environment variables.
9. **Backend bootstrap not codified** — still open. `backend.tf`'s S3+DynamoDB
   block remains commented out; no separate bootstrap config exists to
   create the state bucket/lock table via Terraform, so current state is
   presumably local (unencrypted-at-rest by default, no locking, no
   versioning/MFA-delete on the eventual state bucket).

**New (2026-08-14): naming/identity mismatch between Terraform config and
live infra referenced by CI.** `variables.tf` default `project_name =
"rr-claude-test"` → bucket name would be `rr-claude-test-site`, but
`deploy.yml` syncs to `pravinmishradmi-site-production` and invalidates
distribution `E3V6O6MRE2E21P`. These names don't match anything the current
Terraform config would create. This strongly suggests the live production
S3/CloudFront resources the site actually serves from are **not the ones
managed by this Terraform code** (or the code was renamed/refactored after
the real infra was created without updating variable defaults). Practical
impact: security fixes made in `main.tf` (SSE, OAC, public access block)
may not actually apply to the bucket serving production traffic. Re-check
this every audit — resolve by either importing the real resources into this
config/state or re-pointing the workflow at Terraform outputs.

**Why:** These are the same gaps the tf-writer agent's generated scaffolding
tends to leave out by default (confirmed by reading the actual file, not
assumed). Tracking them here lets future audits quickly tell "still open" vs
"since fixed" without re-deriving from scratch each time.

**How to apply:** On each audit, re-read the current file contents (do not
trust this list blindly — verify against the live .tf files and
`.github/workflows/deploy.yml`) and report status: still-open items stay
MEDIUM/HIGH/CRITICAL per the standard checklist; items that have been fixed
should be dropped from future reports and this memory updated. See
[[infra-scaffolding-state]].
