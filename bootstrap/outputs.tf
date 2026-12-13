output "aws_role_arn" {
  description = "Set the AWS_ROLE_ARN GitHub Actions variable to this role."
  value       = aws_iam_role.github.arn
}

output "tf_state_bucket" {
  description = "Set the TF_STATE_BUCKET GitHub Actions variable to this bucket."
  value       = aws_s3_bucket.state.id
}

output "aws_region" {
  description = "Set the AWS_REGION GitHub Actions variable to this region."
  value       = var.aws_region
}
