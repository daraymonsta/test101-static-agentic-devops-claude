---
name: tf-destroy
description: Safely destroy Terraform-managed AWS infrastructure, with a plan review and explicit user confirmation before anything is deleted.
allowed-tools: Bash, Read, AskUserQuestion
disable-model-invocation: true
---

Note: `.claude/hooks/pre-tool-guard.sh` hard-blocks any Bash command whose text
contains `terraform destroy` or `terraform apply` combined with `-auto-approve`,
regardless of where the command comes from (including this skill). Do not try
to run either of those forms — they will always be blocked. Instead, use a
saved destroy plan applied with a piped confirmation, which is also a more
correct "safe destroy" flow than a blind auto-approve would be.

Steps:

1. Run `terraform -chdir=terraform plan -destroy -no-color -out=destroy.tfplan`
   and show the user what will be destroyed (resource count, names/IDs,
   anything irreversible like S3 bucket contents). Use `-chdir`, not
   `cd terraform && ...` — `cd` changes the session's persistent working
   directory for every subsequent command (including hook and statusLine
   subprocess spawning), which causes them to fail looking up their own
   relative script paths.
2. Use AskUserQuestion to get explicit confirmation to proceed. If the user
   declines, stop here — do not apply the plan. Delete `terraform/destroy.tfplan`
   before stopping.
3. If confirmed, apply the saved plan with a piped "yes" (no `-auto-approve`,
   no literal `terraform destroy`):
   `printf 'yes\n' | terraform -chdir=terraform apply -no-color destroy.tfplan`
4. Verify: confirm the S3 bucket and CloudFront distribution no longer exist
   (e.g. `terraform show` should be empty, or check via `aws s3 ls` /
   `aws cloudfront get-distribution` — expect "NoSuchBucket" / "NoSuchDistribution").
5. Clean up the plan file: `rm terraform/destroy.tfplan`.
6. Report what was destroyed and the verification result.

If any step fails, stop and report the error — do not retry automatically.
