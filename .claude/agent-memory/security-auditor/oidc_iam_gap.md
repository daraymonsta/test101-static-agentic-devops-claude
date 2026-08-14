---
name: oidc-iam-gap
description: The GitHub OIDC provider and deploy IAM role are not defined anywhere in terraform/, contradicting CLAUDE.md's stated architecture
metadata:
  type: project
---

As of 2026-08-14, `terraform/` contains only providers.tf, main.tf, outputs.tf, variables.tf, backend.tf.
There is no `aws_iam_openid_connect_provider`, `aws_iam_role`, `aws_iam_role_policy`, or
`aws_iam_policy` resource anywhere in the Terraform code, even though CLAUDE.md's "Architecture"
section states the project provisions a "GitHub OIDC provider + IAM role for keyless CI/CD auth".

The GitHub Actions workflow (`.github/workflows/deploy.yml`) assumes a role
`arn:aws:iam::533267262133:role/github-actions-deploy` already exists, but since it's not in
Terraform, its trust policy (sub claim scoping to repo/branch, aud condition) and permissions
(least privilege vs wildcard) cannot be verified from code — it's unmanaged/drifted infra.

**Why:** This is the single biggest recurring finding in security audits of this repo. Flag it as
CRITICAL every time until an `oidc.tf` (or similar) is added defining the provider + role + scoped
policy, per the `/scaffold-cicd` skill described in CLAUDE.md.

**How to apply:** In future audits, always check for IAM/OIDC resources in terraform/ first. If still
absent, repeat this finding. If present, verify: trust policy conditions restrict
`token.actions.githubusercontent.com:sub` to `repo:<owner>/<repo>:ref:refs/heads/main` (not `repo:*`
or a wildcard branch), `aud` = `sts.amazonaws.com`, and the role's policy resources are scoped to the
specific S3 bucket ARN and specific CloudFront distribution ARN (no `"Resource": "*"`).
