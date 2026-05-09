terraform {
  required_version = ">= 1.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
    github = {
      source  = "integrations/github"
      version = ">= 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "google" {
  project = var.gcp_project_id
}

provider "github" {
  owner = var.github_org
}

# --- AWS: GitHub OIDC provider + deploy role ---

module "aws_oidc" {
  source = "../../modules/aws-github-oidc"

  role_name    = "github-actions-deploy"
  github_org   = var.github_org
  github_repos = ["${var.github_org}/infra"]

  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]

  tags = local.tags
}

# --- GCP: Workload Identity pool + service account ---

module "gcp_wif" {
  source = "../../modules/gcp-workload-identity"

  project_id         = var.gcp_project_id
  pool_id            = "github-pool"
  github_org         = var.github_org
  service_account_id = "github-actions"

  roles = ["roles/iam.securityReviewer"]
}

# --- GitHub org: security defaults + branch protection ---

module "github_org" {
  source = "../../modules/github-org-settings"

  billing_email          = var.billing_email
  required_approvals     = 1
  require_linear_history = true
  required_status_checks = ["ci / test"]
}

# --- Locals ---

locals {
  tags = {
    managed = "terraform"
    repo    = "${var.github_org}/infra"
  }
}

# --- Variables ---

variable "github_org" {
  type        = string
  description = "GitHub organization name."
}

variable "gcp_project_id" {
  type        = string
  description = "GCP project ID."
}

variable "billing_email" {
  type        = string
  description = "GitHub org billing email."
}

# --- Outputs (set as GitHub Actions variables, not secrets) ---

output "aws_role_arn" {
  value       = module.aws_oidc.role_arn
  description = "Set as GitHub Actions variable AWS_ROLE_ARN."
}

output "gcp_workload_identity_provider" {
  value       = module.gcp_wif.workload_identity_provider
  description = "Set as GitHub Actions variable GCP_WORKLOAD_IDENTITY_PROVIDER."
}

output "gcp_service_account" {
  value       = module.gcp_wif.service_account_email
  description = "Set as GitHub Actions variable GCP_SERVICE_ACCOUNT."
}
