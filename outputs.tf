output "default_values" {
  description = "All default values."
  value       = local.defaults
}

output "model" {
  description = "Full model."
  value       = local.model
}

output "ownership" {
  description = "What this state manages: manage_global, its local_set, the site IDs whose routers its device resources hold, and the groups, feature profiles, policy objects and tags its entry claims."
  value = {
    manage_global        = local.manage_global
    local_set            = var.local_set
    sites                = sort(local.device_site_ids)
    configuration_groups = sort([for name, owner in local.configuration_group_owner : name if owner != "" && owner == local.local_set_key])
    policy_groups        = sort([for name, owner in local.policy_group_owner : name if owner != "" && owner == local.local_set_key])
    feature_profiles     = sort([for id, owner in local.profile_owner : id if owner == local.local_set_key])
    policy_objects       = sort(local.owned_local_policy_objects)
    tags                 = sort([for name, owner in local.tag_owner : name if owner != "" && owner == local.local_set_key])
  }
  precondition {
    condition     = var.local_set == null || contains(keys(local.local_definitions), local.local_set_key)
    error_message = "local_set ${local.local_set_key} is not an entry of ownership.local_definitions."
  }
  precondition {
    condition     = var.local_set == null || !local.manage_global
    error_message = "local_set is for a site/region state: set manage_global = false."
  }
  precondition {
    condition     = length(local.ownership_bad_modes) == 0
    error_message = "ownership entries with an invalid feature_profiles or policy_objects (a list of names, exclusive or none) or tags (a list of names or none): ${join(", ", local.ownership_bad_modes)}."
  }
  precondition {
    condition     = length(local.ownership_unknown_sites) == 0
    error_message = "ownership lists sites that are not in the data: ${join(", ", distinct(local.ownership_unknown_sites))}."
  }
  precondition {
    condition     = length(local.ownership_bad_sites) == 0
    error_message = "ownership sites must be site IDs or from-to ranges with from <= to: ${join(", ", local.ownership_bad_sites)}."
  }
  precondition {
    condition     = length(local.ownership_duplicate_sites) == 0
    error_message = "Sites in more than one ownership entry: ${join(", ", local.ownership_duplicate_sites)}."
  }
  precondition {
    condition     = length(local.ownership_unknown_items) == 0
    error_message = "ownership claims items that are not in the data (feature profiles: of a configuration or policy group type): ${join("; ", local.ownership_unknown_items)}."
  }
  precondition {
    condition     = length(local.ownership_duplicate_claims) == 0
    error_message = "Items claimed by more than one ownership entry: ${join("; ", local.ownership_duplicate_claims)}."
  }
  precondition {
    condition     = length(local.ownership_router_conflicts) == 0
    error_message = "Routers that more than one ownership entry selects (through sites, a claimed configuration group or a claimed policy group): ${join("; ", local.ownership_router_conflicts)}."
  }
  precondition {
    condition     = length(local.ownership_used_elsewhere) == 0
    error_message = "Claimed items used outside their entry (references only go from a site/region state to the global state; remove the claim): ${join("; ", local.ownership_used_elsewhere)}."
  }
  precondition {
    condition     = length(local.ownership_scope_refs) == 0
    error_message = "Scopes are global, so a group or profile a scope lists must be managed by the global state; remove the claim or the scope entry: ${join("; ", local.ownership_scope_refs)}."
  }
}

output "nac_test_scope" {
  description = "What this state manages, for running nac-test per state: whether it manages the global blocks (settings, hierarchy, topology, tags, scopes, user group roles, classic), and the names of the configuration groups, policy groups, feature profiles, policy objects and tags it manages, plus the sites and routers its device resources deploy. Written to a data file under the key `nac_test_scope`, it lets the test templates render only this state's objects."
  value = {
    manage_global         = local.manage_global
    policy_object_profile = local.manage_global && local.policy_object_profile_in_data
    configuration_groups  = sort([for g in local.configuration_groups : g.name])
    policy_groups         = sort([for g in local.policy_groups : g.name])
    feature_profiles      = { for type, profiles in local.feature_profiles : type => sort([for p in profiles : p.name]) if type != "policy_object_profile" && length(profiles) > 0 }
    policy_objects = {
      for type, objects in try(local.feature_profiles.policy_object_profile, {}) : type => sort([for o in objects : o.name])
      if !contains(local.policy_object_profile_fields, type) && length(objects) > 0
    }
    tags             = sort([for name, owner in local.tag_owner : name if owner == "" ? local.manage_global : owner == local.local_set_key])
    scopes           = sort([for s in local.scopes : s.name])
    user_group_roles = sort([for r in local.user_group_roles : r.name])
    sites            = sort(distinct([for router in local.device_routers : tostring(router.site_id) if !router.handover]))
    routers          = sort([for router in local.device_routers : router.chassis_id if !router.handover])
  }
}
