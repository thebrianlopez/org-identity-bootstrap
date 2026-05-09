output "role_arn" {
  value       = aws_iam_role.this.arn
  description = "ARN of the IAM role. Set this as a GitHub Actions variable (not secret) in the repo."
}

output "role_name" {
  value       = aws_iam_role.this.name
  description = "Name of the IAM role."
}

output "oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.github.arn
  description = "ARN of the GitHub OIDC provider. One provider per AWS account -- reuse this ARN for additional roles."
}
