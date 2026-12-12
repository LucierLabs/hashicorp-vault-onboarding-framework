hcp_terraform_organization   = "exampleorg"
hcp_terraform_project        = "hashicorp-vault-onboarding"
vcs_repository               = "exampleorg/hashicorp-vault-onboarding-framework"
vcs_branch                   = "main"
github_app_installation_name = "exampleorg"

vault_addrs = {
  dev  = "https://vault-dev.example.com"
  test = "https://vault-test.example.com"
  prod = "https://vault-prod.example.com"
}

vault_wif_auth_path           = "jwt-terraform"
bootstrap_vault_wif_auth_path = "admin-jwt-terraform"
vault_wif_audience            = "vault.workload.identity"
default_vault_wif_role        = "admin-default-role"
identity_vault_wif_role       = "admin-engine-identity"
bootstrap_vault_wif_role      = "admin-auth-jwt-terraform"

identity_auth_components = [
  "auth-approle-vault",
  "auth-jwt-azure",
  "auth-jwt-github",
  "auth-jwt-harness",
  "auth-jwt-kubernetes",
  "auth-jwt-terraform",
  "auth-kerberos-ad",
  "auth-kerberos-idm",
  "auth-ldap-ad",
  "auth-ldap-racf",
  "auth-msi-azure",
  "auth-sts-aws",
  "auth-tls-certificates",
]
