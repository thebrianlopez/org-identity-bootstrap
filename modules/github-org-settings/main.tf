resource "github_organization_settings" "this" {
  billing_email = var.billing_email

  # Repository creation: only admins can create repos by default
  default_repository_permission          = "read"
  members_can_create_repositories        = false
  members_can_create_public_repositories = false
  members_can_create_private_repositories = false

  # Security defaults applied to all new repositories
  advanced_security_enabled_for_new_repositories               = var.enable_advanced_security
  dependency_graph_enabled_for_new_repositories                = true
  dependabot_alerts_enabled_for_new_repositories               = true
  dependabot_security_updates_enabled_for_new_repositories     = true
  secret_scanning_enabled_for_new_repositories                 = true
  secret_scanning_push_protection_enabled_for_new_repositories = true

  # Merge strategy: require PRs, no force-push to default branch
  has_organization_projects = true
  has_repository_projects   = true
}

resource "github_organization_ruleset" "default_branch" {
  name        = "default-branch-protection"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion = true

    pull_request {
      required_approving_review_count   = var.required_approvals
      require_code_owner_review         = false
      dismiss_stale_reviews_on_push     = true
      require_last_push_approval        = false
    }

    required_linear_history = var.require_linear_history

    required_status_checks {
      strict_required_status_checks_policy = true

      dynamic "required_check" {
        for_each = var.required_status_checks
        content {
          context        = required_check.value
          integration_id = 0
        }
      }
    }
  }
}
