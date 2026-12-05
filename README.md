# HashiCorp Vault Onboarding Framework

An opinionated Terraform framework for standardized, self-service onboarding to HashiCorp Vault using identity-based ACL templates, governed secrets paths, and reusable policies.


## HashiCorp Vault Best Practices


This framework implements all of the HashiCorp Vault Best Practices guidance at [Best practices for namespaces and mount paths # General Guidance](https://developer.hashicorp.com/vault/docs/enterprise/namespaces/namespace-structure#general-guidance).

__empahsis added__

* ___Use namepsaces sparingly:___  "The primary purpose of namespaces is to __delineate administrative boundaries.__ [...]  When possible, HashiCorp recommends providing the self-service capability by __implementing an onboarding layer__ rather than directly through Vault.  The onboarding layer can enforce a standard __naming convention, secrets path structure, and templated policies.__"
* ___Leverage Vault identities:___  "It's also critical to understand identity in order to make use of __Vault ACL templates, which can ease policy management.__  [...]  This allows you to avoid having hard-coded policies for use cases that follow a certain pattern broadly"
* ___Understand Vault's mount points:___  "[...]An organization level resources such as Kubernetes auth method and the Active Directory (AD) secrets engine that are __shared and managed at the company level__; therefore, mounted at the company-level namespace."
* ___Graunlarity of paths:___  "When thinking about Vault's logical structure, you want to find the right balance of granularity between the various mounts needed and the roles defined within the mounts."
* ___Standardized onboarding process:___ "One of the pillars behind the Tao of HashiCorp is automation through codification.  [...]  Terraform can also be used to codify Vault configuration tasks such as creation of namespaces, policies, and mounts.  This allows Vault operators to incres their productivity, move quicker, promote repeatable processes, and reduce human error."


## Assumptions and Limitations

This iteration of the framework uses VCS-backed workspaces in HCP Terraform for simplicity of demonstration.  However, any CI/CD pipeline could be used to implement the terraform code in this framework.

The human authentication for applications teams is done via Okta OIDC based on group membership.  Human admin authentication is done via LDAP at auth/admin-ldap and Okta OIDC.

## Bootstrap Credential

The only required bootstrap authentication method is a manually created JWT auth method at `auth/admin-jwt-terraform`. It has a single role, `admin-auth-jwt-terraform`, bound to the `terraform_full_workspace` claim of the `auth-jwt-terraform-<environment>` HCP Terraform workspace. Create it separately in each Vault deployment, replacing the organization, project, and environment placeholders with the values for that deployment:

```shell
vault auth enable -path=admin-jwt-terraform jwt

vault write auth/admin-jwt-terraform/config \
  oidc_discovery_url=https://app.terraform.io \
  bound_issuer=https://app.terraform.io

vault policy write admin-auth-jwt-terraform-policy - <<'EOF'
path "sys/auth/jwt-terraform" {
  capabilities = ["create", "read", "update", "delete", "sudo"]
}

path "sys/mounts/auth/jwt-terraform" {
  capabilities = ["read"]
}

path "sys/mounts/auth/jwt-terraform/tune" {
  capabilities = ["read", "update"]
}

path "auth/jwt-terraform/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "sys/policies/acl/admin-engine-identity-policy" {
  capabilities = ["create", "read", "update", "delete"]
}
EOF

vault write auth/admin-jwt-terraform/role/admin-auth-jwt-terraform \
  role_type=jwt \
  user_claim=terraform_full_workspace \
  bound_audiences=vault.workload.identity \
  bound_claims='{"terraform_full_workspace":"organization:<organization>:project:<project>:workspace:auth-jwt-terraform-<environment>"}' \
  token_policies=admin-auth-jwt-terraform-policy \
  token_ttl=14400
```

## Bootstrap Order

1. Create the bootstrap credential in the target Vault deployment.
2. Apply [`auth-jwt-terraform-<environment>`](auth-jwt-terraform/README.md) using `admin-auth-jwt-terraform`. It creates the regular JWT mount and admin roles.
3. Apply [`engine-identity-<environment>`](engine-identity/README.md) using `admin-engine-identity`. It creates the admin policies and workspace identities.
4. Apply [`engine-kv-<environment>`](engine-kv/README.md), then populate `admin-kv` with the configuration secrets for the remaining components.
5. Apply the remaining workspaces using `admin-default-role`. Apply queued Identity runs as auth workspaces publish aliases.

## Environment Configuration

Use the tfvars file for the Vault deployment ([dev](tfvars-environment/dev.tfvars), [test](tfvars-environment/test.tfvars), or [prod](tfvars-environment/prod.tfvars)). The file's `environments` set selects which application environments the deployment accepts from CSVs. For example, the `dev` deployment accepts `dev`, `dev2`, and `qa`. Each component README lists its CSV inputs, required settings, and defaults. See the [workspace factory](vault-terraform-workspace-factory/README.md) for workspace naming, tfvars selection, and run triggers.

## Configuration Secrets

Store component configuration secrets in `admin-kv`. Each component README lists its path and keys under Environment Configuration. Terraform reads those values through ephemeral resources and passes them to write-only arguments. See the [KV secrets engine](engine-kv/README.md).

## Independent project

This is an independent project and is not affiliated with, sponsored by, or endorsed by HashiCorp, Inc.

HashiCorp and Vault are trademarks of HashiCorp, Inc. Their use here is solely to identify this project's compatibility with HashiCorp Vault. See [TRADEMARKS.md](TRADEMARKS.md) for details.

## License

The source code in this repository is licensed under the [GNU General Public License, version 3](LICENSE). You may use it for any purpose, including commercially, subject to the license terms.

Copyright remains with the respective copyright holders. The license grants permissions to use the code; it does not transfer copyright ownership.

Contributions are accepted under the same license. See [CONTRIBUTING.md](CONTRIBUTING.md).
