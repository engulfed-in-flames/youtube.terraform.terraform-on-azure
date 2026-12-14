data "azuread_domains" "demo" {
  only_initial = true
}

data "azuread_client_config" "current" {}

locals {
  domain_name = data.azuread_domains.demo.domains.0.domain_name
  users       = csvdecode(file("${path.module}/data/users.csv"))
}

resource "azuread_user" "users" {
  for_each = { for u in local.users : u.first_name => u }

  user_principal_name = "${lower(each.value.first_name)}.${lower(each.value.last_name)}@hashicorp.com"
  display_name        = "${upper(substr(each.value.first_name, 0, 1))}. ${upper(substr(each.value.last_name, 0, 1))}${substr(each.value.last_name, 1, -1)}"
  mail_nickname       = "${lower(each.value.first_name)}.${lower(each.value.last_name)}"
  password            = "hashicorp${lower(each.value.first_name)}"
  company_name        = "HashiCorp"
  department          = each.value.department
  job_title           = each.value.job_title

  force_password_change = true
}

resource "azuread_group" "education" {
  display_name  = "Education"
  owners        = [data.azuread_client_config.current.object_id]
  mail_enabled  = true
  mail_nickname = "Education"
  types         = ["Unified"]

  members = [for u in azuread_user.users : u if u.department == "education"]
}

resource "azuread_group" "engineer" {
  display_name     = "Engineer"
  owners           = [data.azuread_client_config.current.object_id]
  security_enabled = true

  members = [for u in azuread_user.users : u if u.job_title == "engineer"]
}

output "initial_domain_name" {
  description = "Initial domain name"
  value       = local.domain_name
}

output "users" {
  description = "Mail addresses of the users to register"
  value       = [for u in azuread_user.users : u.user_principal_name]
}

output "education_group_owners" {
  description = "Object IDs of the education group owners"
  value       = azuread_group.education.owners
}

output "engineer_group_owners" {
  description = "Object IDs of the engineer group owners"
  value       = azuread_group.engineer.owners
}

output "education_members" {
  description = "Mail addresses of the members in the education group"
  value       = [for m in azuread_group.education.members : m.user_principal_name]
}

output "engineer_members" {
  description = "Mail addresses of the members in the engineer group"
  value       = [for m in azuread_group.engineer.members : m.user_principal_name]
}
