resource "sdwan_user_group" "user_group_role" {
  for_each          = { for r in try(local.user_group_roles, []) : r.name => r }
  name              = each.value.name
  description       = try(each.value.description, null)
  max_user_sessions = local.nh_version_supports_uuids ? try(each.value.max_user_sessions, null) : null
  tasks = [for t in try(each.value.tasks, []) : {
    feature    = t.feature
    permission = t.permission
  }]
}
