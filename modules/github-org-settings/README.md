# github-org-settings

Manages GitHub organization security defaults and default-branch protection as code. Prevents the config drift that happens when org settings are managed through the UI.

## What it enforces

**Organization level:**
- Members cannot create repos (admin-only repo creation)
- Secret scanning enabled for all new repos by default
- Dependabot alerts and security updates enabled by default
- Push protection enabled for all new repos (blocks credential commits)

**Default branch (via org ruleset):**
- Deletion blocked
- Required PR reviews before merge
- Stale reviews dismissed on new push
- Required status checks (CI must pass)
- Linear history enforced (no merge commits)

## Why org rulesets over branch protection rules

GitHub org rulesets apply automatically to every new repo in the org -- you don't need to configure protection per repo. Branch protection rules are repo-scoped and require manual setup for each new repo. For a new org with dozens of future repos, org rulesets are the correct scope.

## Usage

```hcl
module "github_org" {
  source = "github.com/thebrianlopez/org-identity-bootstrap//modules/github-org-settings"

  billing_email = "ops@my-org.com"

  required_approvals     = 1
  require_linear_history = true
  required_status_checks = ["ci / test", "ci / lint"]
}
```

Required GitHub provider configuration:

```hcl
provider "github" {
  owner = "my-org"
  token = var.github_token  # needs org admin scope
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `billing_email` | string | -- | Org billing email |
| `enable_advanced_security` | bool | `false` | GHAS for all new repos (requires license) |
| `required_approvals` | number | `1` | Approvals before merge |
| `require_linear_history` | bool | `true` | No merge commits |
| `required_status_checks` | list(string) | `[]` | Required CI check names |

## Outputs

| Name | Description |
|------|-------------|
| `ruleset_id` | Default branch ruleset ID |
