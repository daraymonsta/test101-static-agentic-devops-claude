# Security Auditor Memory Index

- [Infra scaffolding state](infra_scaffolding_state.md) — as of 2026-08-14, only S3+CloudFront in TF; no IAM/OIDC .tf, but deploy.yml already hardcodes live role/bucket/CF IDs
- [Recurring findings pattern](recurring_findings.md) — SSE now fixed (2026-08-14); still open: headers policy, versioning, logging, WAF, OIDC not in TF, hardcoded ARNs in workflow, backend not codified, TF/live-infra naming mismatch
