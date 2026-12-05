# Snowflake Database Secrets Engine

## Mode

Vault's database engine at `snowflake` uses `snowflake-database-plugin` and key-pair auth for its Snowflake management connection. Static roles use `rsa_private_key` to rotate 2048-bit RSA key pairs for existing users and update their public keys in Snowflake. See [HashiCorp's Snowflake database plugin documentation](https://developer.hashicorp.com/vault/docs/secrets/databases/snowflake).

## Inputs

Each row in [`engine-snowflake.csv`](../input-files/engine-snowflake.csv) defines a static role for an existing Snowflake account.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `connection` | Key in `engine_snowflake_connections`. |
| `account` | Existing account whose credential Vault rotates. |
| `ttl` | Rotation period in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_snowflake_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-snowflake.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `engine_snowflake_connections` | Connections keyed by the CSV `connection` value. Only connections with selected roles are configured. | `{}` |
| `engine_snowflake_connections[<connection>].connection_url` | Database plugin connection URL. | Required |
| `engine_snowflake_connections[<connection>].username` | Privileged connection account used to rotate credentials. | Required |
| `engine_snowflake_connections[<connection>].private_key_wo_version` | Increment to apply a new connection private key. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `private_key_wo` at `engine-snowflake/<connection>` for the connection account.

## Dependencies and Outputs

The connection account needs permission to rotate credentials for the target accounts. Read credentials at `snowflake/static-creds/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<connection>-<account>`.
