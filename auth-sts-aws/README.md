# AWS IAM Auth

## Mode

Vault AWS auth at `auth/sts-aws` uses IAM mode (`auth_type = "iam"`). Workloads sign an `sts:GetCallerIdentity` request to log in as `app-default-role`. The role binds preconfigured IAM role ARNs and uses the default `resolve_aws_unique_ids = true` to match AWS's unique role IDs. See [HashiCorp's AWS IAM auth documentation](https://developer.hashicorp.com/vault/docs/auth/aws).

**Trust principal.** An AWS caller using a listed IAM role. The configured `iam_alias = "canonical_arn"` uses the canonical IAM role ARN `arn:aws:iam::<account-id>:role/<iam-role>` as the identity alias. See [HashiCorp's AWS identity integration API](https://developer.hashicorp.com/vault/api-docs/auth/aws#configure-identity-integration).

## Inputs

Each row in [`auth-sts-aws.csv`](../input-files/auth-sts-aws.csv) maps an AWS IAM role to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `account-name` | Account label recorded in the alias output. |
| `account-id` | AWS account ID used in the caller and verification role ARNs. |
| `iam-role` | Caller IAM role name or path after `role/`. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_sts_aws_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-sts-aws.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `vault_aws_access_key_id` | AWS access key ID used by Vault to query the AWS APIs. | Required |
| `vault_aws_secret_key_wo_version` | Increment to apply a new AWS secret access key. | `1` |
| `cross_account_sts_role_name` | Name of the IAM role Vault assumes in each target AWS account to verify login requests. | Required |

In [`admin-kv`](../engine-kv/README.md), store `secret_key_wo` at `auth-sts-aws` for Vault's AWS client.

## Dependencies and Outputs

Create the verification role in each listed AWS account and let Vault's AWS client assume it. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
