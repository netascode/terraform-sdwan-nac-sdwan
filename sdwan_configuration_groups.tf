
resource "sdwan_configuration_group" "configuration_group" {
  for_each    = { for g in local.configuration_groups : g.name => g }
  name        = each.value.name
  description = try(each.value.description, "")
  solution    = "sdwan"
  feature_profile_ids = flatten([
    try(each.value.cli_profile, null) == null ? [] : [local.profile_ids.cli_profiles[each.value.cli_profile]],
    try(each.value.other_profile, null) == null ? [] : [local.profile_ids.other_profiles[each.value.other_profile]],
    try(each.value.policy_object_profile, null) == null ? [] : [local.policy_object_profile_id],
    try(each.value.service_profile, null) == null ? [] : [local.profile_ids.service_profiles[each.value.service_profile]],
    try(each.value.system_profile, null) == null ? [] : [local.profile_ids.system_profiles[each.value.system_profile]],
    try(each.value.transport_profile, null) == null ? [] : [local.profile_ids.transport_profiles[each.value.transport_profile]],
  ])
  feature_versions = length(flatten([
    try(each.value.cli_profile, null) == null ? [] : lookup(local.cli_profile_features_versions, each.value.cli_profile, []),
    try(each.value.other_profile, null) == null ? [] : lookup(local.other_profile_features_versions, each.value.other_profile, []),
    local.configuration_group_policy_object_versions[each.key],
    try(each.value.service_profile, null) == null ? [] : lookup(local.service_profile_features_versions, each.value.service_profile, []),
    try(each.value.system_profile, null) == null ? [] : lookup(local.system_profile_features_versions, each.value.system_profile, []),
    try(each.value.transport_profile, null) == null ? [] : lookup(local.transport_profile_features_versions, each.value.transport_profile, [])
    ])) == 0 ? null : flatten([
    try(each.value.cli_profile, null) == null ? [] : lookup(local.cli_profile_features_versions, each.value.cli_profile, []),
    try(each.value.other_profile, null) == null ? [] : lookup(local.other_profile_features_versions, each.value.other_profile, []),
    local.configuration_group_policy_object_versions[each.key],
    try(each.value.service_profile, null) == null ? [] : lookup(local.service_profile_features_versions, each.value.service_profile, []),
    try(each.value.system_profile, null) == null ? [] : lookup(local.system_profile_features_versions, each.value.system_profile, []),
    try(each.value.transport_profile, null) == null ? [] : lookup(local.transport_profile_features_versions, each.value.transport_profile, [])
  ])
  topology_devices = try(each.value.device_tags, null) == null ? null : [for index, device_tag in try(each.value.device_tags, []) : {
    criteria_attribute = "tag"
    criteria_value     = device_tag.name
    unsupported_features = length(flatten([
      for tag in try(each.value.device_tags, []) :
      [
        for feature in try(tag.features, []) :
        try(local.unsupported_features[each.value.transport_profile][feature], try(local.unsupported_features[each.value.service_profile][feature], null))
        if tag.name != device_tag.name && try(local.unsupported_features[each.value.transport_profile][feature], try(local.unsupported_features[each.value.service_profile][feature], null)) != null
      ]
      ])) == 0 ? null : flatten([
      for tag in try(each.value.device_tags, []) :
      [
        for feature in try(tag.features, []) :
        try(local.unsupported_features[each.value.transport_profile][feature], try(local.unsupported_features[each.value.service_profile][feature], null))
        if tag.name != device_tag.name && try(local.unsupported_features[each.value.transport_profile][feature], try(local.unsupported_features[each.value.service_profile][feature], null)) != null
      ]
    ])
  }]
  topology_site_devices = try(each.value.device_tags, null) == null ? null : 2
  depends_on = [
    sdwan_tag.tag,
    sdwan_policy_object_app_probe_class.policy_object_app_probe_class,
    sdwan_policy_object_application_list.policy_object_application_list,
    sdwan_policy_object_color_list.policy_object_color_list,
    sdwan_policy_object_tloc_list.policy_object_tloc_list,
    sdwan_policy_object_preferred_color_group.policy_object_preferred_color_group,
    sdwan_policy_object_security_data_ipv4_prefix_list.policy_object_security_data_ipv4_prefix_list,
    sdwan_policy_object_security_data_ipv6_prefix_list.policy_object_security_data_ipv6_prefix_list,
    sdwan_policy_object_security_fqdn_list.policy_object_security_fqdn_list,
    sdwan_policy_object_security_geolocation_list.policy_object_security_geolocation_list,
    sdwan_policy_object_security_ips_signature.policy_object_security_ips_signature,
    sdwan_policy_object_security_local_application_list.policy_object_security_local_application_list,
    sdwan_policy_object_security_local_domain_list.policy_object_security_local_domain_list,
    sdwan_policy_object_security_object_group.policy_object_security_object_group,
    sdwan_policy_object_security_port_list.policy_object_security_port_list,
    sdwan_policy_object_security_protocol_list.policy_object_security_protocol_list,
    sdwan_policy_object_security_rule_set.policy_object_security_rule_set,
    sdwan_policy_object_security_url_allow_list.policy_object_security_url_allow_list,
    sdwan_policy_object_security_url_block_list.policy_object_security_url_block_list,
    sdwan_policy_object_security_zone.policy_object_security_zone,
    sdwan_policy_object_sla_class_list.policy_object_sla_class_list,
    sdwan_policy_object_unified_advanced_inspection_profile.policy_object_unified_advanced_inspection_profile,
    sdwan_policy_object_unified_advanced_malware_protection.policy_object_unified_advanced_malware_protection,
    sdwan_policy_object_unified_intrusion_prevention.policy_object_unified_intrusion_prevention,
    sdwan_policy_object_unified_url_filtering.policy_object_unified_url_filtering
  ]
  lifecycle {
    create_before_destroy = true
    # Features per device tag need the feature IDs, which only the state that manages the profile
    # has: fail the plan instead of dropping a feature that isn't found.
    precondition {
      condition = length([
        for feature in flatten([for tag in try(each.value.device_tags, []) : try(tag.features, [])]) : feature
        if try(local.unsupported_features[each.value.transport_profile][feature], local.unsupported_features[each.value.service_profile][feature], null) == null
        ]) == 0 || alltrue([
        for type, key in { transport_profiles = "transport_profile", service_profiles = "service_profile" } :
        try(each.value[key], null) == null || contains([for p in try(local.feature_profiles[type], []) : p.name], try(each.value[key], ""))
      ])
      error_message = "Configuration group ${each.key} lists features per device tag that aren't in a transport or service profile this state manages: ${join(", ", [for feature in flatten([for tag in try(each.value.device_tags, []) : try(tag.features, [])]) : feature if try(local.unsupported_features[each.value.transport_profile][feature], local.unsupported_features[each.value.service_profile][feature], null) == null])}. Claim the profile that holds them with the group (ownership)."
    }
  }
}

