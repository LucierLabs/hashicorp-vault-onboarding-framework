# Kubernetes JWT Auth

## Mode

Each cluster has a JWT mount at `auth/jwt-kubernetes-<cluster>`. Its `app-default-role` role uses direct JWT login (`role_type = "jwt"`), and Vault verifies Kubernetes service account tokens using the cluster's issuer discovery endpoint. See [HashiCorp's Kubernetes service account issuer discovery documentation](https://developer.hashicorp.com/vault/docs/auth/jwt/oidc-providers/kubernetes#use-service-account-issuer-discovery).

**Trust principal.** A Kubernetes service account token from the configured issuer and audience, with an allowed `/kubernetes.io/namespace` claim. The namespace is the alias.

## Inputs

Each row in [`auth-jwt-kubernetes.csv`](../input-files/auth-jwt-kubernetes.csv) maps a cluster namespace to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `cluster` | Key in `kubernetes_clusters`. |
| `namespace` | Namespace checked in the token and used as the alias. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_jwt_kubernetes_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-jwt-kubernetes.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `kubernetes_clusters` | Stable cluster keys shared with the CSV and used in the auth mount path. | Required |
| `kubernetes_clusters[<cluster>].kubernetes_oidc_issuer` | Kubernetes issuer and OIDC discovery URL. | Required |
| `kubernetes_clusters[<cluster>].kubernetes_audience` | Audience required in service account tokens. | Required |

## Dependencies and Outputs

Vault needs access to the cluster's OIDC discovery endpoint. [engine-identity](../engine-identity/README.md) consumes the `aliases` output.
