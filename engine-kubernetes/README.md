# Kubernetes Secrets Engine

## Mode

Vault's Kubernetes secrets engine at `kubernetes-<cluster>` issues short-lived tokens for pre-existing service accounts. Each Vault role fixes the namespace and selects the account through `service_account_name`. See [HashiCorp's Kubernetes secrets engine documentation](https://developer.hashicorp.com/vault/docs/secrets/kubernetes).

## Inputs

Each row in [`engine-kubernetes.csv`](../input-files/engine-kubernetes.csv) defines a Vault token role for a service account in one cluster.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for an application-level role. |
| `environment` | Application environment selected by `environments`. |
| `cluster` | Key in `kubernetes_clusters`. |
| `namespace` | Allowed namespace of the target service account. |
| `service-account` | Name of the existing service account. |
| `ttl` | Default and maximum token lifetime in seconds. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `engine_kubernetes_input_file` | Path to the component CSV, relative to this directory. | `../input-files/engine-kubernetes.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `kubernetes_clusters` | Stable cluster keys shared with the CSV and used in the mount and secret paths. | Required |
| `kubernetes_clusters[<cluster>].kubernetes_host` | Kubernetes API server URL. | Required |
| `kubernetes_clusters[<cluster>].kubernetes_ca_cert` | CA certificate used to verify the API server. | Required |
| `kubernetes_clusters[<cluster>].service_account_jwt_wo_version` | Increment to apply a new API credential. | `1` |

In [`admin-kv`](../engine-kv/README.md), store `service_account_jwt_wo` at `engine-kubernetes/<cluster>` for the engine's API client.

## Dependencies and Outputs

The engine's Kubernetes identity needs permission to request tokens for the listed service accounts. Read credentials at `kubernetes-<cluster>/creds/<role>`. The role name is `<application>[-<sub-application>]-<environment>-<namespace>-<service-account>`.
