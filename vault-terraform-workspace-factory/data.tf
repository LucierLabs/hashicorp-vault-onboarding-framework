data "tfe_project" "this" {
  organization = var.hcp_terraform_organization
  name         = var.hcp_terraform_project
}

data "tfe_github_app_installation" "this" {
  name = local.github_app_installation_name
}
