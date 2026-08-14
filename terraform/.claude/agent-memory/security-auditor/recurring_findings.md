---
name: recurring-findings
description: Security gaps that have recurred across audits of this repo's terraform/ so far — check whether still present each time
metadata:
  type: project
---

Findings observed in the 2026-08-13 audit of main.tf that are worth
re-checking on every future pass, since they reflect the tf-writer agent's
default scaffolding output rather than one-off mistakes:

1. **No S3 server-side encryption configuration** — `aws_s3_bucket.site` has
   no `aws_s3_bucket_server_side_encryption_configuration` resource. Public
   access block and bucket policy are correctly scoped, but encryption at
   rest is not enabled.
2. **No CloudFront response headers policy** — `aws_cloudfront_distribution.site`
   has no `response_headers_policy_id`, so no CSP, X-Frame-Options,
   Strict-Transport-Security, etc. are sent to viewers.
3. **`viewer_certificate.cloudfront_default_certificate = true`** — acceptable
   only while no custom domain is in use (var.domain_name is defined but
   unused/unwired). Once a custom domain + ACM cert is added, minimum_protocol_version
   should be pinned to TLSv1.2_2021.
4. **No S3 bucket versioning** — best-practice gap, not blocking.

**Why:** These are the same gaps the tf-writer agent's generated scaffolding
tends to leave out by default (confirmed by reading the actual file, not
assumed). Tracking them here lets future audits quickly tell "still open" vs
"since fixed" without re-deriving from scratch each time.

**How to apply:** On each audit, re-read the current file contents (do not
trust this list blindly — verify against the live .tf files) and report
status: still-open items stay MEDIUM/HIGH per the standard checklist; items
that have been fixed should be dropped from future reports and this memory
updated. See [[infra-scaffolding-state]].
