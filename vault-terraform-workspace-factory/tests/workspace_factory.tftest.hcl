mock_provider "tfe" {}

variables {
  hcp_terraform_organization   = "test-organization"
  hcp_terraform_project        = "hashicorp-vault-onboarding"
  vcs_repository               = "test-organization/vault-onboarding"
  vcs_branch                   = "test-branch"
  github_app_installation_name = "test-installation"
  vault_addrs = {
    dev  = "https://dev.vault.example.test"
    test = "https://test.vault.example.test"
    prod = "https://prod.vault.example.test"
  }
  vault_wif_auth_path           = "test-jwt"
  bootstrap_vault_wif_auth_path = "test-bootstrap-jwt"
  vault_wif_audience            = "test-audience"
  default_vault_wif_role        = "test-default"
  identity_vault_wif_role       = "test-identity"
  bootstrap_vault_wif_role      = "test-bootstrap"
  identity_auth_components      = ["auth-jwt-github", "auth-jwt-terraform"]
}

run "workspace_inventory" {
  command = plan

  assert {
    condition = (
      data.tfe_project.this.organization == var.hcp_terraform_organization &&
      alltrue([
        for workspace in values(tfe_workspace.this) :
        workspace.organization == var.hcp_terraform_organization
      ])
    )
    error_message = "The project lookup and managed workspaces must use the configured HCP Terraform organization."
  }

  assert {
    condition = (
      data.tfe_github_app_installation.this.name == var.github_app_installation_name &&
      alltrue([
        for workspace in values(tfe_workspace.this) :
        one(workspace.vcs_repo).identifier == var.vcs_repository &&
        one(workspace.vcs_repo).branch == var.vcs_branch
      ])
    )
    error_message = "Managed workspaces must use the configured GitHub App installation, repository, and branch."
  }

  assert {
    condition = length(local.workspaces) == (
      length(local.csv_workspaces) + (2 * length(local.environments))
    )
    error_message = "The factory must add one auth-jwt-terraform and one engine-identity workspace per CSV environment."
  }

  assert {
    condition = alltrue([
      for environment in local.environments :
      contains(keys(local.workspaces), "auth-jwt-terraform-${environment}") &&
      contains(keys(local.workspaces), "engine-identity-${environment}")
    ])
    error_message = "Every CSV environment must have both generated bootstrap workspaces."
  }

  assert {
    condition = alltrue([
      for environment in local.environments :
      local.vault_wif_environment_variables["auth-jwt-terraform-${environment}:TFC_VAULT_RUN_ROLE"].value == var.bootstrap_vault_wif_role &&
      local.vault_wif_environment_variables["auth-jwt-terraform-${environment}:TFC_VAULT_AUTH_PATH"].value == var.bootstrap_vault_wif_auth_path
    ])
    error_message = "Every auth-jwt-terraform workspace must use the bootstrap JWT WIF role and path."
  }

  assert {
    condition = alltrue([
      for environment in local.environments :
      local.vault_wif_environment_variables["engine-identity-${environment}:TFC_VAULT_RUN_ROLE"].value == var.identity_vault_wif_role
    ])
    error_message = "Every engine-identity workspace must use the dedicated Vault WIF role."
  }

  assert {
    condition = alltrue([
      for name, workspace in local.workspaces :
      local.vault_wif_environment_variables["${name}:TFC_VAULT_ADDR"].value == var.vault_addrs[workspace.environment] &&
      local.vault_wif_environment_variables["${name}:TFC_VAULT_WORKLOAD_IDENTITY_AUDIENCE"].value == var.vault_wif_audience
    ])
    error_message = "Managed workspaces must use the configured Vault addresses and workload identity audience."
  }

  assert {
    condition = (
      keys(tfe_run_trigger.engine_identity_after_auth) == keys(local.identity_auth_workspaces) &&
      keys(tfe_workspace_settings.auth_state_sharing) == keys(local.identity_auth_workspaces) &&
      toset(keys(local.identity_auth_workspaces)) == toset([
        for name, workspace in local.workspaces : name
        if contains(var.identity_auth_components, workspace.component)
      ])
    )
    error_message = "Only managed auth workspaces selected by identity_auth_components must have Identity run triggers and state sharing."
  }
}
