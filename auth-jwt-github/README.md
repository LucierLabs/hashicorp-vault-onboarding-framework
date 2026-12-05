# GitHub Actions JWT Auth

## Mode

The `app-default-role` role at `auth/jwt-github` uses direct JWT login (`role_type = "jwt"`) for GitHub Actions jobs. Vault uses OIDC discovery against GitHub's token issuer to verify the workflow JWT. See [HashiCorp's GitHub Actions JWT configuration guide](https://developer.hashicorp.com/validated-patterns/vault/retrieve-vault-secrets-from-github-actions#configure-a-jwt-auth-mount-for-the-github-actions-oidc-provider).

**Trust principal.** A GitHub Actions job in the listed repository environment. The issuer is `https://token.actions.githubusercontent.com`, the audience is `https://github.com/<owner>`, and the subject and alias are `repo:<owner>/<repository>:environment:<repo-environment>`.

## Inputs

Each row in [`auth-jwt-github.csv`](../input-files/auth-jwt-github.csv) maps a GitHub repository environment to an application identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `owner` | GitHub organization or user that owns the repository. |
| `repository` | Repository name. |
| `repo-environment` | GitHub Actions environment name used in the JWT subject. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_jwt_github_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-jwt-github.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |

## Dependencies and Outputs

The workflow needs a GitHub OIDC token for the configured environment and audience. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
