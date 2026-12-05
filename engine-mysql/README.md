# MySQL Database Secrets Engine

## Mode

Vault's database engine at `mysql` uses `mysql-database-plugin` in static-role mode. Each role rotates the password of an existing MySQL account at the interval specified in the CSV. See [HashiCorp's MySQL database plugin documentation](https://developer.hashicorp.com/vault/docs/secrets/databases/mysql-maria).

## Inputs

Each row in [`engine-mysql.csv`](../input-files/engine-mysql.csv) defines a static role for an existing MySQL account.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `connection` | Key in `engine_mysql_connections`. |
| `account` | Existing account whose credential Vault rotates. |
| `ttl` | Rotation period in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_mysql_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-mysql.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `engine_mysql_connections` | Connections keyed by the CSV `connection` value. Only connections with selected roles are configured. | `{}` |
| `engine_mysql_connections[<connection>].connection_url` | Database plugin connection URL. | Required |
| `engine_mysql_connections[<connection>].username` | Privileged connection account used to rotate credentials. | Required |
| `engine_mysql_connections[<connection>].password_wo_version` | Increment to apply a new connection password. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `password_wo` at `engine-mysql/<connection>` for the connection account.

## Dependencies and Outputs

The connection account needs permission to rotate credentials for the target accounts. Read credentials at `mysql/static-creds/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<connection>-<account>`.
