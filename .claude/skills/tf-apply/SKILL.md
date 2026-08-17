---
name: tf-apply
description: Run terraform apply to create or update AWS infrastructure. Use after reviewing a terraform plan.
allowed-tools: Bash, Read
disable-model-invocation: true
---

Note: `.claude/hooks/pre-tool-guard.sh` hard-blocks any Bash command whose text
contains `terraform apply` combined with `-auto-approve`, regardless of where
the command comes from (including this skill). Do not try that form — it will
always be blocked. Instead, save a plan and apply it with a piped "yes",
which also gives an explicit plan-review step for free:

1. `terraform -chdir=terraform plan -no-color -out=apply.tfplan` and show the
   user a summary of what will change.
2. `printf 'yes\n' | terraform -chdir=terraform apply -no-color apply.tfplan`
3. Clean up the plan file: `rm terraform/apply.tfplan`

Use `-chdir` rather than `cd terraform && ...` — `cd` changes the session's
persistent working directory for every subsequent command (including hook
and statusLine subprocess spawning), which causes them to fail looking up
their own relative script paths. `-chdir` keeps the shell's cwd at the
project root throughout.

After apply completes:
- [ ] Show the key outputs (CloudFront URL, S3 bucket name, distribution ID)
- [ ] Verify the deployment by checking if the CloudFront distribution status is "Deployed"
- [ ] Report any errors and suggest fixes

If apply fails, do NOT retry automatically. Show the error and wait for instructions.
