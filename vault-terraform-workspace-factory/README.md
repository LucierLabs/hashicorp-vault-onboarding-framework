# Vault Terraform workspace factory

This root module creates the HCP Terraform workspaces for the Vault onboarding
framework. It intentionally declares no Terraform input variables. Configuration
is held in `locals.tf`, and workspace inventory is read from
`../input-files/admin-workspaces.csv`.

For every unique CSV environment, the factory also creates:

- `auth-jwt-terraform-<environment>`
- `engine-identity-<environment>`

All workspaces receive Vault provider workload identity environment variables.
`auth-jwt-terraform-*` uses the bootstrap `admin-jwt-terraform` auth path and
`admin-auth-jwt-terraform` role. Identity workspaces authenticate with
`admin-engine-identity`; the remaining workspaces use `admin-default-role`.
Every workspace receives a single `TF_CLI_ARGS`
environment variable that selects its checked-in environment tfvars file for
all Terraform CLI commands.

Auth workspaces whose outputs feed `engine-identity` share state with only their
matching environment's identity workspace and trigger an identity run after a
successful apply. The human auth workspaces, `auth-admin-ldap` and
`auth-oidc-okta`, do not have identity run triggers.

## Before the first apply

1. Confirm `organization_name`, `project_name`, the VCS settings, and all values
   in `vault_addrs` in `locals.tf`.
2. Ensure the named HCP Terraform project and `lucierlabs` HCP Terraform GitHub
   App installation already exist.
3. Define `TFE_TOKEN` in the factory workspace environment. The token must be
   allowed to read the project and GitHub App installation and manage workspaces
   and workspace variables.
4. Create the bootstrap `admin-jwt-terraform` JWT auth method, policy, and role
   in each Vault deployment as described in the root README before running
   `auth-jwt-terraform-*`.
5. Ensure the TFE provider in each `engine-identity-*` workspace has API
   credentials that can read outputs from its auth source workspaces. A sensitive
   `TFE_TOKEN` environment variable is one option; the factory does not store
   this token. Selective state sharing supports `terraform_remote_state`, while
   the current `tfe_outputs` data sources use TFE provider authorization.

New workspaces have automatic apply disabled and `queue_all_runs = false`, so
they do not all start before the Vault authentication bootstrap is ready. Run
each environment in this order:

1. `auth-jwt-terraform-<environment>`
2. `engine-identity-<environment>`
3. `engine-kv-<environment>`, then populate `admin-kv` with configuration secrets
4. The remaining environment workspaces; apply queued identity runs after auth
   workspaces publish aliases
