variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "github_repository" {
  description = "Repository portion of the GitHub OIDC subject, OWNER@OWNER_ID/REPO@REPO_ID or legacy OWNER/REPO."
  type        = string

  validation {
    condition     = can(regex("^([A-Za-z0-9-]+@[0-9]+/[A-Za-z0-9_.-]+@[0-9]+|[A-Za-z0-9-]+/[A-Za-z0-9_.-]+)$", var.github_repository))
    error_message = "Use the exact repository identifier from the GitHub OIDC subject."
  }
}

variable "create_github_provider" {
  description = "Set to false to use the GitHub OIDC provider already registered in this AWS account."
  type        = bool
  default     = true
}

variable "deployment_policy_arn" {
  description = "Existing IAM managed policy authorizing the EKS and VPC deployment. State permissions are granted separately."
  type        = string
}
