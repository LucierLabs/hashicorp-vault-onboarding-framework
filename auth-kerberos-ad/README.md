# Active Directory Kerberos Auth

## Mode

Vault Kerberos auth at `auth/kerberos-ad-<domain>` validates AD service tickets with a keytab for each domain. Vault looks up users and groups over LDAP and enables Kerberos group aliases. See [HashiCorp's Kerberos auth documentation](https://developer.hashicorp.com/vault/docs/auth/kerberos).

**Trust principal.** An AD account with a Kerberos service ticket for the configured Vault service account. The exported alias is the CSV `account`.

## Inputs

Each row in [`auth-kerberos-ad.csv`](../input-files/auth-kerberos-ad.csv) maps an AD account to an application identity.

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
| `auth_kerberos_ad_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-kerberos-ad.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `active_directory_domains` | Stable domain keys shared with the CSV and used in auth mount and secret paths. | Required |
| `active_directory_domains[<domain>].kerberos_service_account` | AD service account associated with the Vault keytab. | Required |
| `active_directory_domains[<domain>].kerberos_keytab_wo_version` | Increment to apply a new keytab. | `1` |
| `active_directory_domains[<domain>].kerberos_ldap_url` | LDAP server URL for account and group lookups. | Required |
| `active_directory_domains[<domain>].kerberos_ldap_bind_dn` | Distinguished name of the LDAP lookup account. | Required |
| `active_directory_domains[<domain>].kerberos_ldap_bindpass_wo_version` | Increment to apply a new LDAP bind password. | `1` |
| `active_directory_domains[<domain>].kerberos_ldap_user_dn` | Base DN for user searches. | Required |
| `active_directory_domains[<domain>].kerberos_group_sam_account_name` | AD group name used in the LDAP membership filter. | Required |
| `active_directory_domains[<domain>].kerberos_ldap_group_dn` | Base DN for group searches. | Required |
| `active_directory_domains[<domain>].kerberos_upn_domain` | UPN domain for LDAP authentication. | Required |

In [`admin-kv`](../engine-kv/README.md), store `keytab_wo` and `bindpass_wo` at `auth-kerberos-ad/<domain>`.

## Dependencies and Outputs

Create the AD service account and its keytab before applying. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
