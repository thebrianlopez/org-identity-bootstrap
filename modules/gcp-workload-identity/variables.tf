variable "project_id" {
  type        = string
  description = "GCP project ID where the Workload Identity pool will be created."
}

variable "pool_id" {
  type        = string
  description = "Unique ID for the Workload Identity pool (e.g. 'github-pool'). Lowercase letters, digits, and hyphens only."
}

variable "github_org" {
  type        = string
  description = "GitHub organization name. All repos under this org may exchange tokens; scope further via attribute_condition or per-repo SA bindings."
}

variable "service_account_id" {
  type        = string
  description = "ID of the GCP service account GitHub Actions will impersonate (e.g. 'github-actions'). Must be unique within the project."
}

variable "roles" {
  type        = list(string)
  default     = []
  description = "GCP IAM roles to grant to the service account at the project level. Use least-privilege roles."
  # Example: ["roles/iam.securityReviewer", "roles/storage.objectViewer"]
}
