variable "auth_jwt_terraform_input_file" {
  type        = string
  description = "Name of the input file"
  default     = "../input-files/auth-jwt-terraform.csv"
}

variable "environments" {
  type        = set(string)
  description = "CSV environment values handled by this Vault deployment"
  nullable    = false
}

variable "token_ttl" {
  type        = number
  description = "Vault token time to live in seconds"
  default     = 14400
}

variable "auth_jwt_terraform_admin_input_file" {
  type        = string
  description = "Name of the admin input file"
  default     = "../input-files/admin-workspaces.csv"
}

variable "hcp_terraform_organization" {
  type        = string
  description = "HCP Terraform organization for framework workspaces and CSV rows with a blank organization"
  nullable    = false
}

variable "hcp_terraform_project" {
  type        = string
  description = "HCP Terraform project containing the engine-identity workspace"
  nullable    = false
}

variable "hcp_terraform_workspace_environment" {
  type        = string
  description = "Environment suffix used by HCP Terraform workspace names"
  nullable    = false
}
