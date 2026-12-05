# HCP Terraform Secrets Engine

## Mode

Vault's HCP Terraform secrets engine at `terraform` uses `credential_type = "team"`. It generates leased API tokens for existing HCP Terraform teams selected by organization and team ID. See [HashiCorp's HCP Terraform secrets engine documentation](https://developer.hashicorp.com/vault/docs/secrets/terraform).

## Inputs

Each row in [`engine-terraform.csv`](../input-files/engine-terraform.csv) defines a Vault token role for an existing HCP Terraform team.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `organization` | HCP Terraform organization name. |
| `team-name` | Team name used in the Vault role name. |
| `team-id` | HCP Terraform team ID used to issue the token. |
| `ttl` | Requested and maximum token lifetime in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_terraform_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-terraform.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `vault_terraform_token_wo_version` | Increment to apply a new HCP Terraform management token. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `token_wo` at `engine-terraform`.

## Dependencies and Outputs

The engine's management token needs permission to create tokens for the listed teams. Read credentials at `terraform/creds/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<organization>-<team-name>`.
