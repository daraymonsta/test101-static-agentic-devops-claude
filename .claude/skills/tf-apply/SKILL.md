---
name: tf-apply
description: Run terraform apply to create or update AWS infrastructure. Use after reviewing a terraform plan.
allowed-tools: Bash, Read
disable-model-invocation: true
---

Run `terraform -chdir=terraform apply -auto-approve -no-color` and verify the results.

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