resource "sdwan_configuration_group_devices" "configuration_group_devices" {
  # One per group the routers of this state use, whichever state manages the group. The version is
  # known only when this state manages the group; otherwise a group change reaches the devices through
  # SD-WAN Manager's out-of-date flag.
  for_each                    = toset([for router in local.device_routers : router.configuration_group if router.configuration_group != null])
  configuration_group_id      = local.configuration_group_ids[each.key]
  configuration_group_version = try(sdwan_configuration_group.configuration_group[each.key].version, null)
  solution                    = "sdwan"
  # Keyed by chassis ID: adding, removing or changing one router shows only that router in the plan.
  devices = {
    for router in local.device_routers : router.chassis_id => {
      topology_label = try(router.topology_label, null)
      deploy         = try(router.configuration_group_deploy, local.defaults.sdwan.sites.routers.configuration_group_deploy)
      # Keyed by name: a changed value shows only that variable in the plan.
      variables = try(length(router.device_variables) == 0, true) ? null : {
        for name, value in router.device_variables : (name == "region_id" ? "region-id" : name) => {
          value = length(lookup(local.configuration_group_route_policy_variable_types[each.key], name, [])) == 0 ? try(tostring(value), null) : (
            local.route_policy_ids[local.configuration_group_route_policy_variable_types[each.key][name][0]][local.configuration_group_route_policy_profiles[each.key][local.configuration_group_route_policy_variable_types[each.key][name][0]].name][tostring(value)]
          )
          list_value = try(tolist(value), null)
        }
      }
    } if router.configuration_group == each.key && !router.handover
  }
  # Routers of handover_sites leave this state without a release. The instance stays, with no devices,
  # when they were its last routers, so the handover is an update, not a delete that releases them.
  retain_devices = length([for router in local.device_routers : router if router.configuration_group == each.key && router.handover]) == 0 ? null : [
    for router in local.device_routers : router.chassis_id if router.configuration_group == each.key && router.handover
  ]
  # Certificate validity and the WAN edge list push come before the deploy.
  depends_on = [sdwan_tag.tag, sdwan_wan_edge_certificate_validate.wan_edge_certificate_validate, sdwan_send_wan_edge_list_to_controllers.send_wan_edge_list_to_controllers]
  lifecycle {
    precondition {
      condition = alltrue([
        for use in local.route_policy_variable_uses : use.group != each.key || (
          length(local.configuration_group_route_policy_variable_types[use.group][use.variable]) == 1 &&
          try(contains(local.route_policy_names[use.type][use.profile], use.policy), false)
        )
      ])
      error_message = "Configuration group ${each.key} has invalid route-policy device variables: ${join(", ", [for use in local.route_policy_variable_uses : "${use.device}/${use.variable} (${use.type}/${use.profile}: ${use.policy == null ? "non-scalar value" : use.policy})" if use.group == each.key && (length(local.configuration_group_route_policy_variable_types[use.group][use.variable]) != 1 || !try(contains(local.route_policy_names[use.type][use.profile], use.policy), false))])}. Use a policy name in the assigned profile and distinct variable names across profile types."
    }
  }
}

