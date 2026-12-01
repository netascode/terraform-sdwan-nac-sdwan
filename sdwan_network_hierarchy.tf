locals {
  # Loop over both type names instead of duplicating this block per type.
  nh_l0_all = flatten([
    for t in ["group", "region"] : [
      for c in try(local.network_hierarchy[t == "group" ? "groups" : "regions"], []) : merge(c, {
        # res_key is the resource key: the data model `key` (kept when the node is renamed),
        # else the name. It is not the name path, so moving the node under another parent at
        # the same level keeps its resource address. `key` below is the internal name path
        # used for lookups; it replaces the data model `key` in these merged objects.
        res_key = try(c.key, c.name)
        key     = c.name
        type    = t
      })
    ]
  ])
  nh_l0_groups  = [for c in local.nh_l0_all : c if c.type == "group"]
  nh_l0_regions = [for c in local.nh_l0_all : c if c.type == "region"]

  nh_l1_all = flatten([
    for c in local.nh_l0_all : flatten([
      for t in ["group", "region"] : [
        for child in try(c[t == "group" ? "groups" : "regions"], []) : merge(child, {
          key            = "${c.key}/${child.name}"
          parent_key     = c.key
          res_key        = try(child.key, child.name)
          parent_res_key = c.res_key
          type           = t
        })
      ]
    ])
  ])
  nh_l1_groups  = [for c in local.nh_l1_all : c if c.type == "group"]
  nh_l1_regions = [for c in local.nh_l1_all : c if c.type == "region"]

  # Copy this block (rename l1->l2, l2->l3) to add an L3 level.
  nh_l2_all = flatten([
    for c in local.nh_l1_all : flatten([
      for t in ["group", "region"] : [
        for child in try(c[t == "group" ? "groups" : "regions"], []) : merge(child, {
          key            = "${c.key}/${child.name}"
          parent_key     = c.key
          res_key        = try(child.key, child.name)
          parent_res_key = c.res_key
          type           = t
        })
      ]
    ])
  ])
  nh_l2_groups  = [for c in local.nh_l2_all : c if c.type == "group"]
  nh_l2_regions = [for c in local.nh_l2_all : c if c.type == "region"]

  nh_all_containers = concat(local.nh_l0_all, local.nh_l1_all, local.nh_l2_all)

  # Scoped to exactly one level below - merging a level's own resources into a
  # map it also reads is a self-dependency cycle.
  nh_l0_names = merge(
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_group_l0 : k => v.name },
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_region_l0 : k => v.name },
  )
  nh_l1_names = merge(
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_group_l1 : k => v.name },
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_region_l1 : k => v.name },
  )
  # Combined across every level - safe because only sites read it, and sites
  # are never one of the maps being merged.
  nh_all_names = merge(
    local.nh_l0_names,
    local.nh_l1_names,
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_group_l2 : k => v.name },
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_region_l2 : k => v.name },
  )

  # Sites: declared directly under Global, or nested under a container at any level.
  nh_sites_flat = concat(
    [for s in try(local.network_hierarchy.sites, []) : merge(s, {
      key            = s.name
      parent_key     = null
      parent_res_key = null
    })],
    flatten([
      for c in local.nh_all_containers : [for s in try(c.sites, []) : merge(s, {
        key            = "${c.key}/${s.name}"
        parent_key     = c.key
        parent_res_key = c.res_key
      })]
    ]),
  )

  # --- lookups used by topology site targeting (see sdwan_features_topology.tf) ---

  # Container name -> hierarchy path (covers regions and groups alike). Keyed
  # by name, so a duplicate name anywhere in the hierarchy surfaces as a
  # Terraform duplicate-key error.
  nh_container_keys = { for c in local.nh_all_containers : c.name => c.key }

  # Container name -> its descendant site names, at any depth. A site is under
  # a container iff its path is prefixed by the container's path; the trailing
  # slash keeps "test" from matching "test-group/...".
  #
  # A region named in a *_site_groups key means the sites under that region, never
  # the region itself: only sites are sent. Manager 20.18.5 rejects a region
  # configured under sites ("Region <name> cannot be configured under sites").
  # Targeting a region itself is level wan_regions with inbound/outbound_regions.
  nh_container_sites_declared = {
    for name, key in local.nh_container_keys : name => [
      for s in local.nh_sites_flat : s.name if startswith(s.key, "${key}/")
    ]
  }

  # Sites and groups the model references but does not declare, read from the
  # Manager (see data.sdwan_network_hierarchy_nodes.topology_unmanaged in
  # sdwan_features_topology.tf). Null when nothing needs resolving.
  nh_ds = try(data.sdwan_network_hierarchy_nodes.topology_unmanaged[0], null)

  # Same for the sites and groups Application Priority traffic policies match on (see
  # data.sdwan_network_hierarchy_nodes.application_priority_unmanaged in
  # sdwan_features_application_priority.tf). Kept out of nh_site_names on purpose: that set
  # decides whether topology sends hierarchy UUIDs, and a model must not switch topology to
  # UUIDs only because an Application Priority sequence names a site the model does not declare.
  nh_ds_application_priority = try(data.sdwan_network_hierarchy_nodes.application_priority_unmanaged[0], null)

  # The "declared" locals feed the data source's names, so the merged locals
  # below must be separate ones; reading the merged set there would be a cycle.
  nh_site_names_declared = toset([for s in local.nh_sites_flat : s.name])

  nh_site_names = setunion(
    local.nh_site_names_declared,
    toset([for s in try(local.nh_ds.resolved_sites, []) : s.name]),
  )
  nh_site_name_to_id = merge(
    { for k, v in sdwan_network_hierarchy_node.network_hierarchy_site : v.name => v.id },
    { for s in try(local.nh_ds.resolved_sites, []) : s.name => s.id },
    { for s in try(local.nh_ds_application_priority.resolved_sites, []) : s.name => s.id },
  )

  # The data source is only ever asked for names the model does not declare, so
  # declared and resolved containers never share a key.
  nh_container_sites = merge(
    local.nh_container_sites_declared,
    try(local.nh_ds.container_sites, {}),
    try(local.nh_ds_application_priority.container_sites, {}),
  )

  # Unset manager_version means 20.18+: site targeting is sent as hierarchy
  # UUIDs, which the 20.18 GUI requires to render sequence match entries.
  # Declare 20.15 (or below) explicitly to send site names instead.
  #
  # try() wraps every step: manager_version can be missing, a single segment,
  # or non-numeric when the module is called directly with var.model.
  nh_version_segments = try(split(".", tostring(local.model.sdwan.manager_version)), [])
  nh_version_supports_uuids = try(
    tonumber(local.nh_version_segments[0]) > 20 ||
    (tonumber(local.nh_version_segments[0]) == 20 && tonumber(local.nh_version_segments[1]) >= 18),
    true,
  )
}

