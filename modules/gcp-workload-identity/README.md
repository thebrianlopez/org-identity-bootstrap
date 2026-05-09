# gcp-workload-identity

Provisions the GCP-side of GitHub Actions federation: a Workload Identity pool, a GitHub OIDC provider, a service account, and the IAM binding that allows the GitHub org to impersonate it.

## How it works

GCP Workload Identity Federation allows external identities (GitHub's OIDC tokens) to impersonate a GCP service account without a service account key. The flow:

1. GitHub Actions requests an OIDC token from GitHub (`id-token: write` permission)
2. The `google-github-actions/auth` action sends that token to GCP's STS endpoint
3. GCP validates the token against the registered OIDC provider
4. The `attribute_condition` (`repository_owner == 'my-org'`) is evaluated -- tokens from other orgs are rejected
5. GCP issues a short-lived access token scoped to the service account
6. Subsequent GCP API calls use that token -- no key file is involved at any point

**Scoping tradeoffs:**

This module binds at the `repository_owner` level (all repos in the org can impersonate the SA). For tighter scoping, replace the `principalSet` member with a `attribute.repository`-scoped principal:

```
principalSet://iam.googleapis.com/{pool}/attribute.repository/my-org/specific-repo
```

Or use `google_service_account_iam_member` per repo for maximum isolation.

## Usage

```hcl
module "gcp_wif" {
  source = "github.com/thebrianlopez/org-identity-bootstrap//modules/gcp-workload-identity"

  project_id         = "my-gcp-project"
  pool_id            = "github-pool"
  github_org         = "my-org"
  service_account_id = "github-actions"

  roles = [
    "roles/iam.securityReviewer",
    "roles/storage.objectViewer",
  ]
}
```

GitHub Actions workflow side:

```yaml
permissions:
  id-token: write
  contents: read

steps:
  - uses: google-github-actions/auth@v2
    with:
      workload_identity_provider: ${{ vars.GCP_WORKLOAD_IDENTITY_PROVIDER }}
      service_account: ${{ vars.GCP_SERVICE_ACCOUNT }}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `project_id` | string | -- | GCP project ID |
| `pool_id` | string | -- | Workload Identity pool ID |
| `github_org` | string | -- | GitHub organization name |
| `service_account_id` | string | -- | Service account ID |
| `roles` | list(string) | `[]` | Project-level IAM roles to grant |

## Outputs

| Name | Description |
|------|-------------|
| `workload_identity_provider` | Pass to `google-github-actions/auth` |
| `service_account_email` | Pass to `google-github-actions/auth` |
| `pool_name` | Full pool resource name |
