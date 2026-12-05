# Azure Managed Identity Auth

## Mode

Vault Azure auth at `auth/msi-azure` accepts managed identity access tokens for the configured resource URI. Vault uses its configured Azure client ID and secret for API lookups, and `app-default-role` binds the allowed service principal object IDs. See [HashiCorp's Azure managed identity auth documentation](https://developer.hashicorp.com/vault/docs/auth/azure#azure-managed-identities).

**Trust principal.** An Azure managed identity whose service principal object ID is bound to the role. The exported alias is the object ID.

## Inputs

Each row in [`auth-msi-azure.csv`](../input-files/auth-msi-azure.csv) maps an Azure managed identity to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `managed-identity-name` | Managed identity name recorded in the alias output. |
| `managed-identity-client-id` | Client ID recorded in the alias output. |
| `managed-identity-object-id` | Service principal object ID bound to the role and used as the alias. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_msi_azure_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-msi-azure.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `azure_tenant_id` | Microsoft Entra tenant ID used by the Azure auth method. | Required |
| `azure_resource_uri` | Resource URI of the application registered for Vault in Microsoft Entra. | Required |
| `vault_azure_client_id` | Client ID used by Vault to query the Azure APIs. | Required |
| `vault_azure_client_secret_wo_version` | Increment to apply a new Azure client secret. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `client_secret_wo` at `auth-msi-azure` for Vault's Azure client.

## Dependencies and Outputs

Set up the Azure application registration and grant Vault's client the required Azure API access. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
