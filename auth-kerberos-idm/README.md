# Identity Management Kerberos Auth

## Mode

Vault Kerberos auth at `auth/kerberos-idm-<domain>` validates IdM service tickets with a keytab for each domain. Vault looks up accounts by `krbPrincipalName` and enables group aliases for direct membership in the configured IdM group. See [HashiCorp's Kerberos auth documentation](https://developer.hashicorp.com/vault/docs/auth/kerberos).

**Trust principal.** An IdM account with a Kerberos service ticket for the configured Vault service principal. The exported alias is the CSV `account`, which matches the account's LDAP `uid`.

## Inputs

Each row in [`auth-kerberos-idm.csv`](../input-files/auth-kerberos-idm.csv) maps an IdM account to an application identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `domain` | Key in `idm_domains`. |
| `account` | IdM login name used for the identity alias. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_kerberos_idm_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-kerberos-idm.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `idm_domains` | Stable domain keys shared with the CSV and used in auth mount and secret paths. | Required |
| `idm_domains[<domain>].kerberos_service_account` | IdM service principal associated with the Vault keytab. | Required |
| `idm_domains[<domain>].kerberos_keytab_wo_version` | Increment to apply a new keytab. | `1` |
| `idm_domains[<domain>].kerberos_ldap_url` | LDAP server URL for account and group lookups. | Required |
| `idm_domains[<domain>].kerberos_ldap_bind_dn` | Distinguished name of the LDAP lookup account. | Required |
| `idm_domains[<domain>].kerberos_ldap_bindpass_wo_version` | Increment to apply a new LDAP bind password. | `1` |
| `idm_domains[<domain>].kerberos_ldap_user_dn` | Base DN for users named `uid=<account>,<user-dn>`. | Required |
| `idm_domains[<domain>].kerberos_ldap_group_name` | IdM group `cn` used in the LDAP membership filter. | Required |
| `idm_domains[<domain>].kerberos_ldap_group_dn` | Base DN for group searches. | Required |
| `idm_domains[<domain>].kerberos_realm` | Case-sensitive Kerberos realm for client principals. | Required |

In [`admin-kv`](../engine-kv/README.md), store `keytab_wo` and `bindpass_wo` at `auth-kerberos-idm/<domain>`.

## Dependencies and Outputs

Create the IdM service principal and its keytab before applying. [`engine-identity`](../engine-identity/README.md) consumes the `aliases` output.

Directory Server must accept the additional `userPrincipalName` filter Vault sends when a realm is configured. See [Directory Server filter handling](https://docs.redhat.com/en/documentation/red_hat_directory_server/13/html/configuration_and_schema_reference/core-server-configuration-attributes#nsslapd-verify-filter-schema).
