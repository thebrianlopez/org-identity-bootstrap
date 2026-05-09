# org-identity-bootstrap

Terraform modules for bootstrapping identity federation across GitHub, AWS, and GCP on day one of a new organization. No static credentials anywhere in the pipeline.

## The problem

A new org has three identity systems that need to talk to each other:

```
GitHub Actions ──OIDC token──► AWS STS         (AssumeRoleWithWebIdentity)
GitHub Actions ──OIDC token──► GCP WIF         (exchange for SA token)
GitHub org config              managed as code  (branch protection, secret scanning)
```

The default path is to create IAM users with long-lived access keys, store them as GitHub secrets, and rotate them manually. This pattern fails: keys leak, rotation is skipped, and there is no audit trail of which workflow used which key.

This repo wires the correct pattern: GitHub's built-in OIDC provider issues a short-lived token per workflow run. AWS STS and GCP Workload Identity Federation exchange that token for scoped cloud credentials. No key is ever stored. No rotation is needed. Every assume-role call is logged with the exact repo, branch, and workflow that triggered it.

## Modules

| Module | What it provisions |
|--------|-------------------|
| [`aws-github-oidc`](./modules/aws-github-oidc/) | OIDC provider + IAM role with repo/branch-scoped trust |
| [`gcp-workload-identity`](./modules/gcp-workload-identity/) | WIF pool + provider + service account binding |
| [`github-org-settings`](./modules/github-org-settings/) | Branch protection, secret scanning, and security defaults for all new repos |

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│  GitHub Actions workflow                                 │
│                                                         │
│  permissions:                                           │
│    id-token: write   ◄── required for OIDC              │
│    contents: read                                       │
└────────────────┬────────────────────────────────────────┘
                 │ OIDC JWT (repo, branch, workflow claims)
        ┌────────┴────────┐
        │                 │
        ▼                 ▼
┌───────────────┐  ┌──────────────────┐
│  AWS STS      │  │  GCP WIF         │
│               │  │                  │
│  Validates    │  │  Validates JWT   │
│  JWT against  │  │  against pool    │
│  OIDC provider│  │  provider rules  │
│               │  │                  │
│  Returns STS  │  │  Returns SA      │
│  session creds│  │  access token    │
└───────────────┘  └──────────────────┘
```

**Token lifetime:** AWS STS sessions default to 1 hour. GCP WIF tokens are valid for 1 hour. Neither is stored after the workflow completes.

**Audit trail:** Every `AssumeRoleWithWebIdentity` call appears in AWS CloudTrail with `sourceIdentity` containing the GitHub repo and branch. Every GCP SA impersonation appears in Cloud Audit Logs.

## Quick start

```hcl
module "aws_oidc" {
  source = "github.com/thebrianlopez/org-identity-bootstrap//modules/aws-github-oidc"

  role_name    = "github-actions-deploy"
  github_org   = "my-org"
  github_repos = ["my-org/infra", "my-org/app"]
  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

module "gcp_wif" {
  source = "github.com/thebrianlopez/org-identity-bootstrap//modules/gcp-workload-identity"

  project_id         = "my-gcp-project"
  pool_id            = "github-pool"
  github_org         = "my-org"
  service_account_id = "github-actions"
  roles              = ["roles/iam.securityReviewer"]
}

module "github_org" {
  source = "github.com/thebrianlopez/org-identity-bootstrap//modules/github-org-settings"

  billing_email = "ops@my-org.com"
}
```

See [`examples/bootstrap/`](./examples/bootstrap/) for the complete working example.

## Requirements

- Terraform >= 1.3
- AWS provider >= 5.0
- Google provider >= 5.0
- GitHub provider >= 6.0

## License

MIT
