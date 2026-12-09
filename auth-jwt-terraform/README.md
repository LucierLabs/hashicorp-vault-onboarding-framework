# HCP Terraform JWT Auth

## Mode

Vault JWT auth at `auth/jwt-terraform` uses direct JWT login (`role_type = "jwt"`) for HCP Terraform workload identity tokens. It has roles for application workspaces (`app-default-role`), admin workspaces (`admin-default-role`), and the Identity workspace (`admin-engine-identity`). See [HashiCorp's Vault-backed dynamic credentials documentation](https://developer.hashicorp.com/terraform/cloud-docs/dynamic-provider-credentials/vault-configuration).

**Trust principal.** An HCP Terraform workspace with issuer `https://app.terraform.io` and audience `vault.workload.identity`. The bound claim and alias are `terraform_full_workspace`, formatted as `organization:<organization>:project:<project>:workspace:<workspace>`.

## Inputs

Each row in [`auth-jwt-terraform.csv`](../input-files/auth-jwt-terraform.csv) maps an application workspace to a workload identity.

| Column | Purpose |
| --- | --- |
| `application` | Application name used in Vault paths and policies. |
| `sub-application` | Sub-application name, or blank for the application itself. |
| `environment` | Application environment selected by `environments`. |
| `permissions` | Identity policy tier (`read`, `write`, or `readwrite`). |
| `organization` | HCP Terraform organization name. A blank value uses `hcp_terraform_organization`. |
| `project` | HCP Terraform project name. |
| `workspace` | Exact HCP Terraform workspace name used in the claim. |

Each row in [`admin-workspaces.csv`](../input-files/admin-workspaces.csv) identifies an administrative workspace and its policy.

| Column | Purpose |
| --- | --- |
| `environment` | Workspace deployment suffix. Rows are filtered by `environments`. |
| `organization` | Leave blank to use `hcp_terraform_organization`. For factory-managed workspaces, any explicit value must match that setting. |
| `project` | HCP Terraform project name. |
| `workspace` | Full workspace name, including its environment suffix. |
| `policy` | Vault policy name assigned to the admin identity by `engine-identity`. |

## Environment Configuration

Use the [tfvars file for the deployment](../tfvars-environment).

| Setting | Purpose | Required or default |
| --- | --- | --- |
| `auth_jwt_terraform_input_file` | Path to the component CSV, relative to this directory. | `../input-files/auth-jwt-terraform.csv` |
| `environments` | Application environment values accepted from the CSV. | Required |
| `token_ttl` | Vault login token lifetime, in seconds. | `14400` |
| `auth_jwt_terraform_admin_input_file` | Path to the admin workspace CSV, relative to this directory. | `../input-files/admin-workspaces.csv` |
| `hcp_terraform_organization` | Organization used in the Identity workspace claim and in CSV rows with a blank organization. | Required |
| `hcp_terraform_project` | Project used in the Identity workspace claim. | Required |
| `hcp_terraform_workspace_environment` | Suffix of the `engine-identity-<environment>` workspace used in the claim. | Required |

The `admin-engine-identity` role builds its workspace claim from these three settings. If you provide a custom tfvars file, replace the former `engine_identity_terraform_full_workspace` setting with these inputs.

## Dependencies and Outputs

Create the [bootstrap credential](../README.md#bootstrap-credential) before the first apply. [engine-identity](../engine-identity/README.md) consumes `aliases` and `admin_aliases` and authenticates using the dedicated role and policy created here.
