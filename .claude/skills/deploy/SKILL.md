---
name: deploy
description: Sync site files to S3 and invalidate CloudFront cache. Use after terraform apply to push site content live.
allowed-tools: Bash, Read
disable-model-invocation: true
---

Deploy site files to S3 and invalidate CloudFront cache.

Steps:
- [ ] Get terraform outputs: `terraform -chdir=terraform output -json` (use `-chdir`, not `cd terraform && ...`, so the shell's cwd stays at the project root and hook/statusLine script lookups don't break)
- [ ] Sync site files: `aws s3 sync . s3://<bucket> --exclude "terraform/*" --exclude ".git/*" --exclude ".github/*" --exclude "*.md" --exclude ".claude/*" --exclude ".cursor/*" --exclude ".mcp.json" --delete`
- [ ] Invalidate cache: `aws cloudfront create-invalidation --distribution-id <dist-id> --paths "/*"`
- [ ] Report the CloudFront URL and invalidation status

If any step fails, stop and report the error. Do not continue to the next step.
