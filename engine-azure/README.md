# Azure Secrets Engine

## Mode

Vault's Azure secrets engine at `azure` issues leased client secrets for existing Entra service principals. Each Vault role selects the existing application by `application_object_id`. See [HashiCorp's Azure application object ID documentation](https://developer.hashicorp.com/vault/docs/secrets/azure#application-object-ids).

## Inputs

Each row in [`engine-azure.csv`](../input-files/engine-azure.csv) defines a Vault role for an Entra application registration.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `application-registration-name` | Application registration name used in the Vault role name. |
| `application-client-id` | Application client ID used in the Vault role name. |
| `application-object-id` | Application object ID Vault uses when issuing credentials. |
| `ttl` | Requested and maximum credential lifetime in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_azure_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-azure.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `azure_subscription_id` | Azure subscription ID used by the Azure secrets engine. | Required |
| `azure_tenant_id` | Microsoft Entra tenant ID used by the Azure secrets engine. | Required |
| `engine_azure_client_id` | Client ID used by the Azure secrets engine. | Required |
| `engine_azure_client_secret_wo_version` | Increment to apply a new Azure client secret. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `client_secret_wo` at `engine-azure` for the engine's Azure client.

## Dependencies and Outputs

Create the application registrations and grant the engine's Azure client permission to manage their credentials. Read credentials at `azure/creds/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<application-registration-name>-<application-client-id>`.
