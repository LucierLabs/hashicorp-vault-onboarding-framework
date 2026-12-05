# Active Directory Secrets Engine

## Mode

Vault's LDAP secrets engine at `ad-<domain>` uses the Active Directory schema (`schema = "ad"`). Static roles rotate passwords for existing AD accounts on the interval specified in the CSV. See [HashiCorp's LDAP static role documentation](https://developer.hashicorp.com/vault/docs/secrets/ldap#static-roles).

## Inputs

Each row in [`engine-ad.csv`](../input-files/engine-ad.csv) defines a static role for an existing AD account.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `domain` | Key in `active_directory_domains`. |
| `account` | Existing AD account whose password Vault rotates. |
| `ttl` | Rotation period in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_ad_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-ad.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `active_directory_domains` | Stable domain keys shared with the CSV and used in the mount and secret paths. | Required |
| `active_directory_domains[<domain>].ldap_ad_url` | AD LDAP server URL. | Required |
| `active_directory_domains[<domain>].engine_ad_bind_dn` | DN of the account used to rotate passwords. | Required |
| `active_directory_domains[<domain>].engine_ad_bindpass_wo_version` | Increment to apply a new bind password. | `1` |
| `active_directory_domains[<domain>].engine_ad_user_dn` | Base DN for target accounts. | Required |

In [`admin-kv`](../engine-kv/README.md), store `bindpass_wo` at `engine-ad/<domain>`.

## Dependencies and Outputs

Grant the LDAP bind account permission to rotate the listed AD passwords. Read credentials at `ad-<domain>/static-cred/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<account>`.
