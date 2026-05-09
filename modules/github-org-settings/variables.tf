variable "billing_email" {
  type        = string
  description = "Billing contact email for the GitHub organization."
}

variable "enable_advanced_security" {
  type        = bool
  default     = false
  description = "Enable GitHub Advanced Security (code scanning, secret scanning) for all new repos. Requires a GHAS license for private repos."
}

variable "required_approvals" {
  type        = number
  default     = 1
  description = "Number of required approving reviews before a PR can merge to the default branch."
}

variable "require_linear_history" {
  type        = bool
  default     = true
  description = "Require linear commit history (no merge commits) on the default branch. Enforces squash or rebase merge strategies."
}

variable "required_status_checks" {
  type        = list(string)
  default     = []
  description = "List of required CI check names that must pass before merge. Names must exactly match the check context string (e.g. 'ci / test')."
}
