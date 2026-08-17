---
name: tf-plan
description: Run terraform plan and analyze the output for risks. Use before applying any infrastructure changes.
allowed-tools: Bash, Read, Grep
disable-model-invocation: true
---

Run `terraform -chdir=terraform plan -no-color` and analyze the output.

Use `-chdir` rather than `cd terraform && ...` — `cd` changes the session's
persistent working directory for every subsequent command (including hook
and statusLine subprocess spawning), which causes them to fail looking up
their own relative script paths. `-chdir` keeps the shell's cwd at the
project root throughout.

Summarize:
- [ ] How many resources will be added, changed, or destroyed
- [ ] Any potential issues or risks (e.g., resource replacements, security group changes, data loss)
- [ ] Estimated blast radius

If the plan fails, diagnose the error and suggest a fix.
