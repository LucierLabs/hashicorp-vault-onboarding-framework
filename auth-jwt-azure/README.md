# Microsoft Entra JWT Auth

## Mode

The `app-default-role` role at `auth/jwt-azure` uses direct JWT login (`role_type = "jwt"`) for Microsoft Entra v2 tokens. Vault discovers signing keys from the tenant's OIDC discovery endpoint. See [HashiCorp's JWT auth documentation](https://developer.hashicorp.com/vault/docs/auth/jwt#jwt-authentication).

**Trust principal.** An Entra application whose client ID (`azp`) and tenant ID (`tid`) match the configured claims. Vault checks the tenant issuer and configured audience and uses `azp` as the alias.

## Inputs

Each row in [`auth-jwt-azure.csv`](../input-files/auth-jwt-azure.csv) maps an Entra application registration to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `application-registration-name` | Display name recorded in the alias output. |
| `application-registration-client-id` | Application client ID checked against `azp`. |
| `application-registration-organization-id` | Directory (tenant) ID checked against `tid`. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_jwt_azure_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-jwt-azure.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `azure_tenant_id` | Microsoft Entra tenant ID that issues the JWTs. | Required |
| `azure_audience` | Audience required in Microsoft Entra JWTs. | Required |

## Dependencies and Outputs

The application needs a v2 token from the configured Entra tenant for `azure_audience`. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
