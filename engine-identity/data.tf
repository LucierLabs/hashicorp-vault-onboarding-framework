data "tfe_outputs" "auth_approle_vault" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-approle-vault-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_jwt_azure" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-jwt-azure-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_jwt_github" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-jwt-github-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_jwt_harness" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-jwt-harness-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_jwt_kubernetes" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-jwt-kubernetes-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_jwt_terraform" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-jwt-terraform-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_kerberos_ad" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-kerberos-ad-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_kerberos_idm" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-kerberos-idm-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_ldap_ad" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-ldap-ad-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_ldap_racf" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-ldap-racf-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_msi_azure" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-msi-azure-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_sts_aws" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-sts-aws-${var.hcp_terraform_workspace_environment}"
}

data "tfe_outputs" "auth_tls_certificates" {
  organization = var.hcp_terraform_organization
  workspace    = "auth-tls-certificates-${var.hcp_terraform_workspace_environment}"
}
