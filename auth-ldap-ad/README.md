# Active Directory LDAP Auth

## Mode

Vault LDAP auth at `auth/ldap-ad-<domain>` uses username and password login. A separate LDAP bind account searches AD by `sAMAccountName` and applies the configured group filter. See [HashiCorp's LDAP auth documentation](https://developer.hashicorp.com/vault/docs/auth/ldap).

**Trust principal.** An AD account authenticated by LDAP using `sAMAccountName`. The LDAP group filter uses the configured AD group, and the login name is the alias.

## Inputs

Each row in [`auth-ldap-ad.csv`](../input-files/auth-ldap-ad.csv) maps an AD account to an application identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `domain` | Key in `active_directory_domains`. |
| `account` | AD login name used for the identity alias. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_ldap_ad_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-ldap-ad.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `active_directory_domains` | Stable domain keys shared with the CSV and used in auth mount and secret paths. | Required |
| `active_directory_domains[<domain>].ldap_ad_url` | AD LDAP server URL. | Required |
| `active_directory_domains[<domain>].ldap_ad_bind_dn` | Distinguished name of the LDAP lookup account. | Required |
| `active_directory_domains[<domain>].ldap_ad_bindpass_wo_version` | Increment to apply a new bind password. | `1` |
| `active_directory_domains[<domain>].ldap_ad_user_dn` | Base DN for user searches. | Required |
| `active_directory_domains[<domain>].ldap_ad_group_sam_account_name` | AD group name used in the LDAP membership filter. | Required |
| `active_directory_domains[<domain>].ldap_ad_group_dn` | Base DN for group searches. | Required |
| `active_directory_domains[<domain>].ldap_ad_upn_domain` | UPN domain for LDAP authentication. | Required |

In [`admin-kv`](../engine-kv/README.md), store `bindpass_wo` at `auth-ldap-ad/<domain>`.

## Dependencies and Outputs

The configured LDAP user and group searches must work with the bind account. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
