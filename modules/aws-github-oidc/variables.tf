variable "role_name" {
  type        = string
  description = "Name of the IAM role GitHub Actions will assume."
}

variable "github_org" {
  type        = string
  description = "GitHub organization name. Used for documentation only -- scope is enforced via github_repos."
}

variable "github_repos" {
  type        = list(string)
  description = "List of GitHub repos in 'org/repo' format allowed to assume this role. Supports wildcard branches via the sub claim pattern 'repo:org/repo:*'."
  # Example: ["my-org/infra", "my-org/app"]
}

variable "managed_policy_arns" {
  type        = list(string)
  default     = []
  description = "AWS managed or customer-managed policy ARNs to attach to the role."
}

variable "max_session_duration" {
  type        = number
  default     = 3600
  description = "Maximum session duration in seconds (900-43200). Defaults to 1 hour."
}

variable "thumbprint_list" {
  type        = list(string)
  default = [
    "6938fd4d98bab03faadb97b34396831e3780aea1",
    "1c58a3a8518e8759bf075b76b750d4f2df264fcd",
  ]
  description = "TLS certificate thumbprints for token.actions.githubusercontent.com. AWS validates these against the OIDC provider's certificate chain. Defaults to GitHub's current thumbprints."
}

variable "tags" {
  type    = map(string)
  default = {}
}
