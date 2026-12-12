# HashiCorp Vault Onboarding Framework

An opinionated Terraform framework for standardized, self-service onboarding to HashiCorp Vault using identity-based ACL templates, governed secret paths, and reusable policies.

The framework records the application, sub-application, environment, and permissions as metadata on Vault workload identities. Secrets engine role names use the same application, sub-application, and environment values. Vault ACL templates grant access to matching paths at the configured permission level.

To let a GitHub Actions workflow read Azure credentials when deploying `foo` in `dev`, use the following CSV rows. In this example, `dev1` is the GitHub Actions environment.

[`auth-jwt-github.csv`](input-files/auth-jwt-github.csv)

```csv
application,sub-application,environment,permissions,owner,repository,repo-environment
foo,deploy,dev,read,exampleorg,foo,dev1
```

[`engine-azure.csv`](input-files/engine-azure.csv)

```csv
application,sub-application,environment,application-registration-name,application-client-id,application-object-id,ttl
foo,deploy,dev,foo_deploy_dev,a1b2c3d4-e5f6-7890-abcd-ef1234567890,22222222-bbbb-3333-cccc-444444444444,3600
```

## HashiCorp Vault Best Practices

The framework follows HashiCorp's [general guidance on namespace and mount path design](https://developer.hashicorp.com/vault/docs/enterprise/namespaces/namespace-structure#general-guidance). The excerpts below include added emphasis.

- **Use namespaces sparingly.** "The primary purpose of namespaces is to **delineate administrative boundaries.** [...] When possible, HashiCorp recommends providing the self-service capability by **implementing an onboarding layer** rather than directly through Vault. The onboarding layer can enforce a standard **naming convention, secrets path structure, and templated policies.**"
- **Leverage Vault identities.** "It's also critical to understand identity in order to make use of **Vault ACL templates, which can ease policy management.** [...] This allows you to avoid having hard-coded policies for use cases that follow a certain pattern broadly."
- **Understand Vault's mount points.** Shared resources such as Kubernetes auth and the Active Directory (AD) secrets engine can be managed centrally and mounted in a company-level namespace.
- **Granularity of paths.** "When thinking about Vault's logical structure, you want to find the right balance of granularity between the various mounts needed and the roles defined within the mounts."
- **Standardized onboarding process.** "One of the pillars behind the Tao of Hashicorp is automation through codification. [...] Terraform can also be used to codify Vault configuration tasks such as creation of namespaces, policies, and mounts. This allows Vault operators to increase their productivity, move quicker, promote repeatable processes, and reduce human error."

## Assumptions and Limitations

The example uses VCS-backed HCP Terraform workspaces. Other CI/CD pipelines can run the Terraform configurations with Vault authentication and access to the required HCP Terraform workspace outputs.

Application teams sign in through Okta OIDC using group membership. Human administrators sign in through LDAP at `auth/admin-ldap` or through Okta OIDC.

## Bootstrap Credential

Manually configure JWT auth at `auth/admin-jwt-terraform` in each Vault deployment. Its only role, `admin-auth-jwt-terraform`, binds the `terraform_full_workspace` claim to the deployment's `auth-jwt-terraform-<environment>` HCP Terraform workspace. Replace the placeholders with `hcp_terraform_organization`, `hcp_terraform_project`, and `hcp_terraform_workspace_environment` from the deployment's tfvars file.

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

Use the tfvars file for the Vault deployment ([dev](tfvars-environment/dev.tfvars), [test](tfvars-environment/test.tfvars), or [prod](tfvars-environment/prod.tfvars)). The `environments` set determines which application environments the deployment accepts from CSVs. For example, the `dev` deployment accepts `dev`, `dev2`, and `qa`. Each component README lists its inputs, required settings, and defaults. See the [workspace factory](vault-terraform-workspace-factory/README.md) for workspace naming, tfvars selection, and run triggers.

Set `hcp_terraform_organization` and `hcp_terraform_project` to the organization and project that host the framework workspaces. Use the same values in each deployment file and the [workspace factory tfvars](workspace-tfvars/workspace-factory.tfvars).

## Workload Authentication and Secrets Inputs

Workload CSVs start with `application`, `sub-application`, and `environment`. Authentication CSVs then include `permissions` (`read`, `write`, or `readwrite`). The table lists the additional headers in CSV order.