locals {
  # Register feature collections here when they expose route_policy_variable at the feature or
  # redistributes level. Other paths require explicit extraction when their support is added.
  route_policy_feature_collections = {
    service_profiles   = ["ospf_features", "ospfv3_ipv4_features", "ospfv3_ipv6_features"]
    transport_profiles = []
  }
  route_policy_variable_names_by_profile = {
    for type, collections in local.route_policy_feature_collections : type => {
      for profile in try(local.model_feature_profiles[type], []) : profile.name => toset(compact(flatten([
        for collection in collections : [
          for feature in try(profile[collection], []) : concat(
            [try(feature.route_policy_variable, null)],
            [for redistribute in try(feature.redistributes, []) : try(redistribute.route_policy_variable, null)]
          )
        ]
      ])))
    }
  }
  route_policy_names = {
    for type in keys(local.route_policy_feature_collections) : type => {
      for profile in try(local.model_feature_profiles[type], []) : profile.name => [
        for policy in try(profile.route_policies, []) : policy.name
      ]
    }
  }
  configuration_group_profiles = {
    for group_name in toset([for router in local.device_routers : router.configuration_group if router.configuration_group != null]) :
    group_name => try(one([for group in local.model_configuration_groups : group if group.name == group_name]), {})
  }
  configuration_group_route_policy_profiles = {
    for group_name, group in local.configuration_group_profiles : group_name => {
      for attribute, type in { service_profile = "service_profiles", transport_profile = "transport_profiles" } : type => {
        name                                   = try(group[attribute], null)
        variables                              = try(local.route_policy_variable_names_by_profile[type][group[attribute]], toset([]))
      }
    }
  }
  configuration_group_route_policy_variable_types = {
    for group_name, profiles in local.configuration_group_route_policy_profiles : group_name => {
      for item in flatten([
        for type, profile in profiles : [for name in profile.variables : { name = name, type = type }]
      ]) : item.name => item.type...
    }
  }
  route_policy_variable_uses = flatten([
    for router in local.device_routers : [
      for name, value in try({ for name, value in router.device_variables : name => value }, {}) : [
        for type in lookup(local.configuration_group_route_policy_variable_types[router.configuration_group], name, []) : {
          group    = router.configuration_group
          device   = router.chassis_id
          variable = name
          type     = type
          profile  = local.configuration_group_route_policy_profiles[router.configuration_group][type].name
          policy   = try(tostring(value), null)
        }
      ] if !router.handover && router.configuration_group != null
    ]
  ])
  external_route_policy_uses = {
    for use in local.route_policy_variable_uses : jsonencode([use.type, use.profile, use.policy]) => use...
    if try(contains(local.route_policy_names[use.type][use.profile], use.policy), false) &&
    !contains([for profile in try(local.feature_profiles[use.type], []) : profile.name], use.profile)
  }
  external_route_policy_profiles = {
    for type in keys(local.route_policy_feature_collections) : type => toset([
      for uses in values(local.external_route_policy_uses) : uses[0].profile
      if uses[0].type == type && !contains(local.profile_lookups[type], uses[0].profile)
    ])
  }
}

data "sdwan_service_feature_profile" "route_policy_lookup" {
  for_each = local.external_route_policy_profiles.service_profiles
  name     = each.key
}

data "sdwan_transport_feature_profile" "route_policy_lookup" {
  for_each = local.external_route_policy_profiles.transport_profiles
  name     = each.key
}

data "sdwan_service_route_policy_feature" "route_policy_lookup" {
  for_each           = { for key, uses in local.external_route_policy_uses : key => uses[0] if uses[0].type == "service_profiles" }
  feature_profile_id = try(local.profile_ids.service_profiles[each.value.profile], data.sdwan_service_feature_profile.route_policy_lookup[each.value.profile].id)
  name               = each.value.policy
}

data "sdwan_transport_route_policy_feature" "route_policy_lookup" {
  for_each           = { for key, uses in local.external_route_policy_uses : key => uses[0] if uses[0].type == "transport_profiles" }
  feature_profile_id = try(local.profile_ids.transport_profiles[each.value.profile], data.sdwan_transport_feature_profile.route_policy_lookup[each.value.profile].id)
  name               = each.value.policy
}

locals {
  route_policy_ids = {
    service_profiles = {
      for profile in try(local.model_feature_profiles.service_profiles, []) : profile.name => merge(
        { for policy in try(profile.route_policies, []) : policy.name => sdwan_service_route_policy_feature.service_route_policy_feature["${profile.name}-${policy.name}"].id if contains([for p in try(local.feature_profiles.service_profiles, []) : p.name], profile.name) },
        { for key, uses in local.external_route_policy_uses : uses[0].policy => data.sdwan_service_route_policy_feature.route_policy_lookup[key].id if uses[0].type == "service_profiles" && uses[0].profile == profile.name }
      )
    }
    transport_profiles = {
      for profile in try(local.model_feature_profiles.transport_profiles, []) : profile.name => merge(
        { for policy in try(profile.route_policies, []) : policy.name => sdwan_transport_route_policy_feature.transport_route_policy_feature["${profile.name}-${policy.name}"].id if contains([for p in try(local.feature_profiles.transport_profiles, []) : p.name], profile.name) },
        { for key, uses in local.external_route_policy_uses : uses[0].policy => data.sdwan_transport_route_policy_feature.route_policy_lookup[key].id if uses[0].type == "transport_profiles" && uses[0].profile == profile.name }
      )
    }
  }
}

