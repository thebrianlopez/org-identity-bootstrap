# aws-github-oidc

Provisions the AWS-side of GitHub Actions OIDC federation: an IAM OIDC provider and a role GitHub Actions can assume without a stored access key.

## How it works

GitHub's OIDC provider (`token.actions.githubusercontent.com`) issues a signed JWT per workflow run. The JWT contains claims about the repo, branch, workflow, and environment that triggered it. This module registers that provider in IAM and creates a role whose trust policy validates those claims.

The trust policy enforces two conditions on every `sts:AssumeRoleWithWebIdentity` call:

1. **`aud = sts.amazonaws.com`** -- confirms the token was issued for AWS, not another OIDC consumer
2. **`sub` match** -- confirms the caller is one of the allowed repos (e.g. `repo:my-org/infra:ref:refs/heads/main`)

The `sub` condition uses `StringLike` with a wildcard (`repo:my-org/infra:*`) so the same role works for both branch pushes and pull requests. To restrict to main-only, use `StringEquals` with `repo:my-org/infra:ref:refs/heads/main`.

**One OIDC provider per account.** AWS enforces this. If you have multiple roles for different repos, create one `aws_iam_openid_connect_provider` and reference its ARN in all role trust policies. This module creates the provider -- subsequent roles can reference the output `oidc_provider_arn` instead.

## Usage

```hcl
module "aws_oidc" {
  source = "github.com/thebrianlopez/org-identity-bootstrap//modules/aws-github-oidc"

  role_name    = "github-actions-deploy"
  github_org   = "my-org"
  github_repos = ["my-org/infra", "my-org/app"]

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
  ]

  tags = {
    env     = "prod"
    managed = "terraform"
  }
}
```

GitHub Actions workflow side:

```yaml
permissions:
  id-token: write
  contents: read

steps:
  - uses: aws-actions/configure-aws-credentials@v4
    with:
      role-to-assume: ${{ vars.AWS_ROLE_ARN }}
      aws-region: us-east-1
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `role_name` | string | -- | IAM role name |
| `github_org` | string | -- | GitHub org name (documentation) |
| `github_repos` | list(string) | -- | Repos in `org/repo` format |
| `managed_policy_arns` | list(string) | `[]` | Policies to attach |
| `max_session_duration` | number | `3600` | Max session in seconds |
| `thumbprint_list` | list(string) | GitHub thumbprints | OIDC provider TLS thumbprints |
| `tags` | map(string) | `{}` | Resource tags |

## Outputs

| Name | Description |
|------|-------------|
| `role_arn` | ARN to set as a GitHub Actions variable |
| `role_name` | IAM role name |
| `oidc_provider_arn` | Reuse for additional roles in this account |
