output "workload_identity_provider" {
  value       = google_iam_workload_identity_pool_provider.github.name
  description = "Full provider resource name. Pass to google-github-actions/auth as workload_identity_provider."
}

output "service_account_email" {
  value       = google_service_account.github_actions.email
  description = "Service account email. Pass to google-github-actions/auth as service_account."
}

output "pool_name" {
  value       = google_iam_workload_identity_pool.github.name
  description = "Full pool resource name."
}
