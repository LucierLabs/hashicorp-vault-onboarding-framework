# Harness JWT Auth

## Mode

The `app-default-role` role at `auth/jwt-harness` uses direct JWT login (`role_type = "jwt"`). Vault discovers signing keys from the configured Harness OIDC discovery endpoint. See [HashiCorp's JWT auth documentation](https://developer.hashicorp.com/vault/docs/auth/jwt#jwt-authentication).

**Trust principal.** A Harness workload with matching `project_id` and `connector_id` claims from the configured issuer and audience. The connector ID is the alias.

## Inputs

Each row in [`auth-jwt-harness.csv`](../input-files/auth-jwt-harness.csv) maps a Harness connector to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `project-id` | Harness project identifier checked against `project_id`. |
| `connector-id` | Harness connector identifier checked against `connector_id`. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_jwt_harness_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-jwt-harness.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `harness_oidc_discovery_url` | Harness OIDC discovery URL and expected JWT issuer. | Required |
| `harness_audience` | Audience required in Harness JWTs. | Required |

## Dependencies and Outputs

Configure the Harness connector to obtain a JWT with the expected issuer and audience. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
