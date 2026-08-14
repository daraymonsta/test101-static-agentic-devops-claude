---
name: baseline-tf-gaps
description: Snapshot of missing security controls in terraform/main.tf as of 2026-08-14, useful to check whether prior findings were remediated
metadata:
  type: project
---

As of 2026-08-14, `terraform/main.tf` gets right: S3 public access block (all 4 flags true),
BucketOwnerEnforced ownership controls, OAC (not legacy OAI) with SigV4 signing, bucket policy scoped
via `AWS:SourceArn` condition to the specific CloudFront distribution, and
`viewer_protocol_policy = "redirect-to-https"`.

Missing at that time (verify still missing before re-reporting):
- No `aws_s3_bucket_server_side_encryption_configuration` for the site bucket
- No `aws_s3_bucket_versioning` for the site bucket
- No `aws_s3_bucket_logging` (S3 access logs) and no CloudFront `logging_config` block — no
  dedicated logs bucket exists either
- No `aws_wafv2_web_acl` attached to the CloudFront distribution (`web_acl_id` unset)
- `viewer_certificate` uses `cloudfront_default_certificate = true` with no
  `minimum_protocol_version` (can't be set with the default cert) — `domain_name` variable is
  defined in variables.tf but unused, suggesting a custom domain + ACM cert was planned but not
  wired up
- No IAM/OIDC resources at all — see [[oidc-iam-gap]]

**Why:** Re-reading the same 5 small .tf files each audit is cheap, but this snapshot lets me quickly
diff "what changed since last time" instead of re-deriving the whole list, and flag genuine
regressions vs. still-open items.

**How to apply:** Re-read the actual files each time (don't trust this list blindly — it decays), but
use it as a checklist of what to specifically verify has/hasn't changed.
