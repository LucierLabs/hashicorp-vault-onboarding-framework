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
`vault_addrs`, and `TFC_VAULT_WORKLOAD_IDENTITY_AUDIENCE=vault.workload.identity`.
The auth path and run role depend on the workspace.

| Workspace | `TFC_VAULT_AUTH_PATH` | `TFC_VAULT_RUN_ROLE` |
| --- | --- | --- |
| `auth-jwt-terraform-*` | `admin-jwt-terraform` | `admin-auth-jwt-terraform` |
| `engine-identity-*` | `jwt-terraform` | `admin-engine-identity` |
| Other managed workspaces | `jwt-terraform` | `admin-default-role` |

VCS triggers watch the component directory, its deployment tfvars file, and the
component CSV if present. The Terraform JWT and Identity workspaces also watch
`input-files/admin-workspaces.csv`.

Auth workspaces whose outputs feed `engine-identity` share state with only their
matching environment's Identity workspace and trigger an Identity run after a
successful apply. The source workspaces are listed in
[`identity_auth_components`](locals.tf). Selective state sharing applies to
`terraform_remote_state`, and `tfe_outputs` reads use TFE provider authorization.

## Before the first apply

1. Set `hcp_terraform_organization` and `hcp_terraform_project` in each deployment
   tfvars file. Use the same values across the files because one factory manages
   all listed environments. For a CLI run, pass one of those files with
   `-var-file=../tfvars-environment/dev.tfvars` from the factory directory. When
   running the factory in HCP Terraform, set the matching Terraform variables
   on the factory workspace.
2. Confirm the VCS settings, including `github_app_installation_name`, and all
   values in `vault_addrs` in `locals.tf`. Ensure the configured project and
   GitHub App installation already exist.
3. Define `TFE_TOKEN` in the factory workspace environment. The token must be
   allowed to read the project and GitHub App installation and manage workspaces
   and workspace variables.
4. Create the bootstrap `admin-jwt-terraform` JWT auth method, policy, and role
   in each Vault deployment as described in the root README before running
   `auth-jwt-terraform-*`.
5. Configure API access to auth workspace outputs in each Identity workspace.
   See [Vault Identity](../engine-identity/README.md#dependencies-and-outputs).

New workspaces have automatic apply disabled and `queue_all_runs = false`.
Follow the [bootstrap order](../README.md#bootstrap-order) for each deployment.
