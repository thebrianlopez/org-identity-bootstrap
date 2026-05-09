output "ruleset_id" {
  value       = github_organization_ruleset.default_branch.id
  description = "ID of the default branch protection ruleset."
}
