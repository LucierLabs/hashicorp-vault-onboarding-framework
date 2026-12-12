ephemeral "vault_kv_secret_v2" "terraform_secrets" {
  for_each = var.idm_domains

  mount = "admin-kv"
  name  = "auth-kerberos-idm/${each.key}"
}

resource "vault_auth_backend" "kerberos_idm" {
  for_each = var.idm_domains

  type = "kerberos"
  path = "kerberos-idm-${each.key}"

  tune {
    passthrough_request_headers = ["Authorization"]
    allowed_response_headers    = ["www-authenticate"]
  }
}

resource "vault_kerberos_auth_backend_config" "kerberos_idm" {
  for_each = var.idm_domains

  mount             = vault_auth_backend.kerberos_idm[each.key].path
  keytab_wo         = tostring(ephemeral.vault_kv_secret_v2.terraform_secrets[each.key].data["keytab_wo"])
  keytab_wo_version = each.value.kerberos_keytab_wo_version
  service_account   = each.value.kerberos_service_account
  add_group_aliases = true
}

resource "vault_kerberos_auth_backend_ldap_config" "kerberos_idm" {
  for_each = var.idm_domains

  mount = vault_auth_backend.kerberos_idm[each.key].path
  url   = each.value.kerberos_ldap_url

  binddn              = each.value.kerberos_ldap_bind_dn
  bindpass_wo         = tostring(ephemeral.vault_kv_secret_v2.terraform_secrets[each.key].data["bindpass_wo"])
  bindpass_wo_version = each.value.kerberos_ldap_bindpass_wo_version

  userdn            = each.value.kerberos_ldap_user_dn
  userattr          = "uid"
  userfilter        = "(krbPrincipalName={{.Username}})"
  groupdn           = each.value.kerberos_ldap_group_dn
  groupfilter       = "(&(objectClass=ipaUserGroup)(cn=${each.value.kerberos_ldap_group_name})(member=uid={{.Username}},${each.value.kerberos_ldap_user_dn}))"
  groupattr         = "cn"
  upndomain         = each.value.kerberos_realm
  deny_null_bind    = true
  username_as_alias = true

  token_policies = []
  token_ttl      = var.token_ttl
}
