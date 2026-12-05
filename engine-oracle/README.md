# Oracle Database Secrets Engine

## Mode

Vault's database engine at `oracle` uses `oracle-database-plugin` in static-role mode. Each role rotates the password of an existing Oracle account at the interval specified in the CSV. See [HashiCorp's Oracle database plugin documentation](https://developer.hashicorp.com/vault/docs/secrets/databases/oracle).

## Inputs

Each row in [`engine-oracle.csv`](../input-files/engine-oracle.csv) defines a static role for an existing Oracle account.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `connection` | Key in `engine_oracle_connections`. |
| `account` | Existing account whose credential Vault rotates. |
| `ttl` | Rotation period in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_oracle_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-oracle.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `engine_oracle_connections` | Connections keyed by the CSV `connection` value. Only connections with selected roles are configured. | `{}` |
| `engine_oracle_connections[<connection>].connection_url` | Database plugin connection URL. | Required |
| `engine_oracle_connections[<connection>].username` | Privileged connection account used to rotate credentials. | Required |
| `engine_oracle_connections[<connection>].password_wo_version` | Increment to apply a new connection password. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `password_wo` at `engine-oracle/<connection>` for the connection account.

## Dependencies and Outputs

The connection account needs permission to rotate credentials for the target accounts. Read credentials at `oracle/static-creds/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<connection>-<account>`.
