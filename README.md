# HashiCorp Vault Onboarding Framework

An opinionated Terraform framework for standardized, self-service onboarding to HashiCorp Vault using identity-based ACL templates, governed secrets paths, and reusable policies.

The framework aligns authentication methods and secrets engines by assigned a application, sub-application, environment, and permissions metadata tag to every authentication entity and every secrets engine role/path.  If the tags of the authentication method entity match the tags of the secrets engine role then access with the specified permissions is granted.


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

## Workload CSV Inputs

| auth/engine | name | type | application | subapplication | environment | permissions | input 1 | input 2 | input 3 | input 4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| auth | [`approle-vault`](auth-approle-vault/README.md) | `approle` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` |  |  |  |  |
| auth | [`jwt-azure`](auth-jwt-azure/README.md) | `jwt` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `application-registration-name` | `application-registration-client-id` | `application-registration-organization-id` |  |
| auth | [`jwt-github`](auth-jwt-github/README.md) | `jwt` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `owner` | `repository` | `repo-environment` |  |
| auth | [`jwt-harness`](auth-jwt-harness/README.md) | `jwt` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `project-id` | `connector-id` |  |  |
| auth | [`jwt-kubernetes-<cluster>`](auth-jwt-kubernetes/README.md) | `jwt` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `cluster` | `namespace` |  |  |
| auth | [`jwt-terraform`](auth-jwt-terraform/README.md) | `jwt` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `organization` | `project` | `workspace` |  |
| auth | [`kerberos-ad-<domain>`](auth-kerberos-ad/README.md) | `kerberos` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `domain` | `account` |  |  |
| auth | [`ldap-ad-<domain>`](auth-ldap-ad/README.md) | `ldap` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `domain` | `account` |  |  |
| auth | [`ldap-racf-<domain>`](auth-ldap-racf/README.md) | `ldap` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `domain` | `account` |  |  |
| auth | [`msi-azure`](auth-msi-azure/README.md) | `azure` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `managed-identity-name` | `managed-identity-client-id` | `managed-identity-object-id` |  |
| auth | [`sts-aws`](auth-sts-aws/README.md) | `aws` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `account-name` | `account-id` | `iam-role` |  |
| auth | [`tls-certificates`](auth-tls-certificates/README.md) | `cert` | `application` | `sub-application` | `environment` | `read`, `write`, `readwrite` | `subject` | `issuer` |  |  |
| engine | [`ad-<domain>`](engine-ad/README.md) | `ldap` | `application` | `sub-application` | `environment` |  | `domain` | `account` | `ttl` |  |
| engine | [`aws`](engine-aws/README.md) | `aws` | `application` | `sub-application` | `environment` |  | `account-name` | `account-id` | `iam-role` | `ttl` |
| engine | [`azure`](engine-azure/README.md) | `azure` | `application` | `sub-application` | `environment` |  | `application-registration-name` | `application-client-id` | `application-object-id` | `ttl` |
| engine | [`identity`](engine-identity/README.md) | `identity` |  |  |  |  |  |  |  |  |
| engine | [`kubernetes-<cluster>`](engine-kubernetes/README.md) | `kubernetes` | `application` | `sub-application` | `environment` |  | `cluster` | `namespace` | `service-account` | `ttl` |
| engine | [`kv`, `admin-kv`](engine-kv/README.md) | `kv` |  |  |  |  |  |  |  |  |
| engine | [`mysql`](engine-mysql/README.md) | `database` | `application` | `sub-application` | `environment` |  | `connection` | `account` | `ttl` |  |
| engine | [`oracle`](engine-oracle/README.md) | `database` | `application` | `sub-application` | `environment` |  | `connection` | `account` | `ttl` |  |
| engine | [`postgres`](engine-postgres/README.md) | `database` | `application` | `sub-application` | `environment` |  | `connection` | `account` | `ttl` |  |
| engine | [`racf-<domain>`](engine-racf/README.md) | `ldap` | `application` | `sub-application` | `environment` |  | `domain` | `account` | `ttl` |  |
| engine | [`snowflake`](engine-snowflake/README.md) | `database` | `application` | `sub-application` | `environment` |  | `connection` | `account` | `ttl` |  |
| engine | [`terraform`](engine-terraform/README.md) | `terraform` | `application` | `sub-application` | `environment` |  | `organization` | `team-name` | `team-id` | `ttl` |

The RACF LDAP row uses the [CSV header defined in Terraform](auth-ldap-racf/locals.tf). KV uses fixed mounts, and Identity reads auth workspace outputs.

## Configuration Secrets

Store component configuration secrets in `admin-kv`. Each component README lists its path and keys under Environment Configuration. Terraform reads those values through ephemeral resources and passes them to write-only arguments. See the [KV secrets engine](engine-kv/README.md).

## Independent project

This is an independent project and is not affiliated with, sponsored by, or endorsed by HashiCorp, Inc.

HashiCorp and Vault are trademarks of HashiCorp, Inc. Their use here is solely to identify this project's compatibility with HashiCorp Vault. See [TRADEMARKS.md](TRADEMARKS.md) for details.

## License

The source code in this repository is licensed under the [GNU General Public License, version 3](LICENSE). You may use it for any purpose, including commercially, subject to the license terms.

Copyright remains with the respective copyright holders. The license grants permissions to use the code; it does not transfer copyright ownership.

Contributions are accepted under the same license. See [CONTRIBUTING.md](CONTRIBUTING.md).
