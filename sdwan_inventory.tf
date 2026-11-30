resource "sdwan_tag" "tag" {
  # A tag lists every router that carries it, whichever state deploys the router. The global state
  # manages every tag no entry claims; a site/region state the tags its entry lists (all their
  # routers and the groups naming them belong to the entry, see the ownership checks).
  for_each    = { for tag, owner in local.tag_owner : tag => tag if owner == "" ? local.manage_global : owner == local.local_set_key }
  name        = each.value
  description = each.value
  devices = [
    for router in local.routers : router.chassis_id if contains(router.tags, each.value)
  ]
}

# Set by the state that deploys the router. Removing the resource only drops it from state, so a
# router handed over to another state keeps its validity.
resource "sdwan_wan_edge_certificate_validate" "wan_edge_certificate_validate" {
  for_each = {
    for router in local.device_routers : router.chassis_id => router
    if router.certificate_validity != null && !router.handover
  }
  chassis_number = each.value.chassis_id
  validity       = each.value.certificate_validity
}

# The WAN edge list is tenant-wide, so only the global state pushes it (settings are global): when a
# validity it manages changes, and whenever SD-WAN Manager reports the controllers out of sync, e.g.
# after a site/region state changed a validity.
resource "sdwan_send_wan_edge_list_to_controllers" "send_wan_edge_list_to_controllers" {
  for_each = try(local.settings.wan_edge_list.send_to_controllers, false) && (length(sdwan_wan_edge_certificate_validate.wan_edge_certificate_validate) > 0 || length(local.local_definitions) > 0) ? toset(["send_to_controllers"]) : toset([])
  version  = sum(concat([0], [for certificate in sdwan_wan_edge_certificate_validate.wan_edge_certificate_validate : certificate.version]))
}