resource "sdwan_network_hierarchy_node" "network_hierarchy_group_l0" {
  for_each     = { for c in local.nh_l0_groups : c.res_key => c }
  name         = each.value.name
  type         = "group"
  description  = try(each.value.description, null)
  parent_group = "Global"
}

resource "sdwan_network_hierarchy_node" "network_hierarchy_region_l0" {
  for_each = { for c in local.nh_l0_regions : c.res_key => c }
  name     = each.value.name
  type     = "region"
  # Default false, not null: the API always returns a concrete false even when
  # unset, and is_secondary isn't Computed, so null here fails Terraform's
  # post-apply consistency check.
  is_secondary = try(each.value.is_secondary, false)
  description  = try(each.value.description, null)
  parent_group = "Global"
}

resource "sdwan_network_hierarchy_node" "network_hierarchy_group_l1" {
  for_each     = { for c in local.nh_l1_groups : c.res_key => c }
  name         = each.value.name
  type         = "group"
  description  = try(each.value.description, null)
  parent_group = local.nh_l0_names[each.value.parent_res_key]
}

resource "sdwan_network_hierarchy_node" "network_hierarchy_region_l1" {
  for_each     = { for c in local.nh_l1_regions : c.res_key => c }
  name         = each.value.name
  type         = "region"
  is_secondary = try(each.value.is_secondary, false)
  description  = try(each.value.description, null)
  parent_group = local.nh_l0_names[each.value.parent_res_key]
}

resource "sdwan_network_hierarchy_node" "network_hierarchy_group_l2" {
  for_each     = { for c in local.nh_l2_groups : c.res_key => c }
  name         = each.value.name
  type         = "group"
  description  = try(each.value.description, null)
  parent_group = local.nh_l1_names[each.value.parent_res_key]
}

