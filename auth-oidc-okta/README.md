# Okta OIDC Auth

## Mode

Vault browser OIDC auth at `auth/oidc` uses the `app-default-role` role and Okta's default authorization server.

**Trust principal.** An Okta user with a matching `groups` claim. The role uses `sub` as the user identity and the Vault OIDC client ID as its audience.

## Inputs

Each row in [`auth-oidc-okta.csv`](../input-files/auth-oidc-okta.csv) lists an allowed Okta group and its application metadata.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Permission label recorded in the alias output. |
| `group` | Okta group name checked in the `groups` claim and exported as the alias value. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_oidc_okta_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-oidc-okta.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `okta_domain` | Okta tenant domain without a URL scheme. | Required |
| `okta_oidc_client_id` | Client ID of the Vault OIDC application in Okta. | Required |
| `okta_oidc_client_secret_wo_version` | Increment to apply a new Okta client secret. | `1` |
| `vault_addr` | Externally accessible Vault address used in the OIDC callback URL. | Required |

In [`admin-kv`](../engine-kv/README.md), store `oidc_client_secret_wo` at `auth-oidc-okta`.

## Dependencies and Outputs

Register `http://localhost:8250/oidc/callback` and `<vault_addr>/ui/vault/auth/oidc/oidc/callback` in the Okta application. This workspace exports group mappings as `aliases`. Identity reads aliases from the [configured workload auth sources](../engine-identity/data.tf).
