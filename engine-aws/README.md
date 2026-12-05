# AWS Secrets Engine

## Mode

Vault's AWS secrets engine at `aws` uses `credential_type = "assumed_role"`. Vault calls STS AssumeRole for the preconfigured IAM role ARN from each CSV row and returns temporary credentials, including a session token. See [HashiCorp's STS AssumeRole documentation](https://developer.hashicorp.com/vault/docs/secrets/aws#sts-assumerole).

## Inputs

Each row in [`engine-aws.csv`](../input-files/engine-aws.csv) defines a Vault role for an existing AWS IAM role.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `account-name` | Account label used in the Vault role name. |
| `account-id` | AWS account ID in the target IAM role ARN. |
| `iam-role` | Target IAM role name or path after `role/`. Slashes become hyphens in the Vault role name. |
| `ttl` | Default and maximum STS credential lifetime in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_aws_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-aws.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `engine_aws_access_key_id` | AWS access key ID used by the AWS secrets engine. | Required |
| `engine_aws_secret_key_wo_version` | Increment to apply a new AWS secret access key. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `secret_key_wo` at `engine-aws` for the engine's AWS access key.

## Dependencies and Outputs

Set up the target IAM roles to allow the engine's AWS principal to assume them. Read credentials at `aws/sts/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<account-name>-<account-id>-<iam-role>`.
