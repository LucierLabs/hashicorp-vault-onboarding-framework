# Vault AppRole Auth

## Mode

Vault AppRole auth at `auth/approle-vault` creates one role per selected CSV row. Login uses a RoleID and SecretID, with separate lifetimes for the SecretID and Vault login token. See [HashiCorp's AppRole auth documentation](https://developer.hashicorp.com/vault/docs/auth/approle).

**Trust principal.** A workload assigned an AppRole. The role name, RoleID, and alias use `<application>-<sub-application>-<environment>-<permissions>`.

## Inputs

Each row in [`auth-approle-vault.csv`](../input-files/auth-approle-vault.csv) defines a workload AppRole and its identity policy tier.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`), also used in the RoleID. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_approle_vault_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-approle-vault.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `secret_id_ttl` | Lifetime of generated AppRole SecretIDs in seconds. | `14400` |

## Dependencies and Outputs

Provision the SecretID for the workload separately. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
