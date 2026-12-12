# Vault Identity

## Mode

Vault Identity at `identity` creates workload and admin entities, aliases, and policies. Its Identity token roles issue JWTs with entity metadata using the `default` signing key. The `app-default-role`, `aws-default-role`, `azure-default-role`, and `terraform-default-role` roles each set a separate audience. See [HashiCorp's Identity token documentation](https://developer.hashicorp.com/vault/docs/secrets/identity/identity-token).

## Inputs

Reads `aliases` from [same-deployment auth workspaces](data.tf) using `tfe_outputs`. [auth-jwt-terraform](../auth-jwt-terraform/README.md) supplies the required workload and admin alias outputs using its application CSV and [`admin-workspaces.csv`](../input-files/admin-workspaces.csv). Missing `aliases` values from the other sources are treated as empty.

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `hcp_terraform_organization` | HCP Terraform organization containing the source workspaces. | Required |
| `hcp_terraform_workspace_environment` | Deployment suffix used to find the source workspaces, such as `dev`. | Required |
| `jwt_issuer` | Issuer URL assigned to Vault Identity JWTs. | Required |
| `active_directory_domains` | AD domain keys used to build auth and secrets engine policy paths. | Required |
| `idm_domains` | IdM domain keys used to build Kerberos auth policy paths. | Required |
| `kubernetes_clusters` | Cluster keys used to build auth and secrets engine policy paths. | Required |
| `racf_domains` | RACF domain keys used to build auth and secrets engine policy paths. | Required |

## Dependencies and Outputs

- Apply [auth-jwt-terraform](../auth-jwt-terraform/README.md) first. The `admin-engine-identity` role authorizes the initial Identity run.
- Give the TFE provider permission to read the source workspace outputs, for example through a sensitive `TFE_TOKEN` workspace environment variable.
- Apply queued runs after auth workspaces publish aliases. Identity attaches the policy tier to those aliases and maps the admin workspace aliases to their configured policies.
