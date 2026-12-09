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