locals {
  cli_profile_features_versions = {
    for profile in try(local.feature_profiles.cli_profiles, []) : profile.name => flatten([
      try(profile.config, null) == null ? [] : [sdwan_cli_config_feature.cli_config_feature["${profile.name}-config"].version],
    ])
  }
  other_profile_features_versions = {
    for profile in try(local.feature_profiles.other_profiles, []) : profile.name => flatten([
      try(profile.thousandeyes, null) == null ? [] : [sdwan_other_thousandeyes_feature.other_thousandeyes_feature["${profile.name}-thousandeyes"].version],
      try(profile.trustsec, null) == null ? [] : [sdwan_other_trustsec_feature.other_trustsec_feature["${profile.name}-trustsec"].version],
      try(profile.ucse, null) == null ? [] : [sdwan_other_ucse_feature.other_ucse_feature["${profile.name}-ucse"].version],
    ])
  }
  # Policy objects that system, transport and service features can reference (the other types are
  # used by policy and topology groups only).
  configuration_group_policy_objects = flatten([
    for objects in [
      sdwan_policy_object_as_path_list.policy_object_as_path_list,
      sdwan_policy_object_data_ipv4_prefix_list.policy_object_data_ipv4_prefix_list,
      sdwan_policy_object_data_ipv6_prefix_list.policy_object_data_ipv6_prefix_list,
      sdwan_policy_object_expanded_community_list.policy_object_expanded_community_list,
      sdwan_policy_object_extended_community_list.policy_object_extended_community_list,
      sdwan_policy_object_ipv4_prefix_list.policy_object_ipv4_prefix_list,
      sdwan_policy_object_ipv6_prefix_list.policy_object_ipv6_prefix_list,
      sdwan_policy_object_mirror.policy_object_mirror,
      sdwan_policy_object_policer.policy_object_policer,
      sdwan_policy_object_standard_community_list.policy_object_standard_community_list,
    ] : [for name, object in objects : { name = name, version = object.version }]
  ])
  # Versions of the policy objects each profile references, so that a change to an object redeploys
  # only the groups that use it. An object is referenced when its name appears as a string value in
  # the profile's data; a false match only adds a version.
  profile_policy_object_versions = {
    for type in ["service_profiles", "system_profiles", "transport_profiles"] : type => {
      for profile in try(local.feature_profiles[type], []) : profile.name => [
        for object in local.configuration_group_policy_objects : object.version if strcontains(jsonencode(profile), jsonencode(object.name))
      ]
    }
  }
  configuration_group_policy_object_versions = {
    for g in local.configuration_groups : g.name => flatten([
      for type, key in { service_profiles = "service_profile", system_profiles = "system_profile", transport_profiles = "transport_profile" } :
      try(local.profile_policy_object_versions[type][g[key]], [])
    ])
  }
  service_profile_features_versions = {
    for profile in try(local.feature_profiles.service_profiles, []) : profile.name => flatten([
      try(profile.appqoe_features, null) == null ? [] : [for appqoe_feature in try(profile.appqoe_features, []) : [
        sdwan_service_appqoe_feature.service_appqoe_feature["${profile.name}-${appqoe_feature.name}"].version
      ]],
      try(profile.bgp_features, null) == null ? [] : [for bgp_feature in try(profile.bgp_features, []) : [
        sdwan_service_routing_bgp_feature.service_routing_bgp_feature["${profile.name}-${bgp_feature.name}"].version
      ]],
      try(profile.dhcp_servers, null) == null ? [] : [for dhcp_server in try(profile.dhcp_servers, []) : [
        sdwan_service_dhcp_server_feature.service_dhcp_server_feature["${profile.name}-${dhcp_server.name}"].version
      ]],
      try(profile.dual_router_ha_features, null) == null ? [] : [for dual_router_ha_feature in try(profile.dual_router_ha_features, []) : [
        sdwan_service_dual_router_ha_feature.service_dual_router_ha_feature["${profile.name}-${dual_router_ha_feature.name}"].version
      ]],
      try(profile.eigrp_features, null) == null ? [] : [for eigrp_feature in try(profile.eigrp_features, []) : [
        sdwan_service_routing_eigrp_feature.service_routing_eigrp_feature["${profile.name}-${eigrp_feature.name}"].version
      ]],
      try(profile.ipv4_acls, null) == null ? [] : [for ipv4_acl in try(profile.ipv4_acls, []) : [
        sdwan_service_ipv4_acl_feature.service_ipv4_acl_feature["${profile.name}-${ipv4_acl.name}"].version
      ]],
      try(profile.ipv4_tracker_groups, null) == null ? [] : [for ipv4_tracker_group in try(profile.ipv4_tracker_groups, []) : [
        sdwan_service_tracker_group_feature.service_tracker_group_feature["${profile.name}-${ipv4_tracker_group.name}"].version
      ]],
      try(profile.ipv4_trackers, null) == null ? [] : [for ipv4_tracker in try(profile.ipv4_trackers, []) : [
        sdwan_service_tracker_feature.service_tracker_feature["${profile.name}-${ipv4_tracker.name}"].version
      ]],
      try(profile.ipv6_acls, null) == null ? [] : [for ipv6_acl in try(profile.ipv6_acls, []) : [
        sdwan_service_ipv6_acl_feature.service_ipv6_acl_feature["${profile.name}-${ipv6_acl.name}"].version
      ]],
      try(profile.lan_vpns, null) == null ? [] : [for lan_vpn in try(profile.lan_vpns, []) : [
        sdwan_service_lan_vpn_feature.service_lan_vpn_feature["${profile.name}-${lan_vpn.name}"].version,
        try(lan_vpn.bgp, null) == null ? [] : [sdwan_service_lan_vpn_feature_associate_routing_bgp_feature.service_lan_vpn_feature_associate_routing_bgp_feature["${profile.name}-${lan_vpn.name}-routing_bgp"].version],
        try(lan_vpn.eigrp, null) == null ? [] : [sdwan_service_lan_vpn_feature_associate_routing_eigrp_feature.service_lan_vpn_feature_associate_routing_eigrp_feature["${profile.name}-${lan_vpn.name}-routing_eigrp"].version],
        try(lan_vpn.multicast, null) == null ? [] : [sdwan_service_lan_vpn_feature_associate_multicast_feature.service_lan_vpn_feature_associate_multicast_feature["${profile.name}-${lan_vpn.name}-routing_multicast"].version],
        try(lan_vpn.ospf, null) == null ? [] : [sdwan_service_lan_vpn_feature_associate_routing_ospf_feature.service_lan_vpn_feature_associate_routing_ospf_feature["${profile.name}-${lan_vpn.name}-routing_ospf"].version],
        try(lan_vpn.ospfv3_ipv4, null) == null ? [] : [sdwan_service_lan_vpn_feature_associate_routing_ospfv3_ipv4_feature.service_lan_vpn_feature_associate_routing_ospfv3_ipv4_feature["${profile.name}-${lan_vpn.name}-routing_ospfv3_ipv4"].version],
        try(lan_vpn.ospfv3_ipv6, null) == null ? [] : [sdwan_service_lan_vpn_feature_associate_routing_ospfv3_ipv6_feature.service_lan_vpn_feature_associate_routing_ospfv3_ipv6_feature["${profile.name}-${lan_vpn.name}-routing_ospfv3_ipv6"].version],
        try(lan_vpn.ethernet_interfaces, null) == null ? [] : [for interface in try(lan_vpn.ethernet_interfaces, []) : [
          sdwan_service_lan_vpn_interface_ethernet_feature.service_lan_vpn_interface_ethernet_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].version,
          try(interface.ipv4_tracker, null) == null ? [] : [sdwan_service_lan_vpn_interface_ethernet_feature_associate_tracker_feature.service_lan_vpn_interface_ethernet_feature_associate_tracker_feature["${profile.name}-${lan_vpn.name}-${interface.name}-tracker"].version],
          try(interface.ipv4_tracker_group, null) == null ? [] : [sdwan_service_lan_vpn_interface_ethernet_feature_associate_tracker_group_feature.service_lan_vpn_interface_ethernet_feature_associate_tracker_group_feature["${profile.name}-${lan_vpn.name}-${interface.name}-trackergroup"].version],
          try(interface.dhcp_server, null) == null ? [] : [sdwan_service_lan_vpn_interface_ethernet_feature_associate_dhcp_server_feature.service_lan_vpn_interface_ethernet_feature_associate_dhcp_server_feature["${profile.name}-${lan_vpn.name}-${interface.name}-dhcp_server"].version],
        ] if try(interface.port_channel_member_interface, false) == false],
        try(lan_vpn.ethernet_interfaces, null) == null ? [] : [for interface in try(lan_vpn.ethernet_interfaces, []) : [
          sdwan_service_lan_vpn_interface_ethernet_feature.service_lan_vpn_interface_ethernet_member_link_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].version,
        ] if try(interface.port_channel_member_interface, false) == true],
        try(lan_vpn.gre_interfaces, null) == null ? [] : [for interface in try(lan_vpn.gre_interfaces, []) : [
          sdwan_service_lan_vpn_interface_gre_feature.service_lan_vpn_interface_gre_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].version
        ]],
        try(lan_vpn.ipsec_interfaces, null) == null ? [] : [for interface in try(lan_vpn.ipsec_interfaces, []) : [
          sdwan_service_lan_vpn_interface_ipsec_feature.service_lan_vpn_interface_ipsec_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].version
        ]],
        try(lan_vpn.svi_interfaces, null) == null ? [] : [for interface in try(lan_vpn.svi_interfaces, []) : [
          sdwan_service_lan_vpn_interface_svi_feature.service_lan_vpn_interface_svi_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].version,
          try(interface.dhcp_server, null) == null ? [] : [sdwan_service_lan_vpn_interface_svi_feature_associate_dhcp_server_feature.service_lan_vpn_interface_svi_feature_associate_dhcp_server_feature["${profile.name}-${lan_vpn.name}-${interface.name}-dhcp_server"].version],
        ]],
      ]],
      try(profile.multicast_features, null) == null ? [] : [for multicast_feature in try(profile.multicast_features, []) : [
        sdwan_service_multicast_feature.service_multicast_feature["${profile.name}-${multicast_feature.name}"].version
      ]],
      try(profile.object_tracker_groups, null) == null ? [] : [for object_tracker_group in try(profile.object_tracker_groups, []) : [
        sdwan_service_object_tracker_group_feature.service_object_tracker_group_feature["${profile.name}-${object_tracker_group.name}"].version
      ]],
      try(profile.object_trackers, null) == null ? [] : [for object_tracker in try(profile.object_trackers, []) : [
        sdwan_service_object_tracker_feature.service_object_tracker_feature["${profile.name}-${object_tracker.name}"].version
      ]],
      try(profile.ospf_features, null) == null ? [] : [for ospf_feature in try(profile.ospf_features, []) : [
        sdwan_service_routing_ospf_feature.service_routing_ospf_feature["${profile.name}-${ospf_feature.name}"].version
      ]],
      try(profile.ospfv3_ipv4_features, null) == null ? [] : [for ospfv3_ipv4_feature in try(profile.ospfv3_ipv4_features, []) : [
        sdwan_service_routing_ospfv3_ipv4_feature.service_routing_ospfv3_ipv4_feature["${profile.name}-${ospfv3_ipv4_feature.name}"].version
      ]],
      try(profile.ospfv3_ipv6_features, null) == null ? [] : [for ospfv3_ipv6_feature in try(profile.ospfv3_ipv6_features, []) : [
        sdwan_service_routing_ospfv3_ipv6_feature.service_routing_ospfv3_ipv6_feature["${profile.name}-${ospfv3_ipv6_feature.name}"].version
      ]],
      try(profile.route_policies, null) == null ? [] : [for route_policy in try(profile.route_policies, []) : [
        sdwan_service_route_policy_feature.service_route_policy_feature["${profile.name}-${route_policy.name}"].version
      ]],
      try(profile.switchport_features, null) == null ? [] : [for switchport_feature in try(profile.switchport_features, []) : [
        sdwan_service_switchport_feature.service_switchport_feature["${profile.name}-${switchport_feature.name}"].version
      ]],
    ])
  }
  system_profile_features_versions = {
    for profile in try(local.feature_profiles.system_profiles, []) : profile.name => flatten([
      try(profile.aaa, null) == null ? [] : [sdwan_system_aaa_feature.system_aaa_feature["${profile.name}-aaa"].version],
      try(profile.banner, null) == null ? [] : [sdwan_system_banner_feature.system_banner_feature["${profile.name}-banner"].version],
      try(profile.basic, null) == null ? [] : [sdwan_system_basic_feature.system_basic_feature["${profile.name}-basic"].version],
      try(profile.bfd, null) == null ? [] : [sdwan_system_bfd_feature.system_bfd_feature["${profile.name}-bfd"].version],
      try(profile.ca_certificate, null) == null ? [] : [sdwan_system_ca_certificate_feature.system_ca_certificate_feature["${profile.name}-ca_cert"].version],
      try(profile.flexible_port_speed, null) == null ? [] : [sdwan_system_flexible_port_speed_feature.system_flexible_port_speed_feature["${profile.name}-flexible_port_speed"].version],
      try(profile.global, null) == null ? [] : [sdwan_system_global_feature.system_global_feature["${profile.name}-global"].version],
      try(profile.ipv4_device_access_policy, null) == null ? [] : [sdwan_system_ipv4_device_access_feature.system_ipv4_device_access_feature["${profile.name}-ipv4_device_access_policy"].version],
      try(profile.ipv6_device_access_policy, null) == null ? [] : [sdwan_system_ipv6_device_access_feature.system_ipv6_device_access_feature["${profile.name}-ipv6_device_access_policy"].version],
      try(profile.logging, null) == null ? [] : [sdwan_system_logging_feature.system_logging_feature["${profile.name}-logging"].version],
      try(profile.mrf, null) == null ? [] : [sdwan_system_mrf_feature.system_mrf_feature["${profile.name}-mrf"].version],
      try(profile.ntp, null) == null ? [] : [sdwan_system_ntp_feature.system_ntp_feature["${profile.name}-ntp"].version],
      try(profile.omp, null) == null ? [] : [sdwan_system_omp_feature.system_omp_feature["${profile.name}-omp"].version],
      try(profile.performance_monitoring, null) == null ? [] : [sdwan_system_performance_monitoring_feature.system_performance_monitoring_feature["${profile.name}-perfmonitor"].version],
      try(profile.security, null) == null ? [] : [sdwan_system_security_feature.system_security_feature["${profile.name}-security"].version],
      try(profile.snmp, null) == null ? [] : [sdwan_system_snmp_feature.system_snmp_feature["${profile.name}-snmp"].version],
    ])
  }
  transport_profile_features_versions = {
    for profile in try(local.feature_profiles.transport_profiles, []) : profile.name => flatten([
      try(profile.bgp_features, null) == null ? [] : [for bgp_feature in try(profile.bgp_features, []) : [
        sdwan_transport_routing_bgp_feature.transport_routing_bgp_feature["${profile.name}-${bgp_feature.name}"].version
      ]],
      try(profile.cellular_controllers, null) == null ? [] : [for cellular_controller in try(profile.cellular_controllers, []) : [
        sdwan_transport_cellular_controller_feature.transport_cellular_controller_feature["${profile.name}-${cellular_controller.name}"].version
      ]],
      try(profile.cellular_profiles, null) == null ? [] : [for cellular_profile in try(profile.cellular_profiles, []) : [
        sdwan_transport_cellular_profile_feature.transport_cellular_profile_feature["${profile.name}-${cellular_profile.name}"].version
      ]],
      try(profile.gps_features, null) == null ? [] : [for gps_feature in try(profile.gps_features, []) : [
        sdwan_transport_gps_feature.transport_gps_feature["${profile.name}-${gps_feature.name}"].version
      ]],
      try(profile.ipv4_acls, null) == null ? [] : [for ipv4_acl in try(profile.ipv4_acls, []) : [
        sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${profile.name}-${ipv4_acl.name}"].version
      ]],
      try(profile.ipv4_tracker_groups, null) == null ? [] : [for ipv4_tracker_group in try(profile.ipv4_tracker_groups, []) : [
        sdwan_transport_tracker_group_feature.transport_tracker_group_feature["${profile.name}-${ipv4_tracker_group.name}"].version
      ]],
      try(profile.ipv4_trackers, null) == null ? [] : [for ipv4_tracker in try(profile.ipv4_trackers, []) : [
        sdwan_transport_tracker_feature.transport_tracker_feature["${profile.name}-${ipv4_tracker.name}"].version
      ]],
      try(profile.ipv6_acls, null) == null ? [] : [for ipv6_acl in try(profile.ipv6_acls, []) : [
        sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${profile.name}-${ipv6_acl.name}"].version
      ]],
      try(profile.ipv6_tracker_groups, null) == null ? [] : [for ipv6_tracker_group in try(profile.ipv6_tracker_groups, []) : [
        sdwan_transport_ipv6_tracker_group_feature.transport_ipv6_tracker_group_feature["${profile.name}-${ipv6_tracker_group.name}"].version
      ]],
      try(profile.ipv6_trackers, null) == null ? [] : [for ipv6_tracker in try(profile.ipv6_trackers, []) : [
        sdwan_transport_ipv6_tracker_feature.transport_ipv6_tracker_feature["${profile.name}-${ipv6_tracker.name}"].version
      ]],
      try(profile.management_vpn, null) == null ? [] : [sdwan_transport_management_vpn_feature.transport_management_vpn_feature["${profile.name}-management_vpn"].version],
      try(profile.management_vpn.ethernet_interfaces, null) == null ? [] : [for interface in try(profile.management_vpn.ethernet_interfaces, []) : [
        sdwan_transport_management_vpn_interface_ethernet_feature.transport_management_vpn_interface_ethernet_feature["${profile.name}-management_vpn-${interface.name}"].version
      ]],
      try(profile.ospf_features, null) == null ? [] : [for ospf_feature in try(profile.ospf_features, []) : [
        sdwan_transport_routing_ospf_feature.transport_routing_ospf_feature["${profile.name}-${ospf_feature.name}"].version
      ]],
      try(profile.route_policies, null) == null ? [] : [for route_policy in try(profile.route_policies, []) : [
        sdwan_transport_route_policy_feature.transport_route_policy_feature["${profile.name}-${route_policy.name}"].version
      ]],
      try(profile.wan_vpn, null) == null ? [] : [sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${profile.name}-wan_vpn"].version],
      try(profile.wan_vpn.bgp, null) == null ? [] : [sdwan_transport_wan_vpn_feature_associate_routing_bgp_feature.transport_wan_vpn_feature_associate_routing_bgp_feature["${profile.name}-wan_vpn-routing_bgp"].version],
      try(profile.wan_vpn.ospf, null) == null ? [] : [sdwan_transport_wan_vpn_feature_associate_routing_ospf_feature.transport_wan_vpn_feature_associate_routing_ospf_feature["${profile.name}-wan_vpn-routing_ospf"].version],
      try(profile.wan_vpn.cellular_interfaces, null) == null ? [] : [for interface in try(profile.wan_vpn.cellular_interfaces, []) : [
        sdwan_transport_wan_vpn_interface_cellular_feature.transport_wan_vpn_interface_cellular_feature["${profile.name}-wan_vpn-${interface.name}"].version,
        try(interface.ipv4_tracker, null) == null ? [] : [sdwan_transport_wan_vpn_interface_cellular_feature_associate_tracker_feature.transport_wan_vpn_interface_cellular_feature_associate_tracker_feature["${profile.name}-wan_vpn-${interface.name}-tracker"].version],
        try(interface.ipv4_tracker_group, null) == null ? [] : [sdwan_transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature.transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature["${profile.name}-wan_vpn-${interface.name}-trackergroup"].version],
      ]],
      try(profile.wan_vpn.dsl_ipoe_interfaces, null) == null ? [] : [for interface in try(profile.wan_vpn.dsl_ipoe_interfaces, []) : [
        sdwan_transport_wan_vpn_interface_dsl_ipoe_feature.transport_wan_vpn_interface_dsl_ipoe_feature["${profile.name}-wan_vpn-${interface.name}"].version,
      ]],
      try(profile.wan_vpn.ethernet_interfaces, null) == null ? [] : [for interface in try(profile.wan_vpn.ethernet_interfaces, []) : [
        sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature["${profile.name}-wan_vpn-${interface.name}"].version,
        try(interface.ipv4_tracker, null) == null ? [] : [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature.transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature["${profile.name}-wan_vpn-${interface.name}-tracker"].version],
        try(interface.ipv4_tracker_group, null) == null ? [] : [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature.transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature["${profile.name}-wan_vpn-${interface.name}-trackergroup"].version],
        try(interface.ipv6_tracker, null) == null ? [] : [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature.transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature["${profile.name}-wan_vpn-${interface.name}-ipv6_tracker"].version],
        try(interface.ipv6_tracker_group, null) == null ? [] : [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature.transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature["${profile.name}-wan_vpn-${interface.name}-ipv6_trackergroup"].version],
      ] if try(interface.port_channel_member_interface, false) == false],
      try(profile.wan_vpn.ethernet_interfaces, null) == null ? [] : [for interface in try(profile.wan_vpn.ethernet_interfaces, []) : [
        sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_member_link_feature["${profile.name}-wan_vpn-${interface.name}"].version,
      ] if try(interface.port_channel_member_interface, false) == true],
      try(profile.wan_vpn.gre_interfaces, null) == null ? [] : [for interface in try(profile.wan_vpn.gre_interfaces, []) : [
        sdwan_transport_wan_vpn_interface_gre_feature.transport_wan_vpn_interface_gre_feature["${profile.name}-wan_vpn-${interface.name}"].version,
        try(interface.ipv4_tracker, null) == null ? [] : [sdwan_transport_wan_vpn_interface_gre_feature_associate_tracker_feature.transport_wan_vpn_interface_gre_feature_associate_tracker_feature["${profile.name}-wan_vpn-${interface.name}-tracker"].version],
      ]],
      try(profile.wan_vpn.ipsec_interfaces, null) == null ? [] : [for interface in try(profile.wan_vpn.ipsec_interfaces, []) : [
        sdwan_transport_wan_vpn_interface_ipsec_feature.transport_wan_vpn_interface_ipsec_feature["${profile.name}-wan_vpn-${interface.name}"].version,
        try(interface.ipv4_tracker, null) == null ? [] : [sdwan_transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature.transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature["${profile.name}-wan_vpn-${interface.name}-tracker"].version],
      ]],
    ])
  }

  unsupported_features = merge(
    {
      for profile in try(local.feature_profiles.transport_profiles, []) : profile.name => merge(
        {
          for feature in try(profile.bgp_features, []) : feature.name => {
            parcel_id   = sdwan_transport_routing_bgp_feature.transport_routing_bgp_feature["${profile.name}-${feature.name}"].id
            parcel_type = "routing/bgp"
          }
        },
        {
          for feature in try(profile.ospf_features, []) : feature.name => {
            parcel_id   = sdwan_transport_routing_ospf_feature.transport_routing_ospf_feature["${profile.name}-${feature.name}"].id
            parcel_type = "routing/ospf"
          }
        },
        {
          for feature in try(profile.route_policies, []) : feature.name => {
            parcel_id   = sdwan_transport_route_policy_feature.transport_route_policy_feature["${profile.name}-${feature.name}"].id
            parcel_type = "route-policy"
          }
        },
        {
          for feature in try(profile.wan_vpn.cellular_interfaces, []) : feature.name => {
            parcel_id   = sdwan_transport_wan_vpn_interface_cellular_feature.transport_wan_vpn_interface_cellular_feature["${profile.name}-wan_vpn-${feature.name}"].id
            parcel_type = "wan/vpn/interface/cellular"
          }
        },
        {
          for feature in try(profile.wan_vpn.ethernet_interfaces, []) : feature.name => try(feature.port_channel_member_interface, false) == false ? {
            parcel_id   = sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature["${profile.name}-wan_vpn-${feature.name}"].id
            parcel_type = "wan/vpn/interface/ethernet"
            } : {
            parcel_id   = sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_member_link_feature["${profile.name}-wan_vpn-${feature.name}"].id
            parcel_type = "wan/vpn/interface/ethernet"
          }
        },
        {
          for feature in try(profile.wan_vpn.gre_interfaces, []) : feature.name => {
            parcel_id   = sdwan_transport_wan_vpn_interface_gre_feature.transport_wan_vpn_interface_gre_feature["${profile.name}-wan_vpn-${feature.name}"].id
            parcel_type = "wan/vpn/interface/gre"
          }
        },
        {
          for feature in try(profile.wan_vpn.ipsec_interfaces, []) : feature.name => {
            parcel_id   = sdwan_transport_wan_vpn_interface_ipsec_feature.transport_wan_vpn_interface_ipsec_feature["${profile.name}-wan_vpn-${feature.name}"].id
            parcel_type = "wan/vpn/interface/ipsec"
          }
        },
      )
    },
    # Service profile features
    {
      for profile in try(local.feature_profiles.service_profiles, []) : profile.name => merge(
        {
          for feature in try(profile.bgp_features, []) : feature.name => {
            parcel_id   = sdwan_service_routing_bgp_feature.service_routing_bgp_feature["${profile.name}-${feature.name}"].id
            parcel_type = "routing/bgp"
          }
        },
        {
          for feature in try(profile.lan_vpns, []) : feature.name => {
            parcel_id   = sdwan_service_lan_vpn_feature.service_lan_vpn_feature["${profile.name}-${feature.name}"].id
            parcel_type = "lan/vpn"
          }
        },
        {
          for feature in try(profile.ospf_features, []) : feature.name => {
            parcel_id   = sdwan_service_routing_ospf_feature.service_routing_ospf_feature["${profile.name}-${feature.name}"].id
            parcel_type = "routing/ospf"
          }
        },
        {
          for feature in try(profile.route_policies, []) : feature.name => {
            parcel_id   = sdwan_service_route_policy_feature.service_route_policy_feature["${profile.name}-${feature.name}"].id
            parcel_type = "route-policy"
          }
        },
        merge([
          for lan_vpn in try(profile.lan_vpns, []) : {
            for interface in try(lan_vpn.ethernet_interfaces, []) : interface.name => try(interface.port_channel_member_interface, false) == false ? {
              parcel_id   = sdwan_service_lan_vpn_interface_ethernet_feature.service_lan_vpn_interface_ethernet_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].id
              parcel_type = "lan/vpn/interface/ethernet"
            } :
            {
              parcel_id   = sdwan_service_lan_vpn_interface_ethernet_feature.service_lan_vpn_interface_ethernet_member_link_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].id
              parcel_type = "lan/vpn/interface/ethernet"
            }
          }
        ]...),
        merge([
          for lan_vpn in try(profile.lan_vpns, []) : {
            for interface in try(lan_vpn.svi_interfaces, []) : interface.name => {
              parcel_id   = sdwan_service_lan_vpn_interface_svi_feature.service_lan_vpn_interface_svi_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].id
              parcel_type = "lan/vpn/interface/svi"
            }
          }
        ]...),
        merge([
          for lan_vpn in try(profile.lan_vpns, []) : {
            for interface in try(lan_vpn.ipsec_interfaces, []) : interface.name => {
              parcel_id   = sdwan_service_lan_vpn_interface_ipsec_feature.service_lan_vpn_interface_ipsec_feature["${profile.name}-${lan_vpn.name}-${interface.name}"].id
              parcel_type = "lan/vpn/interface/ipsec"
            }
          }
        ]...)
      )
    }
  )
}
