variable "hcp_terraform_organization" {
  type        = string
  description = "HCP Terraform organization containing the managed workspaces"
  nullable    = false
}

variable "hcp_terraform_project" {
  type        = string
  description = "HCP Terraform project containing the managed workspaces"
  nullable    = false
}

variable "vcs_repository" {
  type        = string
  description = "GitHub repository in owner/name format"
  nullable    = false
}

variable "vcs_branch" {
  type        = string
  description = "Git branch tracked by the managed workspaces"
  nullable    = false
}

variable "github_app_installation_name" {
  type        = string
  description = "GitHub App installation used by the managed workspaces"
  nullable    = false
}

variable "vault_addrs" {
  type        = map(string)
  description = "Vault deployment addresses keyed by workspace environment"
  nullable    = false
}

variable "vault_wif_auth_path" {
  type        = string
  description = "Vault JWT auth mount for managed workspaces"
  nullable    = false
}

variable "bootstrap_vault_wif_auth_path" {
  type        = string
  description = "Vault JWT auth mount for the bootstrap workspace"
  nullable    = false
}

variable "vault_wif_audience" {
  type        = string
  description = "Audience for HCP Terraform Vault workload identity tokens"
  nullable    = false
}

variable "default_vault_wif_role" {
  type        = string
  description = "Vault JWT role for managed workspaces"
  nullable    = false
}

variable "identity_vault_wif_role" {
  type        = string
  description = "Vault JWT role for the Identity workspace"
  nullable    = false
}

variable "bootstrap_vault_wif_role" {
  type        = string
  description = "Vault JWT role for the bootstrap workspace"
  nullable    = false
}

variable "identity_auth_components" {
  type        = set(string)
  description = "Auth components that share state with Identity and trigger Identity runs"
  nullable    = false
}