resource "sdwan_network_hierarchy_node" "network_hierarchy_region_l2" {
  for_each     = { for c in local.nh_l2_regions : c.res_key => c }
  name         = each.value.name
  type         = "region"
  is_secondary = try(each.value.is_secondary, false)
  description  = try(each.value.description, null)
  parent_group = local.nh_l1_names[each.value.parent_res_key]
}

# Keyed by site_id, which cannot change on the Manager: renaming a site or moving it under
# another group/region is an in-place update instead of a delete and create of the same site_id.
resource "sdwan_network_hierarchy_node" "network_hierarchy_site" {
  for_each     = { for s in local.nh_sites_flat : tostring(s.site_id) => s }
  name         = each.value.name
  type         = "site"
  site_id      = each.value.site_id
  description  = try(each.value.description, null)
  address      = try(each.value.address, null)
  location     = try(each.value.location, null)
  latitude     = try(each.value.latitude, null)
  longitude    = try(each.value.longitude, null)
  parent_group = each.value.parent_key == null ? "Global" : local.nh_all_names[each.value.parent_res_key]
}

# Global-node settings, independent of the group/region/site hierarchy

resource "sdwan_network_hierarchy_cflowd" "network_hierarchy_cflowd" {
  count                  = try(local.network_hierarchy.collectors.cflowd, null) != null ? 1 : 0
  flow_active_timeout    = try(local.network_hierarchy.collectors.cflowd.settings.flow_active_timeout, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.flow_active_timeout)
  flow_inactive_timeout  = try(local.network_hierarchy.collectors.cflowd.settings.flow_inactive_timeout, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.flow_inactive_timeout)
  flow_refresh_time      = try(local.network_hierarchy.collectors.cflowd.settings.flow_refresh_time, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.flow_refresh_time)
  flow_sampling_interval = try(local.network_hierarchy.collectors.cflowd.settings.flow_sampling_interval, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.flow_sampling_interval)
  collect_tloc_loopback  = try(local.network_hierarchy.collectors.cflowd.settings.collect_tloc_loopback, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.collect_tloc_loopback)
  protocol               = try(local.network_hierarchy.collectors.cflowd.settings.protocol, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.protocol)
  collect_tos            = try(local.network_hierarchy.collectors.cflowd.settings.collect_tos, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.collect_tos)
  collect_dscp_output    = try(local.network_hierarchy.collectors.cflowd.settings.collect_dscp_output, local.defaults.sdwan.network_hierarchy.collectors.cflowd.settings.collect_dscp_output)
  collectors = try(local.network_hierarchy.collectors.cflowd.servers, null) == null ? null : [
    for c in local.network_hierarchy.collectors.cflowd.servers : {
      vpn_id             = c.vpn_id
      address            = c.address
      udp_port           = try(c.udp_port, local.defaults.sdwan.network_hierarchy.collectors.cflowd.servers.udp_port)
      export_spread      = try(c.export_spread, local.defaults.sdwan.network_hierarchy.collectors.cflowd.servers.export_spread)
      bfd_metrics_export = try(c.bfd_metrics_export, local.defaults.sdwan.network_hierarchy.collectors.cflowd.servers.bfd_metrics_export)
      export_interval    = try(c.bfd_metrics_export, local.defaults.sdwan.network_hierarchy.collectors.cflowd.servers.bfd_metrics_export) == true ? try(c.export_interval, local.defaults.sdwan.network_hierarchy.collectors.cflowd.servers.export_interval) : null
      source_interface   = try(c.source_interface, null)
    }
  ]
}

resource "sdwan_network_hierarchy_security_logging" "network_hierarchy_security_logging" {
  count = try(local.network_hierarchy.collectors.security_logging, null) != null ? 1 : 0
  high_speed_logging = try(local.network_hierarchy.collectors.security_logging.high_speed_logging_servers, null) == null ? null : [
    for h in local.network_hierarchy.collectors.security_logging.high_speed_logging_servers : {
      vrf       = h.lan_vpn_name
      server_ip = h.server_ip
      port      = try(h.port, local.defaults.sdwan.network_hierarchy.collectors.security_logging.high_speed_logging_servers.port)
    }
  ]
  utd_syslog = try(local.network_hierarchy.collectors.security_logging.external_syslog_server, null) == null ? null : [
    {
      vpn       = local.network_hierarchy.collectors.security_logging.external_syslog_server.lan_vpn_name
      server_ip = local.network_hierarchy.collectors.security_logging.external_syslog_server.server_ip
    }
  ]
}