| Auth/engine | Mount | Type | Additional CSV headers |
| --- | --- | --- | --- |
| auth | [`approle-vault`](auth-approle-vault/README.md) | `approle` | — |
| auth | [`jwt-azure`](auth-jwt-azure/README.md) | `jwt` | `application-registration-name`<br>`application-registration-client-id`<br>`application-registration-organization-id` |
| auth | [`jwt-github`](auth-jwt-github/README.md) | `jwt` | `owner`<br>`repository`<br>`repo-environment` |
| auth | [`jwt-harness`](auth-jwt-harness/README.md) | `jwt` | `project-id`<br>`connector-id` |
| auth | [`jwt-kubernetes-<cluster>`](auth-jwt-kubernetes/README.md) | `jwt` | `cluster`<br>`namespace` |
| auth | [`jwt-terraform`](auth-jwt-terraform/README.md) | `jwt` | `organization`<br>`project`<br>`workspace` |
| auth | [`kerberos-ad-<domain>`](auth-kerberos-ad/README.md) | `kerberos` | `domain`<br>`account` |
| auth | [`kerberos-idm-<domain>`](auth-kerberos-idm/README.md) | `kerberos` | `domain`<br>`account` |
| auth | [`ldap-ad-<domain>`](auth-ldap-ad/README.md) | `ldap` | `domain`<br>`account` |
| auth | [`ldap-racf-<domain>`](auth-ldap-racf/README.md) | `ldap` | `domain`<br>`account` |
| auth | [`msi-azure`](auth-msi-azure/README.md) | `azure` | `managed-identity-name`<br>`managed-identity-client-id`<br>`managed-identity-object-id` |
| auth | [`sts-aws`](auth-sts-aws/README.md) | `aws` | `account-name`<br>`account-id`<br>`iam-role` |
| auth | [`tls-certificates`](auth-tls-certificates/README.md) | `cert` | `subject`<br>`issuer` |
| engine | [`ad-<domain>`](engine-ad/README.md) | `ldap` | `domain`<br>`account`<br>`ttl` |
| engine | [`aws`](engine-aws/README.md) | `aws` | `account-name`<br>`account-id`<br>`iam-role`<br>`ttl` |
| engine | [`azure`](engine-azure/README.md) | `azure` | `application-registration-name`<br>`application-client-id`<br>`application-object-id`<br>`ttl` |
| engine | [`identity`](engine-identity/README.md) | `identity` | — |
| engine | [`kubernetes-<cluster>`](engine-kubernetes/README.md) | `kubernetes` | `cluster`<br>`namespace`<br>`service-account`<br>`ttl` |
| engine | [`kv`, `admin-kv`](engine-kv/README.md) | `kv` | — |
| engine | [`mysql`](engine-mysql/README.md) | `database` | `connection`<br>`account`<br>`ttl` |
| engine | [`oracle`](engine-oracle/README.md) | `database` | `connection`<br>`account`<br>`ttl` |
| engine | [`postgres`](engine-postgres/README.md) | `database` | `connection`<br>`account`<br>`ttl` |
| engine | [`racf-<domain>`](engine-racf/README.md) | `ldap` | `domain`<br>`account`<br>`ttl` |
| engine | [`snowflake`](engine-snowflake/README.md) | `database` | `connection`<br>`account`<br>`ttl` |
| engine | [`terraform`](engine-terraform/README.md) | `terraform` | `organization`<br>`team-name`<br>`team-id`<br>`ttl` |

The RACF LDAP row uses the [CSV header defined in Terraform](auth-ldap-racf/locals.tf). KV uses fixed mounts, and Identity reads auth workspace outputs.

## Configuration Secrets

Store component configuration secrets in `admin-kv`. Each component README lists its path and keys under Environment Configuration. Terraform reads those values through ephemeral resources and passes them to write-only arguments. See the [KV secrets engine](engine-kv/README.md).

## Independent Project

This is an independent project and is not affiliated with, sponsored by, or endorsed by HashiCorp, Inc.

HashiCorp and Vault are trademarks of HashiCorp, Inc. Their use here is solely to identify this project's compatibility with HashiCorp Vault. See [TRADEMARKS.md](TRADEMARKS.md) for details.

## License

The source code in this repository is licensed under the [GNU General Public License, version 3](LICENSE). You may use it for any purpose, including commercially, subject to the license terms.

Copyright remains with the respective copyright holders. The license grants permissions to use the code; it does not transfer copyright ownership.

Contributions are accepted under the same license. See [CONTRIBUTING.md](CONTRIBUTING.md).
