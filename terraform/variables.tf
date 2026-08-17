variable "region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project name, used for resource naming and tagging"
  type        = string
  default     = "rr-test101-claude-prod"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "domain_name" {
  description = "Custom domain name for the site (optional, leave blank to use the CloudFront default domain)"
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "GitHub repository allowed to assume the CI/CD deploy role, in \"owner/repo\" form"
  type        = string
  default     = "daraymonsta/test101-static-agentic-devops-claude"
}
