# TLS Client Certificate Auth

## Mode

Vault certificate auth at `auth/tls-certificates` uses CA-based client certificate authentication. The `app-default-role` role trusts the configured PEM CA and restricts client certificate common names to the CSV subjects. See [HashiCorp's TLS certificate auth documentation](https://developer.hashicorp.com/vault/docs/auth/cert).

**Trust principal.** A client certificate trusted by the configured PEM CA whose common name matches a CSV `subject`. The exported alias is the subject value.

## Inputs

Each row in [`auth-tls-certificates.csv`](../input-files/auth-tls-certificates.csv) maps a client certificate common name to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `subject` | Client certificate common name allowed by the role. |
| `issuer` | Issuer recorded in the alias output. The CA configured in tfvars governs certificate trust. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_tls_certificates_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-tls-certificates.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `trusted_ca_certificate_pem` | PEM-encoded trusted CA certificate used by the certificate auth method. | Required |

## Dependencies and Outputs

Clients need a certificate trusted by the configured CA and its matching private key. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
