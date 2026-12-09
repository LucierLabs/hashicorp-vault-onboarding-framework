mock_provider "tfe" {}

variables {
  hcp_terraform_organization = "test-organization"
  hcp_terraform_project      = "hashicorp-vault-onboarding"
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
      local.vault_wif_environment_variables["auth-jwt-terraform-${environment}:TFC_VAULT_RUN_ROLE"].value == local.bootstrap_vault_wif_role &&
      local.vault_wif_environment_variables["auth-jwt-terraform-${environment}:TFC_VAULT_AUTH_PATH"].value == local.bootstrap_vault_wif_auth_path
    ])
    error_message = "Every auth-jwt-terraform workspace must use the bootstrap JWT WIF role and path."
  }

  assert {
    condition = alltrue([
      for environment in local.environments :
      local.vault_wif_environment_variables["engine-identity-${environment}:TFC_VAULT_RUN_ROLE"].value == local.identity_vault_wif_role
    ])
    error_message = "Every engine-identity workspace must use the dedicated Vault WIF role."
  }

  assert {
    condition = (
      keys(tfe_run_trigger.engine_identity_after_auth) == keys(local.identity_auth_workspaces) &&
      keys(tfe_workspace_settings.auth_state_sharing) == keys(local.identity_auth_workspaces) &&
      alltrue([
        for workspace in values(local.identity_auth_workspaces) :
        !contains(["auth-admin-ldap", "auth-oidc-okta"], workspace.component)
      ])
    )
    error_message = "Only auth workspaces whose outputs feed identity must have run triggers and state sharing."
  }
}
