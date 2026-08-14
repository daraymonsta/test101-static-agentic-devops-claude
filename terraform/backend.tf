# ---------------------------------------------------------------------------
# Remote state backend (S3 + DynamoDB locking)
# ---------------------------------------------------------------------------
#
# Bootstrap order:
#   1. Leave this block commented out and run `terraform init` / `terraform apply`
#      to create the state bucket and lock table (e.g. via a separate bootstrap
#      config, or run once with local state).
#   2. Once the S3 bucket and DynamoDB table exist, uncomment the block below
#      and fill in the bucket name, key, region, and dynamodb_table.
#   3. Run `terraform init -migrate-state` to move local state into S3.
#
# terraform {
#   backend "s3" {
#     bucket         = "rr-claude-test-tfstate"
#     key            = "rr-claude-test/terraform.tfstate"
#     region         = "eu-west-1"
#     dynamodb_table = "rr-claude-test-tf-lock"
#     encrypt        = true
#   }
# }
