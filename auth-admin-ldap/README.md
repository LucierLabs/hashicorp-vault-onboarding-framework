# Admin LDAP Auth

## Mode

Vault LDAP auth at `auth/admin-ldap` maps two Active Directory groups to human admin policies.

**Trust principal.** An AD user who logs in with their `sAMAccountName`. The username is the Vault alias, and group membership selects read-only or read-write access.

## Inputs

Configure the directory and group names in tfvars. The LDAP directory supplies users and group membership.

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `admin_ldap_domain` | Domain key for the bind secret path. | Required |
| `admin_ldap_url` | URL of the admin LDAP server. | Required |
| `admin_ldap_bind_dn` | Bind distinguished name used to query the admin LDAP directory. | Required |
| `admin_ldap_bindpass_wo_version` | Increment to apply a new bind password. | `1` |
| `admin_ldap_user_dn` | Base distinguished name used to search for admin LDAP users. | Required |
| `admin_read_only_group_sam_account_name` | sAMAccountName of the LDAP group assigned the admin read-only policy. | Required |
| `admin_read_write_group_sam_account_name` | sAMAccountName of the LDAP group assigned the admin read-write policy. | Required |
| `admin_ldap_group_search_dn` | Base distinguished name used to search for admin LDAP groups. | Required |
| `admin_ldap_upn_domain` | User principal name domain for admin LDAP authentication. | Required |
| `active_directory_domains` | AD domain keys used in credential paths denied to human admins. | Required |
| `racf_domains` | RACF domain keys used in credential paths denied to human admins. | Required |
| `kubernetes_clusters` | Cluster keys used in credential paths denied to human admins. | Required |

In [`admin-kv`](../engine-kv/README.md), store `bindpass_wo` at `auth-admin-ldap/<domain>` using `admin_ldap_domain` as the key.

## Dependencies and Outputs

Create the LDAP bind account and the two AD groups before applying. This component creates the group mappings and the `auth-admin-ldap-admin-read-only` and `auth-admin-ldap-admin-read-write` policies.
