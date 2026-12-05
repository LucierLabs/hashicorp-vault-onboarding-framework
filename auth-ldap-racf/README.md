# RACF LDAP Auth

## Mode

Vault LDAP auth at `auth/ldap-racf-<domain>` uses username and password login. A separate LDAP bind account uses the configured RACF user and group attributes and filters for directory lookups. See [HashiCorp's LDAP auth documentation](https://developer.hashicorp.com/vault/docs/auth/ldap).

**Trust principal.** A RACF account authenticated through the configured LDAP user lookup. The login name is the alias.

## Inputs

Each row in [`auth-ldap-racf.csv`](../input-files/auth-ldap-racf.csv) maps a RACF account to an application identity. An empty file represents zero rows. Use the following header when adding rows.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `domain` | Key in `racf_domains`. |
| `account` | RACF login name used for the identity alias. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_ldap_racf_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-ldap-racf.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `racf_domains` | Stable domain keys shared with the CSV and used in auth mount and secret paths. | Required |
| `racf_domains[<domain>].ldap_racf_url` | RACF LDAP server URL. | Required |
| `racf_domains[<domain>].ldap_racf_bind_dn` | Distinguished name of the LDAP lookup account. | Required |
| `racf_domains[<domain>].ldap_racf_bindpass_wo_version` | Increment to apply a new bind password. | `1` |
| `racf_domains[<domain>].ldap_racf_user_dn` | Base DN for user searches. | Required |
| `racf_domains[<domain>].ldap_racf_user_attribute` | LDAP attribute that identifies the login account. | Required |
| `racf_domains[<domain>].ldap_racf_user_filter` | LDAP filter used to find the login account. | Required |
| `racf_domains[<domain>].ldap_racf_group_dn` | Base DN for group searches. | Required |
| `racf_domains[<domain>].ldap_racf_group_filter` | LDAP filter used for group lookups. | Required |
| `racf_domains[<domain>].ldap_racf_group_attribute` | LDAP attribute used as the group name. | Required |

In [`admin-kv`](../engine-kv/README.md), store `bindpass_wo` at `auth-ldap-racf/<domain>`.

## Dependencies and Outputs

The configured LDAP user and group searches must work with the bind account. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
