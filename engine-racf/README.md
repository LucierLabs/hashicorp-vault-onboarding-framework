# RACF Secrets Engine

## Mode

Vault's LDAP secrets engine at `racf-<domain>` uses the RACF schema (`schema = "racf"`) with `credential_type = "phrase"`. Static roles rotate password phrases for existing RACF accounts at the interval specified in the CSV. See [HashiCorp's IBM RACF LDAP credential documentation](https://developer.hashicorp.com/vault/docs/secrets/ldap/ibm-racf).

## Inputs

Each row in [`engine-racf.csv`](../input-files/engine-racf.csv) defines a static role for an existing RACF account.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `domain` | Key in `racf_domains`. |
| `account` | Existing RACF account whose password phrase Vault rotates. |
| `ttl` | Rotation period in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_racf_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-racf.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `racf_domains` | Stable domain keys shared with the CSV and used in the mount and secret paths. | Required |
| `racf_domains[<domain>].ldap_racf_url` | RACF LDAP server URL. | Required |
| `racf_domains[<domain>].engine_racf_bind_dn` | DN of the account used to rotate password phrases. | Required |
| `racf_domains[<domain>].engine_racf_bindpass_wo_version` | Increment to apply a new bind password. | `1` |
| `racf_domains[<domain>].engine_racf_user_dn` | Base DN for target accounts. | Required |
| `racf_domains[<domain>].engine_racf_user_attribute` | LDAP attribute used to find a RACF account. | `racfid` |
| `racf_domains[<domain>].engine_racf_password_policy` | Vault password policy used to generate password phrases. | Required |

In [`admin-kv`](../engine-kv/README.md), store `bindpass_wo` at `engine-racf/<domain>`.

## Dependencies and Outputs

Create the Vault password policy and give the LDAP bind account permission to rotate the target password phrases. Read credentials at `racf-<domain>/static-cred/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<account>`.
