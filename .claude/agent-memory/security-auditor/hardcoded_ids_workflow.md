---
name: hardcoded-ids-workflow
description: AWS account ID, IAM role ARN, S3 bucket name, and CloudFront distribution ID are hardcoded in .github/workflows/deploy.yml
metadata:
  type: project
---

`.github/workflows/deploy.yml` hardcodes (as of 2026-08-14):
- AWS account ID `533267262133` and role ARN `arn:aws:iam::533267262133:role/github-actions-deploy` (line ~24)
- S3 bucket name `pravinmishradmi-site-production` (line ~29)
- CloudFront distribution ID `E3V6O6MRE2E21P` (line ~42)

**Why:** These values live outside `terraform/`, so a security-auditor scoped strictly to
`terraform/` will miss them. The task/checklist item "no hardcoded credentials, ARNs, or account IDs
in code" should be interpreted to include CI/CD workflow files, since CLAUDE.md treats
`.github/workflows/` as part of this project's IaC surface. See [[oidc-iam-gap]] — these same
identifiers should instead come from Terraform outputs feeding GitHub Actions repo variables/secrets.

**How to apply:** Always check `.github/workflows/*.yml` in addition to `terraform/*.tf` when auditing
this repo for hardcoded identifiers, even if only asked to review "the terraform/ directory" —
call it out as a related/adjacent finding.
