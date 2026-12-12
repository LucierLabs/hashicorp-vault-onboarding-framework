# Vault Terraform workspace factory

This root module creates the HCP Terraform workspaces for the Vault onboarding
framework in the organization and project selected by `hcp_terraform_organization`
and `hcp_terraform_project`. Workspace inventory is read from
`../input-files/admin-workspaces.csv`. A blank CSV organization uses the
configured organization. An explicit CSV organization must match the factory
setting, and every row must specify the configured project.

For every unique CSV environment, the factory also creates:

- `auth-jwt-terraform-<environment>`
- `engine-identity-<environment>`

Managed workspaces use the name `<directory>-<environment>` and the component
directory as their Terraform working directory. The factory sets
`TF_CLI_ARGS=-var-file=../tfvars-environment/<environment>.tfvars`.

The factory sets `TFC_VAULT_PROVIDER_AUTH=true`, `TFC_VAULT_ADDR` from
`vault_addrs`, and `TFC_VAULT_WORKLOAD_IDENTITY_AUDIENCE` from
`vault_wif_audience`. The checked-in settings assign the following auth paths
and roles.

| Workspace | `TFC_VAULT_AUTH_PATH` | `TFC_VAULT_RUN_ROLE` |
| --- | --- | --- |
| `auth-jwt-terraform-*` | `admin-jwt-terraform` | `admin-auth-jwt-terraform` |
| `engine-identity-*` | `jwt-terraform` | `admin-engine-identity` |
| Other managed workspaces | `jwt-terraform` | `admin-default-role` |

VCS triggers watch the component directory, its deployment tfvars file, and the
component CSV if present. The Terraform JWT and Identity workspaces also watch
`input-files/admin-workspaces.csv`.

Set `identity_auth_components` in
[`workspace-factory.tfvars`](../workspace-tfvars/workspace-factory.tfvars) to
the auth component directories that should share state with their matching
Identity workspace and trigger an Identity run after a successful apply.
Workspace inventory comes from `admin-workspaces.csv`. Identity's
[`tfe_outputs` lookups](../engine-identity/data.tf) must reference workspaces
that exist. Selective state sharing applies to `terraform_remote_state`, and
`tfe_outputs` reads use TFE provider authorization.

## Before the first apply

1. Set the organization, project, VCS, and Vault values in
   [`workspace-factory.tfvars`](../workspace-tfvars/workspace-factory.tfvars).
   Use the same organization and project in each deployment tfvars file.
2. From the factory directory, pass
   `-var-file=../workspace-tfvars/workspace-factory.tfvars` to `terraform plan`
   and `terraform apply`. For HCP Terraform, set
   `TF_CLI_ARGS=-var-file=../workspace-tfvars/workspace-factory.tfvars` on the
   factory workspace.
3. Define `TFE_TOKEN` in the factory workspace environment. The token must be
   allowed to read the project and GitHub App installation and manage workspaces
   and workspace variables.
4. Create the bootstrap `admin-jwt-terraform` JWT auth method, policy, and role
   in each Vault deployment as described in the root README before running
   `auth-jwt-terraform-*`. Match the configured Vault auth paths, roles, and
   audience to the bootstrap credential and the Terraform JWT auth component.
5. Configure API access to auth workspace outputs in each Identity workspace.
   See [Vault Identity](../engine-identity/README.md#dependencies-and-outputs).

New workspaces have automatic apply disabled and `queue_all_runs = false`.
Follow the [bootstrap order](../README.md#bootstrap-order) for each deployment.
