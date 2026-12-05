# KV Secrets Engine

## Mode

Mounts KV v2 at `kv` for workload secrets and at `admin-kv` for component configuration secrets. Both mounts retain up to 10 versions per secret and have Terraform destroy protection. See [HashiCorp's KV v2 documentation](https://developer.hashicorp.com/vault/docs/secrets/kv/kv-v2).

## Inputs

Terraform defines both mounts in [`main.tf`](main.tf). Operators populate the secrets after the mounts are created.

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `vault_addr` | Declared Terraform variable, currently unused. The workspace factory supplies `TFC_VAULT_ADDR` for Vault provider authentication. | `https://127.0.0.1:8200` |

## Dependencies and Outputs

Apply [engine-identity](../engine-identity/README.md) first. Populate `admin-kv` with the paths and keys in each component's Environment Configuration before applying those components.
