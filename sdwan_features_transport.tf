resource "sdwan_transport_routing_bgp_feature" "transport_routing_bgp_feature" {
  for_each = {
    for bgp_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for bgp in try(profile.bgp_features, []) : {
          profile = profile
          bgp     = bgp
        }
      ]
    ])
    : "${bgp_item.profile.name}-${bgp_item.bgp.name}" => bgp_item
  }
  name                              = each.value.bgp.name
  description                       = try(each.value.bgp.description, null)
  feature_profile_id                = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  always_compare_med                = try(each.value.bgp.always_compare_med, null)
  always_compare_med_variable       = try("{{${each.value.bgp.always_compare_med_variable}}}", null)
  as_number                         = try(each.value.bgp.as_number, null)
  as_number_variable                = try("{{${each.value.bgp.as_number_variable}}}", null)
  compare_router_id                 = try(each.value.bgp.compare_router_id, null)
  compare_router_id_variable        = try("{{${each.value.bgp.compare_router_id_variable}}}", null)
  deterministic_med                 = try(each.value.bgp.deterministic_med, null)
  deterministic_med_variable        = try("{{${each.value.bgp.deterministic_med_variable}}}", null)
  external_routes_distance          = try(each.value.bgp.external_routes_distance, null)
  external_routes_distance_variable = try("{{${each.value.bgp.external_routes_distance_variable}}}", null)
  hold_time                         = try(each.value.bgp.hold_time, null)
  hold_time_variable                = try("{{${each.value.bgp.hold_time_variable}}}", null)
  internal_routes_distance          = try(each.value.bgp.internal_routes_distance, null)
  internal_routes_distance_variable = try("{{${each.value.bgp.internal_routes_distance_variable}}}", null)
  ipv4_aggregate_addresses = try(length(each.value.bgp.ipv4_aggregate_addresses) == 0, true) ? null : [for a in each.value.bgp.ipv4_aggregate_addresses : {
    as_set_path              = try(a.as_set_path, null)
    as_set_path_variable     = try("{{${a.as_set_path_variable}}}", null)
    network_address          = try(a.network_address, null)
    network_address_variable = try("{{${a.network_address_variable}}}", null)
    subnet_mask              = try(a.subnet_mask, null)
    subnet_mask_variable     = try("{{${a.subnet_mask_variable}}}", null)
    summary_only             = try(a.summary_only, null)
    summary_only_variable    = try("{{${a.summary_only_variable}}}", null)
  }]
  ipv4_eibgp_maximum_paths          = try(each.value.bgp.ipv4_eibgp_maximum_paths, null)
  ipv4_eibgp_maximum_paths_variable = try("{{${each.value.bgp.ipv4_eibgp_maximum_paths_variable}}}", null)
  ipv4_neighbors = try(length(each.value.bgp.ipv4_neighbors) == 0, true) ? null : [for neighbor in each.value.bgp.ipv4_neighbors : {
    address          = try(neighbor.address, null)
    address_variable = try("{{${neighbor.address_variable}}}", null)
    address_families = try(length(neighbor.address_families) == 0, true) ? null : [for address_family in neighbor.address_families : {
      family_type                                     = address_family.family_type
      in_route_policy_id                              = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${address_family.route_policy_in}"].id, null)
      max_number_of_prefixes                          = try(address_family.maximum_prefixes_number, null)
      max_number_of_prefixes_variable                 = try("{{${address_family.maximum_prefixes_number_variable}}}", null)
      out_route_policy_id                             = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${address_family.route_policy_out}"].id, null)
      policy_type                                     = try(address_family.maximum_prefixes_reach_policy, local.defaults.sdwan.feature_profiles.transport_profiles.bgp_features.ipv4_neighbors.address_families.maximum_prefixes_reach_policy)
      restart_interval                                = try(address_family.maximum_prefixes_restart_interval, null)
      restart_interval_variable                       = try("{{${address_family.maximum_prefixes_restart_interval_variable}}}", null)
      restart_max_number_of_prefixes                  = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_number : null, null)
      restart_max_number_of_prefixes_variable         = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_number_variable : null, null)
      restart_threshold                               = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_threshold : null, null)
      restart_threshold_variable                      = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_threshold_variable : null, null)
      warning_message_max_number_of_prefixes          = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_number : null, null)
      warning_message_max_number_of_prefixes_variable = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_number_variable : null, null)
      warning_message_threshold                       = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_threshold : null, null)
      warning_message_threshold_variable              = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_threshold_variable : null, null)
    }]
    allowas_in_number                = try(neighbor.allowas_in_number, null)
    allowas_in_number_variable       = try("{{${neighbor.allowas_in_number_variable}}}", null)
    as_override                      = try(neighbor.as_override, null)
    as_override_variable             = try("{{${neighbor.as_override_variable}}}", null)
    description                      = try(neighbor.description, null)
    description_variable             = try("{{${neighbor.description_variable}}}", null)
    ebgp_multihop                    = try(neighbor.ebgp_multihop, null)
    ebgp_multihop_variable           = try("{{${neighbor.ebgp_multihop_variable}}}", null)
    explicit_null                    = try(neighbor.send_label_explicit_null, null)
    explicit_null_variable           = try("{{${neighbor.send_label_explicit_null_variable}}}", null)
    hold_time                        = try(neighbor.hold_time, null)
    hold_time_variable               = try("{{${neighbor.hold_time_variable}}}", null)
    keepalive_time                   = try(neighbor.keepalive_time, null)
    keepalive_time_variable          = try("{{${neighbor.keepalive_time_variable}}}", null)
    local_as                         = try(neighbor.local_as, null)
    local_as_variable                = try("{{${neighbor.local_as_variable}}}", null)
    next_hop_self                    = try(neighbor.next_hop_self, null)
    next_hop_self_variable           = try("{{${neighbor.next_hop_self_variable}}}", null)
    password                         = try(neighbor.password_version, null) == null ? try(neighbor.password, null) : null
    password_wo                      = try(neighbor.password_version, null) != null && try(neighbor.password_variable, null) == null ? try(neighbor.password, null) : null
    password_wo_version              = try(neighbor.password, null) == null || try(neighbor.password_variable, null) != null ? null : try(neighbor.password_version, null)
    password_variable                = try("{{${neighbor.password_variable}}}", null)
    remote_as                        = try(neighbor.remote_as, null)
    remote_as_variable               = try("{{${neighbor.remote_as_variable}}}", null)
    send_community                   = try(neighbor.send_community, null)
    send_community_variable          = try("{{${neighbor.send_community_variable}}}", null)
    send_extended_community          = try(neighbor.send_extended_community, null)
    send_extended_community_variable = try("{{${neighbor.send_extended_community_variable}}}", null)
    send_label                       = try(neighbor.send_label, null)
    shutdown                         = try(neighbor.shutdown, null)
    shutdown_variable                = try("{{${neighbor.shutdown_variable}}}", null)
    update_source_interface          = try(neighbor.source_interface, null)
    update_source_interface_variable = try("{{${neighbor.source_interface_variable}}}", null)
  }]
  ipv4_networks = try(length(each.value.bgp.ipv4_networks) == 0, true) ? null : [for network in each.value.bgp.ipv4_networks : {
    network_address          = try(network.network_address, null)
    network_address_variable = try("{{${network.network_address_variable}}}", null)
    subnet_mask              = try(network.subnet_mask, null)
    subnet_mask_variable     = try("{{${network.subnet_mask_variable}}}", null)
  }]
  ipv4_originate          = try(each.value.bgp.ipv4_default_originate, null)
  ipv4_originate_variable = try("{{${each.value.bgp.ipv4_default_originate_variable}}}", null)
  ipv4_redistributes = try(length(each.value.bgp.ipv4_redistributes) == 0, true) ? null : [for redistribute in each.value.bgp.ipv4_redistributes : {
    metric                    = try(redistribute.metric, null)
    metric_variable           = try("{{${redistribute.metric_variable}}}", null)
    ospf_match_route          = try(redistribute.ospf_match_route, null)
    ospf_match_route_variable = try("{{${redistribute.ospf_match_route_variable}}}", null)
    protocol                  = try(redistribute.protocol, null)
    protocol_variable         = try("{{${redistribute.protocol_variable}}}", null)
    route_policy_id           = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${redistribute.route_policy}"].id, null)
  }]
  ipv4_table_map_filter          = try(each.value.bgp.ipv4_table_map_filter, null)
  ipv4_table_map_filter_variable = try("{{${each.value.bgp.ipv4_table_map_filter_variable}}}", null)
  ipv4_table_map_route_policy_id = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${each.value.bgp.ipv4_table_map_route_policy}"].id, null)
  ipv6_aggregate_addresses = try(length(each.value.bgp.ipv6_aggregate_addresses) == 0, true) ? null : [for a in each.value.bgp.ipv6_aggregate_addresses : {
    aggregate_prefix          = try(a.prefix, null)
    aggregate_prefix_variable = try("{{${a.prefix_variable}}}", null)
    as_set_path               = try(a.as_set_path, null)
    as_set_path_variable      = try("{{${a.as_set_path_variable}}}", null)
    summary_only              = try(a.summary_only, null)
    summary_only_variable     = try("{{${a.summary_only_variable}}}", null)
  }]
  ipv6_eibgp_maximum_paths          = try(each.value.bgp.ipv6_eibgp_maximum_paths, null)
  ipv6_eibgp_maximum_paths_variable = try("{{${each.value.bgp.ipv6_eibgp_maximum_paths_variable}}}", null)
  ipv6_neighbors = try(length(each.value.bgp.ipv6_neighbors) == 0, true) ? null : [for neighbor in each.value.bgp.ipv6_neighbors : {
    address          = try(neighbor.address, null)
    address_variable = try("{{${neighbor.address_variable}}}", null)
    address_families = try(length(neighbor.address_families) == 0, true) ? null : [for address_family in neighbor.address_families : {
      family_type                                     = address_family.family_type
      in_route_policy_id                              = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${address_family.route_policy_in}"].id, null)
      max_number_of_prefixes                          = try(address_family.maximum_prefixes_number, null)
      max_number_of_prefixes_variable                 = try("{{${address_family.maximum_prefixes_number_variable}}}", null)
      out_route_policy_id                             = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${address_family.route_policy_out}"].id, null)
      policy_type                                     = try(address_family.maximum_prefixes_reach_policy, local.defaults.sdwan.feature_profiles.transport_profiles.bgp_features.ipv6_neighbors.address_families.maximum_prefixes_reach_policy)
      restart_interval                                = try(address_family.maximum_prefixes_restart_interval, null)
      restart_interval_variable                       = try("{{${address_family.maximum_prefixes_restart_interval_variable}}}", null)
      restart_max_number_of_prefixes                  = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_number : null, null)
      restart_max_number_of_prefixes_variable         = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_number_variable : null, null)
      restart_threshold                               = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_threshold : null, null)
      restart_threshold_variable                      = try(address_family.maximum_prefixes_reach_policy == "restart" ? address_family.maximum_prefixes_threshold_variable : null, null)
      warning_message_max_number_of_prefixes          = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_number : null, null)
      warning_message_max_number_of_prefixes_variable = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_number_variable : null, null)
      warning_message_threshold                       = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_threshold : null, null)
      warning_message_threshold_variable              = try(address_family.maximum_prefixes_reach_policy == "warning-only" ? address_family.maximum_prefixes_threshold_variable : null, null)
    }]
    allowas_in_number                = try(neighbor.allowas_in_number, null)
    allowas_in_number_variable       = try("{{${neighbor.allowas_in_number_variable}}}", null)
    as_override                      = try(neighbor.as_override, null)
    as_override_variable             = try("{{${neighbor.as_override_variable}}}", null)
    description                      = try(neighbor.description, null)
    description_variable             = try("{{${neighbor.description_variable}}}", null)
    ebgp_multihop                    = try(neighbor.ebgp_multihop, null)
    ebgp_multihop_variable           = try("{{${neighbor.ebgp_multihop_variable}}}", null)
    hold_time                        = try(neighbor.hold_time, null)
    hold_time_variable               = try("{{${neighbor.hold_time_variable}}}", null)
    keepalive_time                   = try(neighbor.keepalive_time, null)
    keepalive_time_variable          = try("{{${neighbor.keepalive_time_variable}}}", null)
    local_as                         = try(neighbor.local_as, null)
    local_as_variable                = try("{{${neighbor.local_as_variable}}}", null)
    next_hop_self                    = try(neighbor.next_hop_self, null)
    next_hop_self_variable           = try("{{${neighbor.next_hop_self_variable}}}", null)
    password                         = try(neighbor.password_version, null) == null ? try(neighbor.password, null) : null
    password_wo                      = try(neighbor.password_version, null) != null && try(neighbor.password_variable, null) == null ? try(neighbor.password, null) : null
    password_wo_version              = try(neighbor.password, null) == null || try(neighbor.password_variable, null) != null ? null : try(neighbor.password_version, null)
    password_variable                = try("{{${neighbor.password_variable}}}", null)
    remote_as                        = try(neighbor.remote_as, null)
    remote_as_variable               = try("{{${neighbor.remote_as_variable}}}", null)
    send_community                   = try(neighbor.send_community, null)
    send_community_variable          = try("{{${neighbor.send_community_variable}}}", null)
    send_extended_community          = try(neighbor.send_extended_community, null)
    send_extended_community_variable = try("{{${neighbor.send_extended_community_variable}}}", null)
    send_label                       = try(neighbor.send_label, null)
    shutdown                         = try(neighbor.shutdown, null)
    shutdown_variable                = try("{{${neighbor.shutdown_variable}}}", null)
    update_source_interface          = try(neighbor.source_interface, null)
    update_source_interface_variable = try("{{${neighbor.source_interface_variable}}}", null)
  }]
  ipv6_networks = try(length(each.value.bgp.ipv6_networks) == 0, true) ? null : [for network in each.value.bgp.ipv6_networks : {
    network_prefix          = try(network.prefix, null)
    network_prefix_variable = try("{{${network.prefix_variable}}}", null)
  }]
  ipv6_originate          = try(each.value.bgp.ipv6_default_originate, null)
  ipv6_originate_variable = try("{{${each.value.bgp.ipv6_default_originate_variable}}}", null)
  ipv6_redistributes = try(length(each.value.bgp.ipv6_redistributes) == 0, true) ? null : [for redistribute in each.value.bgp.ipv6_redistributes : {
    metric                    = try(redistribute.metric, null)
    metric_variable           = try("{{${redistribute.metric_variable}}}", null)
    ospf_match_route          = try(redistribute.ospf_match_route, null)
    ospf_match_route_variable = try("{{${redistribute.ospf_match_route_variable}}}", null)
    protocol                  = try(redistribute.protocol, null)
    protocol_variable         = try("{{${redistribute.protocol_variable}}}", null)
    route_policy_id           = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${redistribute.route_policy}"].id, null)
  }]
  ipv6_table_map_filter          = try(each.value.bgp.ipv6_table_map_filter, null)
  ipv6_table_map_filter_variable = try("{{${each.value.bgp.ipv6_table_map_filter_variable}}}", null)
  ipv6_table_map_route_policy_id = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${each.value.bgp.ipv6_table_map_route_policy}"].id, null)
  keepalive_time                 = try(each.value.bgp.keepalive_time, null)
  keepalive_time_variable        = try("{{${each.value.bgp.keepalive_time_variable}}}", null)
  local_routes_distance          = try(each.value.bgp.local_routes_distance, null)
  local_routes_distance_variable = try("{{${each.value.bgp.local_routes_distance_variable}}}", null)
  missing_med_as_worst           = try(each.value.bgp.missing_med_as_worst, null)
  missing_med_as_worst_variable  = try("{{${each.value.bgp.missing_med_as_worst_variable}}}", null)
  mpls_interfaces = try(length(each.value.bgp.mpls_interfaces) == 0, true) ? null : [for interface in each.value.bgp.mpls_interfaces : {
    interface_name          = try(interface.name, null)
    interface_name_variable = try("{{${interface.name_variable}}}", null)
  }]
  multipath_relax              = try(each.value.bgp.multipath_relax, null)
  multipath_relax_variable     = try("{{${each.value.bgp.multipath_relax_variable}}}", null)
  propagate_as_path            = try(each.value.bgp.propagate_as_path, null)
  propagate_as_path_variable   = try("{{${each.value.bgp.propagate_as_path_variable}}}", null)
  propagate_community          = try(each.value.bgp.propagate_community, null)
  propagate_community_variable = try("{{${each.value.bgp.propagate_community_variable}}}", null)
  router_id                    = try(each.value.bgp.router_id, null)
  router_id_variable           = try("{{${each.value.bgp.router_id_variable}}}", null)
}

resource "sdwan_transport_cellular_controller_feature" "transport_cellular_controller_feature" {
  for_each = {
    for controller_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for controller in try(profile.cellular_controllers, []) : {
          profile    = profile
          controller = controller
        }
      ]
    ])
    : "${controller_item.profile.name}-${controller_item.controller.name}" => controller_item
  }
  name                          = each.value.controller.name
  description                   = try(each.value.controller.description, null)
  feature_profile_id            = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  cellular_id                   = try(each.value.controller.cellular_id, null)
  cellular_id_variable          = try("{{${each.value.controller.cellular_id_variable}}}", null)
  firmware_auto_sim             = try(each.value.controller.firmware_auto_sim, null)
  firmware_auto_sim_variable    = try("{{${each.value.controller.firmware_auto_sim_variable}}}", null)
  primary_sim_slot              = try(each.value.controller.primary_sim_slot, null)
  primary_sim_slot_variable     = try("{{${each.value.controller.primary_sim_slot_variable}}}", null)
  sim_failover_retries          = try(each.value.controller.sim_failover_retries, null)
  sim_failover_retries_variable = try("{{${each.value.controller.sim_failover_retries_variable}}}", null)
  sim_failover_timeout          = try(each.value.controller.sim_failover_timeout, null)
  sim_failover_timeout_variable = try("{{${each.value.controller.sim_failover_timeout_variable}}}", null)
}

resource "sdwan_transport_cellular_controller_feature_associate_cellular_profile_feature" "transport_cellular_controller_feature_associate_cellular_profile_feature" {
  for_each = {
    for assoc_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for controller in try(profile.cellular_controllers, []) : [
          for profile_name in try(controller.cellular_profile_names, []) : {
            profile      = profile
            controller   = controller
            profile_name = profile_name
          }
        ]
      ]
    ])
    : "${assoc_item.profile.name}-${assoc_item.controller.name}-${assoc_item.profile_name}" => assoc_item
  }
  feature_profile_id                       = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_cellular_controller_feature_id = sdwan_transport_cellular_controller_feature.transport_cellular_controller_feature["${each.value.profile.name}-${each.value.controller.name}"].id
  transport_cellular_profile_feature_id    = sdwan_transport_cellular_profile_feature.transport_cellular_profile_feature["${each.value.profile.name}-${each.value.profile_name}"].id
}

resource "sdwan_transport_cellular_controller_feature_associate_gps_feature" "transport_cellular_controller_feature_associate_gps_feature" {
  for_each = {
    for controller_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for controller in try(profile.cellular_controllers, []) : {
          profile    = profile
          controller = controller
        }
      ]
    ])
    : "${controller_item.profile.name}-${controller_item.controller.name}-gps" => controller_item
    if try(controller_item.controller.gps_name, null) != null
  }
  feature_profile_id                       = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_cellular_controller_feature_id = sdwan_transport_cellular_controller_feature.transport_cellular_controller_feature["${each.value.profile.name}-${each.value.controller.name}"].id
  transport_gps_feature_id                 = sdwan_transport_gps_feature.transport_gps_feature["${each.value.profile.name}-${each.value.controller.gps_name}"].id
}

resource "sdwan_transport_cellular_profile_feature" "transport_cellular_profile_feature" {
  for_each = {
    for cellular_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for cellular in try(profile.cellular_profiles, []) : {
          profile  = profile
          cellular = cellular
        }
      ]
    ])
    : "${cellular_item.profile.name}-${cellular_item.cellular.name}" => cellular_item
  }
  name                              = each.value.cellular.name
  description                       = try(each.value.cellular.description, null)
  feature_profile_id                = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  access_point_name                 = try(each.value.cellular.access_point_name, null)
  access_point_name_variable        = try("{{${each.value.cellular.access_point_name_variable}}}", null)
  requires_authentication           = try(each.value.cellular.authentication_enable, null)
  authentication_type               = try(each.value.cellular.authentication_type, null)
  authentication_type_variable      = try("{{${each.value.cellular.authentication_type_variable}}}", null)
  profile_id                        = try(each.value.cellular.profile_id, null)
  profile_id_variable               = try("{{${each.value.cellular.profile_id_variable}}}", null)
  profile_username                  = try(each.value.cellular.profile_username, null)
  profile_username_variable         = try("{{${each.value.cellular.profile_username_variable}}}", null)
  profile_password                  = try(each.value.cellular.profile_password_version, null) == null ? try(each.value.cellular.profile_password, null) : null
  profile_password_wo               = try(each.value.cellular.profile_password_version, null) != null && try(each.value.cellular.profile_password_variable, null) == null ? try(each.value.cellular.profile_password, null) : null
  profile_password_wo_version       = try(each.value.cellular.profile_password, null) == null || try(each.value.cellular.profile_password_variable, null) != null ? null : try(each.value.cellular.profile_password_version, null)
  profile_password_variable         = try("{{${each.value.cellular.profile_password_variable}}}", null)
  packet_data_network_type          = try(each.value.cellular.packet_data_network_type, null)
  packet_data_network_type_variable = try("{{${each.value.cellular.packet_data_network_type_variable}}}", null)
  no_overwrite                      = try(each.value.cellular.no_overwrite, null)
  no_overwrite_variable             = try("{{${each.value.cellular.no_overwrite_variable}}}", null)
  slice_type                        = try(each.value.cellular.slice_type, null)
  slice_type_variable               = try("{{${each.value.cellular.slice_type_variable}}}", null)
  slice_differentiator              = try(each.value.cellular.slice_differentiator, null)
  slice_differentiator_variable     = try("{{${each.value.cellular.slice_differentiator_variable}}}", null)
}

resource "sdwan_transport_gps_feature" "transport_gps_feature" {
  for_each = {
    for gps_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for gps in try(profile.gps_features, []) : {
          profile = profile
          gps     = gps
        }
      ]
    ])
    : "${gps_item.profile.name}-${gps_item.gps.name}" => gps_item
  }
  name                              = each.value.gps.name
  description                       = try(each.value.gps.description, null)
  feature_profile_id                = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  gps_enable                        = try(each.value.gps.gps_enable, local.defaults.sdwan.feature_profiles.transport_profiles.gps_features.gps_enable, null)
  gps_enable_variable               = try("{{${each.value.gps.gps_enable_variable}}}", null)
  gps_mode                          = try(each.value.gps.gps_mode, null)
  gps_mode_variable                 = try("{{${each.value.gps.gps_mode_variable}}}", null)
  nmea_enable                       = try(each.value.gps.nmea_enable, null)
  nmea_enable_variable              = try("{{${each.value.gps.nmea_enable_variable}}}", null)
  nmea_source_address               = try(each.value.gps.nmea_source_address, null)
  nmea_source_address_variable      = try("{{${each.value.gps.nmea_source_address_variable}}}", null)
  nmea_destination_address          = try(each.value.gps.nmea_destination_address, null)
  nmea_destination_address_variable = try("{{${each.value.gps.nmea_destination_address_variable}}}", null)
  nmea_destination_port             = try(each.value.gps.nmea_destination_port, null)
  nmea_destination_port_variable    = try("{{${each.value.gps.nmea_destination_port_variable}}}", null)
}

resource "sdwan_transport_ipv4_acl_feature" "transport_ipv4_acl_feature" {
  for_each = {
    for acl_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for acl in try(profile.ipv4_acls, []) : {
          profile = profile
          acl     = acl
        }
      ]
    ])
    : "${acl_item.profile.name}-${acl_item.acl.name}" => acl_item
  }
  name               = each.value.acl.name
  description        = try(each.value.acl.description, null)
  feature_profile_id = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  default_action     = each.value.acl.default_action
  sequences = try(length(each.value.acl.sequences) == 0, true) ? null : [for s in each.value.acl.sequences : {
    actions = length(keys(try(s.actions, {}))) > 0 ? [{
      accept_counter_name                        = s.base_action == "accept" ? try(s.actions.counter_name, null) : null
      accept_log                                 = s.base_action == "accept" ? try(s.actions.log, null) : null
      accept_mirror_list_id                      = s.base_action == "accept" && can(s.actions.mirror) ? local.policy_object_ids.mirror[s.actions.mirror] : null
      accept_policer_id                          = s.base_action == "accept" && can(s.actions.policer) ? local.policy_object_ids.policer[s.actions.policer] : null
      accept_set_dscp                            = s.base_action == "accept" ? try(s.actions.dscp, null) : null
      accept_set_next_hop                        = s.base_action == "accept" ? try(s.actions.ipv4_next_hop, null) : null
      accept_set_service_chain_fallback          = s.base_action == "accept" ? try(s.actions.service_chain_fallback, null) : null
      accept_set_service_chain_fallback_variable = s.base_action == "accept" ? try("{{${s.actions.service_chain_fallback_variable}}}", null) : null
      accept_set_service_chain_name              = s.base_action == "accept" ? try(upper(s.actions.service_chain_name), null) : null
      accept_set_service_chain_name_variable     = s.base_action == "accept" ? try("{{${s.actions.service_chain_name_variable}}}", null) : null
      accept_set_service_chain_vpn               = s.base_action == "accept" ? try(s.actions.service_chain_vpn, null) : null
      accept_set_service_chain_vpn_variable      = s.base_action == "accept" ? try("{{${s.actions.service_chain_vpn_variable}}}", null) : null
      drop_counter_name                          = s.base_action == "drop" ? try(s.actions.counter_name, null) : null
      drop_log                                   = s.base_action == "drop" ? try(s.actions.log, null) : null
    }] : null
    base_action = length(keys(try(s.actions, {}))) > 0 ? null : s.base_action
    match_entries = length(keys(try(s.match_entries, {}))) > 0 ? [{
      destination_data_prefix = try(s.match_entries.destination_data_prefix, null)
      destination_data_prefix_list_id = can(s.match_entries.destination_data_prefix_list) ? try(
        local.policy_object_ids.data_ipv4_prefix_list[s.match_entries.destination_data_prefix_list],
        local.system_ipv4_prefix_map[s.match_entries.destination_data_prefix_list]
      ) : null
      destination_data_prefix_variable = try("{{${s.match_entries.destination_data_prefix_variable}}}", null)
      destination_ports = try(length(s.match_entries.destination_ports) == 0, true) ? null : [for p in s.match_entries.destination_ports : {
        port = p
      }]
      dscps              = try(s.match_entries.dscps, null)
      icmp_messages      = try(s.match_entries.icmp_messages, null)
      packet_length      = try(s.match_entries.packet_length, null)
      protocols          = try(s.match_entries.protocols, null)
      source_data_prefix = try(s.match_entries.source_data_prefix, null)
      source_data_prefix_list_id = can(s.match_entries.source_data_prefix_list) ? try(
        local.policy_object_ids.data_ipv4_prefix_list[s.match_entries.source_data_prefix_list],
        local.system_ipv4_prefix_map[s.match_entries.source_data_prefix_list]
      ) : null
      source_data_prefix_variable = try("{{${s.match_entries.source_data_prefix_variable}}}", null)
      source_ports = try(length(s.match_entries.source_ports) == 0, true) ? null : [for p in s.match_entries.source_ports : {
        port = p
      }]
      tcp_state = try(s.match_entries.tcp_state, null)
    }] : null
    sequence_id   = s.id
    sequence_name = try(s.name, local.defaults.sdwan.feature_profiles.transport_profiles.ipv4_acls.sequences.name)
    }
  ]
}

resource "sdwan_transport_route_policy_feature" "transport_route_policy_feature" {
  for_each = {
    for route_policy_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for route_policy in try(profile.route_policies, []) : {
          profile      = profile
          route_policy = route_policy
        }
      ]
    ])
    : "${route_policy_item.profile.name}-${route_policy_item.route_policy.name}" => route_policy_item
  }
  name               = each.value.route_policy.name
  description        = try(each.value.route_policy.description, null)
  feature_profile_id = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  default_action     = try(each.value.route_policy.default_action, null)
  sequences = try(length(each.value.route_policy.sequences) == 0, true) ? null : [for s in each.value.route_policy.sequences : {
    actions = try(length(s.actions) == 0, true) ? null : [for a in [s.actions] : {
      as_path_prepend = try(a.prepend_as_paths, null)
      community = try(length(a.communities) == 0, true) ? null : [
        for c in a.communities : c
      ]
      community_additive = try(a.communities_additive, null)
      community_variable = try("{{${a.communities_variable}}}", null)
      ipv4_next_hop      = try(a.ipv4_next_hop, null)
      ipv6_next_hop      = try(a.ipv6_next_hop, null)
      local_preference   = try(a.bgp_local_preference, null)
      metric             = try(a.metric, null)
      metric_type        = try(a.metric_type, null)
      omp_tag            = try(a.omp_tag, null)
      origin = try(
        a.origin == "igp" ? "IGP" :
        a.origin == "egp" ? "EGP" :
        a.origin == "incomplete" ? "Incomplete" : null,
        null
      )
      ospf_tag = try(a.ospf_tag, null)
      weight   = try(a.weight, null)
    }]
    base_action = s.base_action
    id          = s.id
    match_entries = try(length(s.match_entries) == 0, true) ? null : [for m in [s.match_entries] : {
      as_path_list_id                  = try(m.as_path_list, null) == null ? null : local.policy_object_ids.as_path_list[m.as_path_list]
      bgp_local_preference             = try(m.bgp_local_preference, null)
      expanded_community_list_id       = try(m.expanded_community_list, null) == null ? null : local.policy_object_ids.expanded_community_list[m.expanded_community_list]
      extended_community_list_id       = try(m.extended_community_list, null) == null ? null : local.policy_object_ids.extended_community_list[m.extended_community_list]
      ipv4_address_prefix_list_id      = try(m.ipv4_address_prefix_list, null) == null ? null : local.policy_object_ids.ipv4_prefix_list[m.ipv4_address_prefix_list]
      ipv4_next_hop_prefix_list_id     = try(m.ipv4_next_hop_prefix_list, null) == null ? null : local.policy_object_ids.ipv4_prefix_list[m.ipv4_next_hop_prefix_list]
      ipv6_address_prefix_list_id      = try(m.ipv6_address_prefix_list, null) == null ? null : local.policy_object_ids.ipv6_prefix_list[m.ipv6_address_prefix_list]
      ipv6_next_hop_prefix_list_id     = try(m.ipv6_next_hop_prefix_list, null) == null ? null : local.policy_object_ids.ipv6_prefix_list[m.ipv6_next_hop_prefix_list]
      metric                           = try(m.metric, null)
      omp_tag                          = try(m.omp_tag, null)
      ospf_tag                         = try(m.ospf_tag, null)
      standard_community_list_criteria = try(upper(m.standard_community_lists_criteria), null)
      standard_community_lists = try(length(m.standard_community_lists) == 0, true) ? null : [for c in m.standard_community_lists : {
        id = local.policy_object_ids.standard_community_list[c]
      }]
    }]
    name     = try(s.name, local.defaults.sdwan.feature_profiles.transport_profiles.route_policies.sequences.name)
    protocol = upper(try(s.protocol, local.defaults.sdwan.feature_profiles.transport_profiles.route_policies.sequences.protocol))
  }]
}

resource "sdwan_transport_tracker_group_feature" "transport_tracker_group_feature" {
  for_each = {
    for tracker_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for tracker in try(profile.ipv4_tracker_groups, []) : {
          profile = profile
          tracker = tracker
        }
      ]
    ])
    : "${tracker_item.profile.name}-${tracker_item.tracker.name}" => tracker_item
  }
  name                     = each.value.tracker.name
  description              = try(each.value.tracker.description, null)
  feature_profile_id       = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  tracker_boolean          = try(each.value.tracker.tracker_boolean, null)
  tracker_boolean_variable = try("{{${each.value.tracker.tracker_boolean_variable}}}", null)
  tracker_elements = try(length(each.value.tracker.trackers) == 0, true) ? null : [for t in each.value.tracker.trackers : {
    tracker_id = sdwan_transport_tracker_feature.transport_tracker_feature["${each.value.profile.name}-${t}"].id
  }]
}

resource "sdwan_transport_tracker_feature" "transport_tracker_feature" {
  for_each = {
    for tracker_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for tracker in try(profile.ipv4_trackers, []) : {
          profile = profile
          tracker = tracker
        }
      ]
    ])
    : "${tracker_item.profile.name}-${tracker_item.tracker.name}" => tracker_item
  }
  name                       = each.value.tracker.name
  description                = try(each.value.tracker.description, null)
  feature_profile_id         = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  endpoint_api_url           = try(each.value.tracker.endpoint_api_url, null)
  endpoint_api_url_variable  = try("{{${each.value.tracker.endpoint_api_url_variable}}}", null)
  endpoint_dns_name          = try(each.value.tracker.endpoint_dns_name, null)
  endpoint_dns_name_variable = try("{{${each.value.tracker.endpoint_dns_name_variable}}}", null)
  endpoint_ip                = try(each.value.tracker.endpoint_ip, each.value.tracker.endpoint_tcp_udp_ip, null)
  endpoint_ip_variable       = try("{{${each.value.tracker.endpoint_ip_variable}}}", null)
  endpoint_tracker_type      = lookup({ "icmp" = "interface-icmp", "http" = "interface" }, try(each.value.tracker.endpoint_tracker_type, ""), null)
  icmp_interval              = try(each.value.tracker.endpoint_tracker_type, "http") == "icmp" ? try(each.value.tracker.interval, null) : null
  icmp_interval_variable     = try(each.value.tracker.endpoint_tracker_type, "http") == "icmp" ? try("{{${each.value.tracker.interval_variable}}}", null) : null
  interval                   = try(each.value.tracker.endpoint_tracker_type, "http") == "http" ? try(each.value.tracker.interval, null) : null
  interval_variable          = try(each.value.tracker.endpoint_tracker_type, "http") == "http" ? try("{{${each.value.tracker.interval_variable}}}", null) : null
  multiplier                 = try(each.value.tracker.multiplier, null)
  multiplier_variable        = try("{{${each.value.tracker.multiplier_variable}}}", null)
  threshold                  = try(each.value.tracker.threshold, null)
  threshold_variable         = try("{{${each.value.tracker.threshold_variable}}}", null)
  tracker_name               = try(each.value.tracker.tracker_name, null)
  tracker_name_variable      = try("{{${each.value.tracker.tracker_name_variable}}}", null)
  tracker_type               = try(each.value.tracker.tracker_type, null)
  tracker_type_variable      = try("{{${each.value.tracker.tracker_type_variable}}}", null)
}

resource "sdwan_transport_ipv6_tracker_group_feature" "transport_ipv6_tracker_group_feature" {
  for_each = {
    for tracker_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for tracker in try(profile.ipv6_tracker_groups, []) : {
          profile = profile
          tracker = tracker
        }
      ]
    ])
    : "${tracker_item.profile.name}-${tracker_item.tracker.name}" => tracker_item
  }
  name                     = each.value.tracker.name
  description              = try(each.value.tracker.description, null)
  feature_profile_id       = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  tracker_boolean          = try(each.value.tracker.tracker_boolean, null)
  tracker_boolean_variable = try("{{${each.value.tracker.tracker_boolean_variable}}}", null)
  tracker_elements = try(length(each.value.tracker.trackers) == 0, true) ? null : [for t in each.value.tracker.trackers : {
    tracker_id = sdwan_transport_ipv6_tracker_feature.transport_ipv6_tracker_feature["${each.value.profile.name}-${t}"].id
  }]
  tracker_name          = try(each.value.tracker.tracker_name, null)
  tracker_name_variable = try("{{${each.value.tracker.tracker_name_variable}}}", null)
}

resource "sdwan_transport_ipv6_tracker_feature" "transport_ipv6_tracker_feature" {
  for_each = {
    for tracker_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for tracker in try(profile.ipv6_trackers, []) : {
          profile = profile
          tracker = tracker
        }
      ]
    ])
    : "${tracker_item.profile.name}-${tracker_item.tracker.name}" => tracker_item
  }
  name                       = each.value.tracker.name
  description                = try(each.value.tracker.description, null)
  feature_profile_id         = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  endpoint_api_url           = try(each.value.tracker.endpoint_api_url, null)
  endpoint_api_url_variable  = try("{{${each.value.tracker.endpoint_api_url_variable}}}", null)
  endpoint_dns_name          = try(each.value.tracker.endpoint_dns_name, null)
  endpoint_dns_name_variable = try("{{${each.value.tracker.endpoint_dns_name_variable}}}", null)
  endpoint_ip                = try(each.value.tracker.endpoint_ip, each.value.tracker.endpoint_tcp_udp_ip, null)
  endpoint_ip_variable       = try("{{${each.value.tracker.endpoint_ip_variable}}}", null)
  endpoint_tracker_type      = lookup({ "icmp" = "ipv6-interface-icmp", "http" = "ipv6-interface" }, try(each.value.tracker.endpoint_tracker_type, ""), null)
  icmp_interval              = try(each.value.tracker.endpoint_tracker_type, "http") == "icmp" ? try(each.value.tracker.interval, null) : null
  icmp_interval_variable     = try(each.value.tracker.endpoint_tracker_type, "http") == "icmp" ? try("{{${each.value.tracker.interval_variable}}}", null) : null
  interval                   = try(each.value.tracker.endpoint_tracker_type, "http") == "http" ? try(each.value.tracker.interval, null) : null
  interval_variable          = try(each.value.tracker.endpoint_tracker_type, "http") == "http" ? try("{{${each.value.tracker.interval_variable}}}", null) : null
  multiplier                 = try(each.value.tracker.multiplier, null)
  multiplier_variable        = try("{{${each.value.tracker.multiplier_variable}}}", null)
  threshold                  = try(each.value.tracker.threshold, null)
  threshold_variable         = try("{{${each.value.tracker.threshold_variable}}}", null)
  tracker_name               = try(each.value.tracker.tracker_name, null)
  tracker_name_variable      = try("{{${each.value.tracker.tracker_name_variable}}}", null)
  tracker_type               = try(each.value.tracker.tracker_type, null)
  tracker_type_variable      = try("{{${each.value.tracker.tracker_type_variable}}}", null)
}

resource "sdwan_transport_management_vpn_feature" "transport_management_vpn_feature" {
  for_each = {
    for transport in try(local.feature_profiles.transport_profiles, {}) :
    "${transport.name}-management_vpn" => transport
    if try(transport.management_vpn, null) != null
  }
  name               = try(each.value.management_vpn.name, local.defaults.sdwan.feature_profiles.transport_profiles.management_vpn.name)
  description        = try(each.value.management_vpn.description, null)
  feature_profile_id = sdwan_transport_feature_profile.transport_feature_profile[each.value.name].id
  ipv4_static_routes = try(length(each.value.management_vpn.ipv4_static_routes) == 0, true) ? null : [for route in each.value.management_vpn.ipv4_static_routes : {
    administrative_distance          = try(route.administrative_distance, null)
    administrative_distance_variable = try("{{${route.administrative_distance_variable}}}", null)
    gateway                          = try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.management_vpn.ipv4_static_routes.gateway) == "nexthop" ? "nextHop" : try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.management_vpn.ipv4_static_routes.gateway)
    network_address                  = try(route.network_address, null)
    network_address_variable         = try("{{${route.network_address_variable}}}", null)
    next_hops = try(length(route.next_hops) == 0, true) ? null : [for nh in route.next_hops : {
      address                          = try(nh.address, null)
      address_variable                 = try("{{${nh.address_variable}}}", null)
      administrative_distance          = try(nh.administrative_distance, null)
      administrative_distance_variable = try("{{${nh.administrative_distance_variable}}}", null)
    }]
    subnet_mask          = try(route.subnet_mask, null)
    subnet_mask_variable = try("{{${route.subnet_mask_variable}}}", null)
  }]
  ipv6_static_routes = try(length(each.value.management_vpn.ipv6_static_routes) == 0, true) ? null : [for route in each.value.management_vpn.ipv6_static_routes : {
    nat          = try(route.nat, null)
    nat_variable = try("{{${route.nat_variable}}}", null)
    next_hops = try(length(route.next_hops) == 0, true) ? null : [for nh in route.next_hops : {
      address                          = try(nh.address, null)
      address_variable                 = try("{{${nh.address_variable}}}", null)
      administrative_distance          = try(nh.administrative_distance, null)
      administrative_distance_variable = try("{{${nh.administrative_distance_variable}}}", null)
    }]
    gateway         = try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.management_vpn.ipv6_static_routes.gateway) == "nexthop" ? "nextHop" : try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.management_vpn.ipv6_static_routes.gateway)
    null0           = try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.management_vpn.ipv6_static_routes.gateway) == "null0" ? true : null
    prefix          = try(route.prefix, null)
    prefix_variable = try("{{${route.prefix_variable}}}", null)
  }]
  new_host_mappings = try(length(each.value.management_vpn.host_mappings) == 0, true) ? null : [for host in each.value.management_vpn.host_mappings : {
    host_name                     = try(host.hostname, null)
    host_name_variable            = try("{{${host.hostname_variable}}}", null)
    list_of_ip_addresses          = try(host.ips, null)
    list_of_ip_addresses_variable = try("{{${host.ips_variable}}}", null)
  }]
  primary_dns_address_ipv4            = try(each.value.management_vpn.ipv4_primary_dns_address, null)
  primary_dns_address_ipv4_variable   = try("{{${each.value.management_vpn.ipv4_primary_dns_address_variable}}}", null)
  primary_dns_address_ipv6            = try(each.value.management_vpn.ipv6_primary_dns_address, null)
  primary_dns_address_ipv6_variable   = try("{{${each.value.management_vpn.ipv6_primary_dns_address_variable}}}", null)
  secondary_dns_address_ipv4          = try(each.value.management_vpn.ipv4_secondary_dns_address, null)
  secondary_dns_address_ipv4_variable = try("{{${each.value.management_vpn.ipv4_secondary_dns_address_variable}}}", null)
  secondary_dns_address_ipv6          = try(each.value.management_vpn.ipv6_secondary_dns_address, null)
  secondary_dns_address_ipv6_variable = try("{{${each.value.management_vpn.ipv6_secondary_dns_address_variable}}}", null)
  vpn_description                     = try(each.value.management_vpn.vpn_description, null)
  vpn_description_variable            = try("{{${each.value.management_vpn.vpn_description_variable}}}", null)
}

resource "sdwan_transport_management_vpn_interface_ethernet_feature" "transport_management_vpn_interface_ethernet_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for management_vpn in try([profile.management_vpn], []) : [
          for interface in try(management_vpn.ethernet_interfaces, []) : {
            profile        = profile
            management_vpn = management_vpn
            interface      = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-management_vpn-${interface_item.interface.name}" => interface_item
  }
  name                                = each.value.interface.name
  description                         = try(each.value.interface.description, null)
  feature_profile_id                  = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_management_vpn_feature_id = sdwan_transport_management_vpn_feature.transport_management_vpn_feature["${each.value.profile.name}-management_vpn"].id
  arp_entries = try(length(each.value.interface.arp_entries) == 0, true) ? null : [for arp in each.value.interface.arp_entries : {
    ip_address           = try(arp.ip_address, null)
    ip_address_variable  = try("{{${arp.ip_address_variable}}}", null)
    mac_address          = try(arp.mac_address, null)
    mac_address_variable = try("{{${arp.mac_address_variable}}}", null)
  }]
  arp_timeout                         = try(each.value.interface.arp_timeout, null)
  arp_timeout_variable                = try("{{${each.value.interface.arp_timeout_variable}}}", null)
  autonegotiate                       = try(each.value.interface.autonegotiate, null)
  autonegotiate_variable              = try("{{${each.value.interface.autonegotiate_variable}}}", null)
  duplex                              = try(each.value.interface.duplex, null)
  duplex_variable                     = try("{{${each.value.interface.duplex_variable}}}", null)
  enable_dhcpv6                       = try(each.value.interface.ipv6_address_type, null) == "dynamic" ? true : null
  icmp_redirect_disable               = try(each.value.interface.icmp_redirect_disable, null)
  icmp_redirect_disable_variable      = try("{{${each.value.interface.icmp_redirect_disable_variable}}}", null)
  interface_description               = try(each.value.interface.interface_description, null)
  interface_description_variable      = try("{{${each.value.interface.interface_description_variable}}}", null)
  interface_mtu                       = try(each.value.interface.interface_mtu, null)
  interface_mtu_variable              = try("{{${each.value.interface.interface_mtu_variable}}}", null)
  interface_name                      = try(each.value.interface.interface_name, null)
  interface_name_variable             = try("{{${each.value.interface.interface_name_variable}}}", null)
  ip_directed_broadcast               = try(each.value.interface.ip_directed_broadcast, null)
  ip_directed_broadcast_variable      = try("{{${each.value.interface.ip_directed_broadcast_variable}}}", null)
  ip_mtu                              = try(each.value.interface.ip_mtu, null)
  ip_mtu_variable                     = try("{{${each.value.interface.ip_mtu_variable}}}", null)
  ipv4_auto_detect_bandwidth          = try(each.value.interface.auto_detect_bandwidth, null)
  ipv4_auto_detect_bandwidth_variable = try("{{${each.value.interface.auto_detect_bandwidth_variable}}}", null)
  ipv4_address                        = try(each.value.interface.ipv4_address, null)
  ipv4_address_variable               = try("{{${each.value.interface.ipv4_address_variable}}}", null)
  ipv4_address_type                   = try(each.value.interface.ipv4_address_type, null)
  ipv4_address_type_variable          = try("{{${each.value.interface.ipv4_address_type_variable}}}", null)
  ipv4_dhcp_distance                  = try(each.value.interface.ipv4_dhcp_distance, null)
  ipv4_dhcp_distance_variable         = try("{{${each.value.interface.ipv4_dhcp_distance_variable}}}", null)
  ipv4_dhcp_helper                    = try(each.value.interface.ipv4_dhcp_helpers, null)
  ipv4_dhcp_helper_variable           = try("{{${each.value.interface.ipv4_dhcp_helpers_variable}}}", null)
  ipv4_iperf_server                   = try(each.value.interface.iperf_server, null)
  ipv4_iperf_server_variable          = try("{{${each.value.interface.iperf_server_variable}}}", null)
  ipv4_secondary_addresses = try(length(each.value.interface.ipv4_secondary_addresses) == 0, true) ? null : [for a in each.value.interface.ipv4_secondary_addresses : {
    address              = try(a.address, null)
    address_variable     = try("{{${a.address_variable}}}", null)
    subnet_mask          = try(a.subnet_mask, null)
    subnet_mask_variable = try("{{${a.subnet_mask_variable}}}", null)
  }]
  ipv4_subnet_mask           = try(each.value.interface.ipv4_subnet_mask, null)
  ipv4_subnet_mask_variable  = try("{{${each.value.interface.ipv4_subnet_mask_variable}}}", null)
  ipv6_address               = try(each.value.interface.ipv6_address, null)
  ipv6_address_variable      = try("{{${each.value.interface.ipv6_address_variable}}}", null)
  ipv6_address_type          = try(each.value.interface.ipv6_address_type, null)
  ipv6_address_type_variable = try("{{${each.value.interface.ipv6_address_type_variable}}}", null)
  load_interval              = try(each.value.interface.load_interval, null)
  load_interval_variable     = try("{{${each.value.interface.load_interval_variable}}}", null)
  mac_address                = try(each.value.interface.mac_address, null)
  mac_address_variable       = try("{{${each.value.interface.mac_address_variable}}}", null)
  media_type                 = try(each.value.interface.media_type, null)
  media_type_variable        = try("{{${each.value.interface.media_type_variable}}}", null)
  shutdown                   = try(each.value.interface.shutdown, null)
  shutdown_variable          = try("{{${each.value.interface.shutdown_variable}}}", null)
  speed                      = try(each.value.interface.speed, null)
  speed_variable             = try("{{${each.value.interface.speed_variable}}}", null)
  tcp_mss                    = try(each.value.interface.tcp_mss, null)
  tcp_mss_variable           = try("{{${each.value.interface.tcp_mss_variable}}}", null)
}

resource "sdwan_transport_routing_ospf_feature" "transport_routing_ospf_feature" {
  for_each = {
    for ospf_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for ospf in try(profile.ospf_features, []) : {
          profile = profile
          ospf    = ospf
        }
      ]
    ])
    : "${ospf_item.profile.name}-${ospf_item.ospf.name}" => ospf_item
  }
  name                                               = each.value.ospf.name
  description                                        = try(each.value.ospf.description, null)
  feature_profile_id                                 = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  router_id                                          = try(each.value.ospf.router_id, null)
  router_id_variable                                 = try("{{${each.value.ospf.router_id_variable}}}", null)
  reference_bandwidth                                = try(each.value.ospf.reference_bandwidth, null)
  reference_bandwidth_variable                       = try("{{${each.value.ospf.reference_bandwidth_variable}}}", null)
  rfc_1583_compatible                                = try(each.value.ospf.rfc1583_compatibility, null)
  rfc_1583_compatible_variable                       = try("{{${each.value.ospf.rfc1583_compatibility_variable}}}", null)
  default_information_originate                      = try(each.value.ospf.default_originate, null)
  default_information_originate_always               = try(each.value.ospf.default_originate_always, null)
  default_information_originate_always_variable      = try("{{${each.value.ospf.default_originate_always_variable}}}", null)
  default_information_originate_metric               = try(each.value.ospf.default_originate_metric, null)
  default_information_originate_metric_variable      = try("{{${each.value.ospf.default_originate_metric_variable}}}", null)
  default_information_originate_metric_type          = try(each.value.ospf.default_originate_metric_type, null)
  default_information_originate_metric_type_variable = try("{{${each.value.ospf.default_originate_metric_type_variable}}}", null)
  distance_external                                  = try(each.value.ospf.distance_external, null)
  distance_external_variable                         = try("{{${each.value.ospf.distance_external_variable}}}", null)
  distance_inter_area                                = try(each.value.ospf.distance_inter_area, null)
  distance_inter_area_variable                       = try("{{${each.value.ospf.distance_inter_area_variable}}}", null)
  distance_intra_area                                = try(each.value.ospf.distance_intra_area, null)
  distance_intra_area_variable                       = try("{{${each.value.ospf.distance_intra_area_variable}}}", null)
  spf_calculation_delay                              = try(each.value.ospf.spf_calculation_delay, null)
  spf_calculation_delay_variable                     = try("{{${each.value.ospf.spf_calculation_delay_variable}}}", null)
  spf_initial_hold_time                              = try(each.value.ospf.spf_initial_hold_time, null)
  spf_initial_hold_time_variable                     = try("{{${each.value.ospf.spf_initial_hold_time_variable}}}", null)
  spf_maximum_hold_time                              = try(each.value.ospf.spf_maximum_hold_time, null)
  spf_maximum_hold_time_variable                     = try("{{${each.value.ospf.spf_maximum_hold_time_variable}}}", null)
  route_policy_id                                    = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${each.value.ospf.route_policy}"].id, null)
  redistributes = try(length(each.value.ospf.redistributes) == 0, true) ? null : [for redistribute in each.value.ospf.redistributes : {
    protocol          = try(redistribute.protocol, null)
    protocol_variable = try("{{${redistribute.protocol_variable}}}", null)
    route_policy_id   = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${redistribute.route_policy}"].id, null)
  }]
  router_lsas = try(length(each.value.ospf.router_lsa_advertisement_type) == 0, true) ? null : [{
    type          = try(each.value.ospf.router_lsa_advertisement_type, null)
    type_variable = try("{{${each.value.ospf.router_lsa_advertisement_type_variable}}}", null)
    time          = try(each.value.ospf.router_lsa_advertisement_time, null)
    time_variable = try("{{${each.value.ospf.router_lsa_advertisement_time_variable}}}", null)
  }]
  areas = try(length(each.value.ospf.areas) == 0, true) ? null : [for area in each.value.ospf.areas : {
    area_number          = try(area.number, null)
    area_number_variable = try("{{${area.number_variable}}}", null)
    area_type            = try(area.type, null)
    area_type_variable   = try("{{${area.type_variable}}}", null)
    no_summary           = try(area.no_summary, null)
    no_summary_variable  = try("{{${area.no_summary_variable}}}", null)
    interfaces = try(length(area.interfaces) == 0, true) ? null : [for interface in area.interfaces : {
      name                                = try(interface.name, null)
      name_variable                       = try("{{${interface.name_variable}}}", null)
      hello_interval                      = try(interface.hello_interval, null)
      hello_interval_variable             = try("{{${interface.hello_interval_variable}}}", null)
      dead_interval                       = try(interface.dead_interval, null)
      dead_interval_variable              = try("{{${interface.dead_interval_variable}}}", null)
      lsa_retransmit_interval             = try(interface.lsa_retransmit_interval, null)
      lsa_retransmit_interval_variable    = try("{{${interface.lsa_retransmit_interval_variable}}}", null)
      cost                                = try(interface.cost, null)
      cost_variable                       = try("{{${interface.cost_variable}}}", null)
      designated_router_priority          = try(interface.designated_router_priority, null)
      designated_router_priority_variable = try("{{${interface.designated_router_priority_variable}}}", null)
      network_type                        = try(interface.network_type, null)
      network_type_variable               = try("{{${interface.network_type_variable}}}", null)
      passive_interface                   = try(interface.passive, null)
      passive_interface_variable          = try("{{${interface.passive_variable}}}", null)
      authentication_type                 = try(interface.authentication_type, null)
      authentication_type_variable        = try("{{${interface.authentication_type_variable}}}", null)
      message_digest_key_id               = try(interface.authentication_message_digest_key_id, null)
      message_digest_key_id_variable      = try("{{${interface.authentication_message_digest_key_id_variable}}}", null)
      message_digest_key                  = try(interface.authentication_message_digest_key_version, null) == null ? try(interface.authentication_message_digest_key, null) : null
      message_digest_key_wo               = try(interface.authentication_message_digest_key_version, null) != null && try(interface.authentication_message_digest_key_variable, null) == null ? try(interface.authentication_message_digest_key, null) : null
      message_digest_key_wo_version       = try(interface.authentication_message_digest_key, null) == null || try(interface.authentication_message_digest_key_variable, null) != null ? null : try(interface.authentication_message_digest_key_version, null)
      message_digest_key_variable         = try("{{${interface.authentication_message_digest_key_variable}}}", null)
    }]
    ranges = try(length(area.ranges) == 0, true) ? null : [for range in area.ranges : {
      ip_address            = try(range.network_address, null)
      ip_address_variable   = try("{{${range.network_address_variable}}}", null)
      subnet_mask           = try(range.subnet_mask, null)
      subnet_mask_variable  = try("{{${range.subnet_mask_variable}}}", null)
      cost                  = try(range.cost, null)
      cost_variable         = try("{{${range.cost_variable}}}", null)
      no_advertise          = try(range.no_advertise, null)
      no_advertise_variable = try("{{${range.no_advertise_variable}}}", null)
    }]
  }]
}

resource "sdwan_transport_routing_ospfv3_ipv4_feature" "transport_routing_ospfv3_ipv4_feature" {
  for_each = {
    for ospf_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for ospf in try(profile.ospfv3_ipv4_features, []) : {
          profile = profile
          ospf    = ospf
        }
      ]
    ])
    : "${ospf_item.profile.name}-${ospf_item.ospf.name}" => ospf_item
  }
  name                                               = each.value.ospf.name
  description                                        = try(each.value.ospf.description, null)
  feature_profile_id                                 = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  router_id                                          = try(each.value.ospf.router_id, null)
  router_id_variable                                 = try("{{${each.value.ospf.router_id_variable}}}", null)
  reference_bandwidth                                = try(each.value.ospf.reference_bandwidth, null)
  reference_bandwidth_variable                       = try("{{${each.value.ospf.reference_bandwidth_variable}}}", null)
  rfc_1583_compatible                                = try(each.value.ospf.rfc1583_compatibility, null)
  rfc_1583_compatible_variable                       = try("{{${each.value.ospf.rfc1583_compatibility_variable}}}", null)
  default_information_originate                      = try(each.value.ospf.default_originate, null)
  default_information_originate_always               = try(each.value.ospf.default_originate_always, null)
  default_information_originate_always_variable      = try("{{${each.value.ospf.default_originate_always_variable}}}", null)
  default_information_originate_metric               = try(each.value.ospf.default_originate_metric, null)
  default_information_originate_metric_variable      = try("{{${each.value.ospf.default_originate_metric_variable}}}", null)
  default_information_originate_metric_type          = try(each.value.ospf.default_originate_metric_type, null)
  default_information_originate_metric_type_variable = try("{{${each.value.ospf.default_originate_metric_type_variable}}}", null)
  distance                                           = try(each.value.ospf.distance, null)
  distance_external                                  = try(each.value.ospf.distance_external, null)
  distance_external_variable                         = try("{{${each.value.ospf.distance_external_variable}}}", null)
  distance_inter_area                                = try(each.value.ospf.distance_inter_area, null)
  distance_inter_area_variable                       = try("{{${each.value.ospf.distance_inter_area_variable}}}", null)
  distance_intra_area                                = try(each.value.ospf.distance_intra_area, null)
  distance_intra_area_variable                       = try("{{${each.value.ospf.distance_intra_area_variable}}}", null)
  filter                                             = try(each.value.ospf.filter, null)
  filter_variable                                    = try("{{${each.value.ospf.filter_variable}}}", null)
  spf_calculation_delay                              = try(each.value.ospf.spf_calculation_delay, null)
  spf_calculation_delay_variable                     = try("{{${each.value.ospf.spf_calculation_delay_variable}}}", null)
  spf_initial_hold_time                              = try(each.value.ospf.spf_initial_hold_time, null)
  spf_initial_hold_time_variable                     = try("{{${each.value.ospf.spf_initial_hold_time_variable}}}", null)
  spf_maximum_hold_time                              = try(each.value.ospf.spf_maximum_hold_time, null)
  spf_maximum_hold_time_variable                     = try("{{${each.value.ospf.spf_maximum_hold_time_variable}}}", null)
  route_policy_id                                    = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${each.value.ospf.route_policy}"].id, null)
  redistributes = try(length(each.value.ospf.redistributes) == 0, true) ? null : [for redistribute in each.value.ospf.redistributes : {
    protocol                      = try(redistribute.protocol, null)
    protocol_variable             = try("{{${redistribute.protocol_variable}}}", null)
    nat_dia                       = try(redistribute.nat_dia, null)
    nat_dia_variable              = try("{{${redistribute.nat_dia_variable}}}", null)
    route_policy_id               = try(sdwan_transport_route_policy_feature.transport_route_policy_feature["${each.value.profile.name}-${redistribute.route_policy}"].id, null)
    translate_rib_metric          = try(redistribute.translate_rib_metric, null)
    translate_rib_metric_variable = try("{{${redistribute.translate_rib_metric_variable}}}", null)
  }]
  router_lsa_action                   = try(each.value.ospf.router_lsa_action, null)
  router_lsa_on_startup_time          = try(each.value.ospf.router_lsa_on_startup_time, null)
  router_lsa_on_startup_time_variable = try("{{${each.value.ospf.router_lsa_on_startup_time_variable}}}", null)
  areas = try(length(each.value.ospf.areas) == 0, true) ? null : [for area in each.value.ospf.areas : {
    area_number               = try(area.number, null)
    area_number_variable      = try("{{${area.number_variable}}}", null)
    area_type                 = try(area.type, null)
    area_type_variable        = try("{{${area.type_variable}}}", null)
    always_translate          = try(area.always_translate, null)
    always_translate_variable = try("{{${area.always_translate_variable}}}", null)
    no_summary                = try(area.no_summary, null)
    no_summary_variable       = try("{{${area.no_summary_variable}}}", null)
    interfaces = try(length(area.interfaces) == 0, true) ? null : [for interface in area.interfaces : {
      name                             = try(interface.name, null)
      name_variable                    = try("{{${interface.name_variable}}}", null)
      authentication_type              = try(interface.authentication_type, null)
      authentication_type_variable     = try("{{${interface.authentication_type_variable}}}", null)
      authentication_spi               = try(interface.authentication_ipsec_spi, null)
      authentication_spi_variable      = try("{{${interface.authentication_ipsec_spi_variable}}}", null)
      authentication_key               = try(interface.authentication_ipsec_key_version, null) == null ? try(interface.authentication_ipsec_key, null) : null
      authentication_key_wo            = try(interface.authentication_ipsec_key_version, null) != null && try(interface.authentication_ipsec_key_variable, null) == null ? try(interface.authentication_ipsec_key, null) : null
      authentication_key_wo_version    = try(interface.authentication_ipsec_key, null) == null || try(interface.authentication_ipsec_key_variable, null) != null ? null : try(interface.authentication_ipsec_key_version, null)
      authentication_key_variable      = try("{{${interface.authentication_ipsec_key_variable}}}", null)
      cost                             = try(interface.cost, null)
      cost_variable                    = try("{{${interface.cost_variable}}}", null)
      hello_interval                   = try(interface.hello_interval, null)
      hello_interval_variable          = try("{{${interface.hello_interval_variable}}}", null)
      dead_interval                    = try(interface.dead_interval, null)
      dead_interval_variable           = try("{{${interface.dead_interval_variable}}}", null)
      lsa_retransmit_interval          = try(interface.lsa_retransmit_interval, null)
      lsa_retransmit_interval_variable = try("{{${interface.lsa_retransmit_interval_variable}}}", null)
      network_type                     = try(interface.network_type, null)
      network_type_variable            = try("{{${interface.network_type_variable}}}", null)
      passive_interface                = try(interface.passive, null)
      passive_interface_variable       = try("{{${interface.passive_variable}}}", null)
    }]
    ranges = try(length(area.ranges) == 0, true) ? null : [for range in area.ranges : {
      cost                  = try(range.cost, null)
      cost_variable         = try("{{${range.cost_variable}}}", null)
      ip_address            = try(range.network_address, null)
      ip_address_variable   = try("{{${range.network_address_variable}}}", null)
      subnet_mask           = try(range.subnet_mask, null)
      subnet_mask_variable  = try("{{${range.subnet_mask_variable}}}", null)
      no_advertise          = try(range.no_advertise, null)
      no_advertise_variable = try("{{${range.no_advertise_variable}}}", null)
    }]
  }]
}

resource "sdwan_transport_wan_vpn_feature" "transport_wan_vpn_feature" {
  for_each = {
    for transport in try(local.feature_profiles.transport_profiles, {}) :
    "${transport.name}-wan_vpn" => transport
    if try(transport.wan_vpn, null) != null
  }
  name                         = try(each.value.wan_vpn.name, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.name)
  description                  = try(each.value.wan_vpn.description, null)
  feature_profile_id           = sdwan_transport_feature_profile.transport_feature_profile[each.value.name].id
  enhance_ecmp_keying          = try(each.value.wan_vpn.enhance_ecmp_keying, null)
  enhance_ecmp_keying_variable = try("{{${each.value.wan_vpn.enhance_ecmp_keying_variable}}}", null)
  ipv4_static_routes = try(length(each.value.wan_vpn.ipv4_static_routes) == 0, true) ? null : [for route in each.value.wan_vpn.ipv4_static_routes : {
    administrative_distance          = try(route.administrative_distance, null)
    administrative_distance_variable = try("{{${route.administrative_distance_variable}}}", null)
    gateway                          = try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ipv4_static_routes.gateway) == "nexthop" ? "nextHop" : try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ipv4_static_routes.gateway)
    next_hops = try(length(route.next_hops) == 0, true) ? null : [for nh in route.next_hops : {
      address                          = try(nh.address, null)
      address_variable                 = try("{{${nh.address_variable}}}", null)
      administrative_distance          = try(nh.administrative_distance, null)
      administrative_distance_variable = try("{{${nh.administrative_distance_variable}}}", null)
    }]
    network_address          = try(route.network_address, null)
    network_address_variable = try("{{${route.network_address_variable}}}", null)
    subnet_mask              = try(route.subnet_mask, null)
    subnet_mask_variable     = try("{{${route.subnet_mask_variable}}}", null)
  }]
  ipv6_static_routes = try(length(each.value.wan_vpn.ipv6_static_routes) == 0, true) ? null : [for route in each.value.wan_vpn.ipv6_static_routes : {
    nat = try(route.nat, null)
    next_hops = try(length(route.next_hops) == 0, true) ? null : [for nh in route.next_hops : {
      address                          = try(nh.address, null)
      address_variable                 = try("{{${nh.address_variable}}}", null)
      administrative_distance          = try(nh.administrative_distance, null)
      administrative_distance_variable = try("{{${nh.administrative_distance_variable}}}", null)
    }]
    gateway         = try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ipv6_static_routes.gateway) == "nexthop" ? "nextHop" : try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ipv6_static_routes.gateway)
    null0           = try(route.gateway, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ipv6_static_routes.gateway) == "null0" ? true : null
    prefix          = try(route.prefix, null)
    prefix_variable = try("{{${route.prefix_variable}}}", null)
  }]
  nat_64_v4_pools = try(length(each.value.wan_vpn.nat_64_v4_pools) == 0, true) ? null : [for pool in each.value.wan_vpn.nat_64_v4_pools : {
    nat64_v4_pool_name                 = try(pool.name, null)
    nat64_v4_pool_name_variable        = try("{{${pool.name_variable}}}", null)
    nat64_v4_pool_overload             = try(pool.overload, null)
    nat64_v4_pool_overload_variable    = try("{{${pool.overload_variable}}}", null)
    nat64_v4_pool_range_end            = try(pool.range_end, null)
    nat64_v4_pool_range_end_variable   = try("{{${pool.range_end_variable}}}", null)
    nat64_v4_pool_range_start          = try(pool.range_start, null)
    nat64_v4_pool_range_start_variable = try("{{${pool.range_start_variable}}}", null)
  }]
  new_host_mappings = try(length(each.value.wan_vpn.host_mappings) == 0, true) ? null : [for host in each.value.wan_vpn.host_mappings : {
    host_name                     = try(host.hostname, null)
    host_name_variable            = try("{{${host.hostname_variable}}}", null)
    list_of_ip_addresses          = try(host.ips, null)
    list_of_ip_addresses_variable = try("{{${host.ips_variable}}}", null)
  }]
  primary_dns_address_ipv4            = try(each.value.wan_vpn.ipv4_primary_dns_address, null)
  primary_dns_address_ipv4_variable   = try("{{${each.value.wan_vpn.ipv4_primary_dns_address_variable}}}", null)
  primary_dns_address_ipv6            = try(each.value.wan_vpn.ipv6_primary_dns_address, null)
  primary_dns_address_ipv6_variable   = try("{{${each.value.wan_vpn.ipv6_primary_dns_address_variable}}}", null)
  secondary_dns_address_ipv4          = try(each.value.wan_vpn.ipv4_secondary_dns_address, null)
  secondary_dns_address_ipv4_variable = try("{{${each.value.wan_vpn.ipv4_secondary_dns_address_variable}}}", null)
  secondary_dns_address_ipv6          = try(each.value.wan_vpn.ipv6_secondary_dns_address, null)
  secondary_dns_address_ipv6_variable = try("{{${each.value.wan_vpn.ipv6_secondary_dns_address_variable}}}", null)
  services = try(length(each.value.wan_vpn.services) == 0, true) ? null : [for service in each.value.wan_vpn.services : {
    service_type = service
  }]
  vpn = 0
}

resource "sdwan_transport_wan_vpn_feature_associate_routing_bgp_feature" "transport_wan_vpn_feature_associate_routing_bgp_feature" {
  for_each = {
    for profile in try(local.feature_profiles.transport_profiles, {}) :
    "${profile.name}-wan_vpn-routing_bgp" => profile
    if try(profile.wan_vpn.bgp, null) != null
  }
  feature_profile_id               = sdwan_transport_feature_profile.transport_feature_profile[each.value.name].id
  transport_wan_vpn_feature_id     = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.name}-wan_vpn"].id
  transport_routing_bgp_feature_id = sdwan_transport_routing_bgp_feature.transport_routing_bgp_feature["${each.value.name}-${each.value.wan_vpn.bgp}"].id
}

resource "sdwan_transport_wan_vpn_feature_associate_routing_ospf_feature" "transport_wan_vpn_feature_associate_routing_ospf_feature" {
  for_each = {
    for profile in try(local.feature_profiles.transport_profiles, {}) :
    "${profile.name}-wan_vpn-routing_ospf" => profile
    if try(profile.wan_vpn.ospf, null) != null
  }
  feature_profile_id                = sdwan_transport_feature_profile.transport_feature_profile[each.value.name].id
  transport_wan_vpn_feature_id      = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.name}-wan_vpn"].id
  transport_routing_ospf_feature_id = sdwan_transport_routing_ospf_feature.transport_routing_ospf_feature["${each.value.name}-${each.value.wan_vpn.ospf}"].id
}

resource "sdwan_transport_wan_vpn_feature_associate_routing_ospfv3_ipv4_feature" "transport_wan_vpn_feature_associate_routing_ospfv3_ipv4_feature" {
  for_each = {
    for profile in try(local.feature_profiles.transport_profiles, {}) :
    "${profile.name}-wan_vpn-routing_ospfv3_ipv4" => profile
    if try(profile.wan_vpn.ospfv3_ipv4, null) != null
  }
  feature_profile_id                       = sdwan_transport_feature_profile.transport_feature_profile[each.value.name].id
  transport_wan_vpn_feature_id             = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.name}-wan_vpn"].id
  transport_routing_ospfv3_ipv4_feature_id = sdwan_transport_routing_ospfv3_ipv4_feature.transport_routing_ospfv3_ipv4_feature["${each.value.name}-${each.value.wan_vpn.ospfv3_ipv4}"].id
}

resource "sdwan_transport_wan_vpn_interface_cellular_feature" "transport_wan_vpn_interface_cellular_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.cellular_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}" => interface_item
  }
  name                         = each.value.interface.name
  description                  = try(each.value.interface.description, null)
  feature_profile_id           = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  acl_ipv4_egress_feature_id   = try(sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${each.value.profile.name}-${each.value.interface.ipv4_egress_acl}"].id, null)
  acl_ipv4_ingress_feature_id  = try(sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${each.value.profile.name}-${each.value.interface.ipv4_ingress_acl}"].id, null)
  acl_ipv6_egress_feature_id   = try(sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${each.value.profile.name}-${each.value.interface.ipv6_egress_acl}"].id, null)
  acl_ipv6_ingress_feature_id  = try(sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${each.value.profile.name}-${each.value.interface.ipv6_ingress_acl}"].id, null)
  arps = try(length(each.value.interface.arp_entries) == 0, true) ? null : [for arp in each.value.interface.arp_entries : {
    ip_address           = try(arp.ip_address, null)
    ip_address_variable  = try("{{${arp.ip_address_variable}}}", null)
    mac_address          = try(arp.mac_address, null)
    mac_address_variable = try("{{${arp.mac_address_variable}}}", null)
  }]
  bandwidth_downstream                     = try(each.value.interface.bandwidth_downstream, null)
  bandwidth_downstream_variable            = try("{{${each.value.interface.bandwidth_downstream_variable}}}", null)
  bandwidth_upstream                       = try(each.value.interface.bandwidth_upstream, null)
  bandwidth_upstream_variable              = try("{{${each.value.interface.bandwidth_upstream_variable}}}", null)
  enable_ipv6                              = try(each.value.interface.enable_ipv6, null)
  enable_ipv6_variable                     = try("{{${each.value.interface.enable_ipv6_variable}}}", null)
  interface_description                    = try(each.value.interface.interface_description, null)
  interface_description_variable           = try("{{${each.value.interface.interface_description_variable}}}", null)
  interface_mtu                            = try(each.value.interface.interface_mtu, null)
  interface_mtu_variable                   = try("{{${each.value.interface.interface_mtu_variable}}}", null)
  interface_name                           = try(each.value.interface.interface_name, null)
  interface_name_variable                  = try("{{${each.value.interface.interface_name_variable}}}", null)
  ip_directed_broadcast                    = try(each.value.interface.ip_directed_broadcast, null)
  ip_directed_broadcast_variable           = try("{{${each.value.interface.ip_directed_broadcast_variable}}}", null)
  ip_mtu                                   = try(each.value.interface.ip_mtu, null)
  ip_mtu_variable                          = try("{{${each.value.interface.ip_mtu_variable}}}", null)
  ipv4_dhcp_helper                         = try(each.value.interface.ipv4_dhcp_helpers, null)
  ipv4_dhcp_helper_variable                = try("{{${each.value.interface.ipv4_dhcp_helpers_variable}}}", null)
  mrf_core_region_type                     = try(each.value.interface.tunnel_interface.mrf_core_region_type, null)
  mrf_enable_core_region                   = try(each.value.interface.tunnel_interface.mrf_enable_core_region, null)
  nat_ipv4                                 = try(each.value.interface.ipv4_nat, null)
  nat_ipv4_variable                        = try("{{${each.value.interface.ipv4_nat_variable}}}", null)
  nat_tcp_timeout                          = try(each.value.interface.ipv4_nat_tcp_timeout, null)
  nat_tcp_timeout_variable                 = try("{{${each.value.interface.ipv4_nat_tcp_timeout_variable}}}", null)
  nat_udp_timeout                          = try(each.value.interface.ipv4_nat_udp_timeout, null)
  nat_udp_timeout_variable                 = try("{{${each.value.interface.ipv4_nat_udp_timeout_variable}}}", null)
  per_tunnel_qos                           = try(each.value.interface.tunnel_interface.per_tunnel_qos, null)
  per_tunnel_qos_variable                  = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_variable}}}", null)
  qos_adaptive                             = try(each.value.interface.adaptive_qos, null)
  qos_adaptive_bandwidth_downstream        = try(each.value.interface.adaptive_qos_shaping_rate_downstream != null, null)
  qos_adaptive_bandwidth_upstream          = try(each.value.interface.adaptive_qos_shaping_rate_upstream != null, null)
  qos_adaptive_default_downstream          = try(each.value.interface.adaptive_qos_shaping_rate_downstream.default, null)
  qos_adaptive_default_downstream_variable = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.default_variable}}}", null)
  qos_adaptive_default_upstream            = try(each.value.interface.adaptive_qos_shaping_rate_upstream.default, null)
  qos_adaptive_default_upstream_variable   = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.default_variable}}}", null)
  qos_adaptive_max_downstream              = try(each.value.interface.adaptive_qos_shaping_rate_downstream.maximum, null)
  qos_adaptive_max_downstream_variable     = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.maximum_variable}}}", null)
  qos_adaptive_max_upstream                = try(each.value.interface.adaptive_qos_shaping_rate_upstream.maximum, null)
  qos_adaptive_max_upstream_variable       = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.maximum_variable}}}", null)
  qos_adaptive_min_downstream              = try(each.value.interface.adaptive_qos_shaping_rate_downstream.minimum, null)
  qos_adaptive_min_downstream_variable     = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.minimum_variable}}}", null)
  qos_adaptive_min_upstream                = try(each.value.interface.adaptive_qos_shaping_rate_upstream.minimum, null)
  qos_adaptive_min_upstream_variable       = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.minimum_variable}}}", null)
  qos_adaptive_period                      = try(each.value.interface.adaptive_qos_period, null)
  qos_adaptive_period_variable             = try("{{${each.value.interface.adaptive_qos_period_variable}}}", null)
  qos_shaping_rate                         = try(each.value.interface.shaping_rate, null)
  qos_shaping_rate_variable                = try("{{${each.value.interface.shaping_rate_variable}}}", null)
  service_provider                         = try(each.value.interface.service_provider, null)
  service_provider_variable                = try("{{${each.value.interface.service_provider_variable}}}", null)
  shutdown                                 = try(each.value.interface.shutdown, null)
  shutdown_variable                        = try("{{${each.value.interface.shutdown_variable}}}", null)
  tcp_mss                                  = try(each.value.interface.tcp_mss, null)
  tcp_mss_variable                         = try("{{${each.value.interface.tcp_mss_variable}}}", null)
  tloc_extension                           = try(each.value.interface.tloc_extension, null)
  tloc_extension_variable                  = try("{{${each.value.interface.tloc_extension_variable}}}", null)
  tunnel_interface                         = try(each.value.interface.tunnel_interface != null, null)
  tunnel_interface_encapsulations = try(each.value.interface.tunnel_interface == null, true) ? null : flatten([
    try(each.value.interface.tunnel_interface.ipsec_encapsulation, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.cellular_interfaces.tunnel_interface.ipsec_encapsulation) ? [{
      encapsulation       = "ipsec"
      preference          = try(each.value.interface.tunnel_interface.ipsec_preference, null)
      preference_variable = try("{{${each.value.interface.tunnel_interface.ipsec_preference_variable}}}", null)
      weight              = try(each.value.interface.tunnel_interface.ipsec_weight, null)
      weight_variable     = try("{{${each.value.interface.tunnel_interface.ipsec_weight_variable}}}", null)
    }] : [],
    try(each.value.interface.tunnel_interface.gre_encapsulation, false) ? [{
      encapsulation       = "gre"
      preference          = try(each.value.interface.tunnel_interface.gre_preference, null)
      preference_variable = try("{{${each.value.interface.tunnel_interface.gre_preference_variable}}}", null)
      weight              = try(each.value.interface.tunnel_interface.gre_weight, null)
      weight_variable     = try("{{${each.value.interface.tunnel_interface.gre_weight_variable}}}", null)
    }] : []
  ])
  tunnel_interface_allow_all                              = try(each.value.interface.tunnel_interface.allow_service_all, null)
  tunnel_interface_allow_all_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_all_variable}}}", null)
  tunnel_interface_allow_bfd                              = try(each.value.interface.tunnel_interface.allow_service_bfd, null)
  tunnel_interface_allow_bfd_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_bfd_variable}}}", null)
  tunnel_interface_allow_bgp                              = try(each.value.interface.tunnel_interface.allow_service_bgp, null)
  tunnel_interface_allow_bgp_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_bgp_variable}}}", null)
  tunnel_interface_allow_dhcp                             = try(each.value.interface.tunnel_interface.allow_service_dhcp, null)
  tunnel_interface_allow_dhcp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_dhcp_variable}}}", null)
  tunnel_interface_allow_dns                              = try(each.value.interface.tunnel_interface.allow_service_dns, null)
  tunnel_interface_allow_dns_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_dns_variable}}}", null)
  tunnel_interface_allow_https                            = try(each.value.interface.tunnel_interface.allow_service_https, null)
  tunnel_interface_allow_https_variable                   = try("{{${each.value.interface.tunnel_interface.allow_service_https_variable}}}", null)
  tunnel_interface_allow_icmp                             = try(each.value.interface.tunnel_interface.allow_service_icmp, null)
  tunnel_interface_allow_icmp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_icmp_variable}}}", null)
  tunnel_interface_allow_netconf                          = try(each.value.interface.tunnel_interface.allow_service_netconf, null)
  tunnel_interface_allow_netconf_variable                 = try("{{${each.value.interface.tunnel_interface.allow_service_netconf_variable}}}", null)
  tunnel_interface_allow_ntp                              = try(each.value.interface.tunnel_interface.allow_service_ntp, null)
  tunnel_interface_allow_ntp_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_ntp_variable}}}", null)
  tunnel_interface_allow_ospf                             = try(each.value.interface.tunnel_interface.allow_service_ospf, null)
  tunnel_interface_allow_ospf_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_ospf_variable}}}", null)
  tunnel_interface_allow_snmp                             = try(each.value.interface.tunnel_interface.allow_service_snmp, null)
  tunnel_interface_allow_snmp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_snmp_variable}}}", null)
  tunnel_interface_allow_ssh                              = try(each.value.interface.tunnel_interface.allow_service_ssh, null)
  tunnel_interface_allow_ssh_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_ssh_variable}}}", null)
  tunnel_interface_allow_stun                             = try(each.value.interface.tunnel_interface.allow_service_stun, null)
  tunnel_interface_allow_stun_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_stun_variable}}}", null)
  tunnel_interface_bind_loopback_tunnel                   = try(each.value.interface.tunnel_interface.bind_loopback_tunnel, null)
  tunnel_interface_bind_loopback_tunnel_variable          = try("{{${each.value.interface.tunnel_interface.bind_loopback_tunnel_variable}}}", null)
  tunnel_interface_border                                 = try(each.value.interface.tunnel_interface.border, null)
  tunnel_interface_border_variable                        = try("{{${each.value.interface.tunnel_interface.border_variable}}}", null)
  tunnel_interface_carrier                                = try(each.value.interface.tunnel_interface.carrier, null)
  tunnel_interface_carrier_variable                       = try("{{${each.value.interface.tunnel_interface.carrier_variable}}}", null)
  tunnel_interface_clear_dont_fragment                    = try(each.value.interface.tunnel_interface.clear_dont_fragment, null)
  tunnel_interface_clear_dont_fragment_variable           = try("{{${each.value.interface.tunnel_interface.clear_dont_fragment_variable}}}", null)
  tunnel_interface_color                                  = try(each.value.interface.tunnel_interface.color, null)
  tunnel_interface_color_description                      = try(each.value.interface.tunnel_interface.color_description, null)
  tunnel_interface_color_description_variable             = try("{{${each.value.interface.tunnel_interface.color_description_variable}}}", null)
  tunnel_interface_color_restrict                         = try(each.value.interface.tunnel_interface.restrict, null)
  tunnel_interface_color_restrict_variable                = try("{{${each.value.interface.tunnel_interface.restrict_variable}}}", null)
  tunnel_interface_color_variable                         = try("{{${each.value.interface.tunnel_interface.color_variable}}}", null)
  tunnel_interface_exclude_controller_group_list          = try(each.value.interface.tunnel_interface.exclude_controller_groups, null)
  tunnel_interface_exclude_controller_group_list_variable = try("{{${each.value.interface.tunnel_interface.exclude_controller_groups_variable}}}", null)
  tunnel_interface_full_port_hop                          = try(each.value.interface.tunnel_interface.full_port_hop, null)
  tunnel_interface_full_port_hop_variable                 = try("{{${each.value.interface.tunnel_interface.full_port_hop_variable}}}", null)
  tunnel_interface_groups                                 = try(each.value.interface.tunnel_interface.group, null)
  tunnel_interface_groups_variable                        = try("{{${each.value.interface.tunnel_interface.group_variable}}}", null)
  tunnel_interface_hello_interval                         = try(each.value.interface.tunnel_interface.hello_interval, null)
  tunnel_interface_hello_interval_variable                = try("{{${each.value.interface.tunnel_interface.hello_interval_variable}}}", null)
  tunnel_interface_hello_tolerance                        = try(each.value.interface.tunnel_interface.hello_tolerance, null)
  tunnel_interface_hello_tolerance_variable               = try("{{${each.value.interface.tunnel_interface.hello_tolerance_variable}}}", null)
  tunnel_interface_last_resort_circuit                    = try(each.value.interface.tunnel_interface.last_resort_circuit, null)
  tunnel_interface_last_resort_circuit_variable           = try("{{${each.value.interface.tunnel_interface.last_resort_circuit_variable}}}", null)
  tunnel_interface_low_bandwidth_link                     = try(each.value.interface.tunnel_interface.low_bandwidth_link, null)
  tunnel_interface_low_bandwidth_link_variable            = try("{{${each.value.interface.tunnel_interface.low_bandwidth_link_variable}}}", null)
  tunnel_interface_max_control_connections                = try(each.value.interface.tunnel_interface.max_control_connections, null)
  tunnel_interface_max_control_connections_variable       = try("{{${each.value.interface.tunnel_interface.max_control_connections_variable}}}", null)
  tunnel_interface_nat_refresh_interval                   = try(each.value.interface.tunnel_interface.nat_refresh_interval, null)
  tunnel_interface_nat_refresh_interval_variable          = try("{{${each.value.interface.tunnel_interface.nat_refresh_interval_variable}}}", null)
  tunnel_interface_network_broadcast                      = try(each.value.interface.tunnel_interface.network_broadcast, null)
  tunnel_interface_network_broadcast_variable             = try("{{${each.value.interface.tunnel_interface.network_broadcast_variable}}}", null)
  tunnel_interface_port_hop                               = try(each.value.interface.tunnel_interface.port_hop, null)
  tunnel_interface_port_hop_variable                      = try("{{${each.value.interface.tunnel_interface.port_hop_variable}}}", null)
  tunnel_interface_tunnel_tcp_mss                         = try(each.value.interface.tunnel_interface.tcp_mss, null)
  tunnel_interface_tunnel_tcp_mss_variable                = try("{{${each.value.interface.tunnel_interface.tcp_mss_variable}}}", null)
  tunnel_interface_vbond_as_stun_server                   = try(each.value.interface.tunnel_interface.vbond_as_stun_server, null)
  tunnel_interface_vbond_as_stun_server_variable          = try("{{${each.value.interface.tunnel_interface.vbond_as_stun_server_variable}}}", null)
  tunnel_interface_vmanage_connection_preference          = try(each.value.interface.tunnel_interface.vmanage_connection_preference, null)
  tunnel_interface_vmanage_connection_preference_variable = try("{{${each.value.interface.tunnel_interface.vmanage_connection_preference_variable}}}", null)
  tunnel_qos_mode                                         = try(each.value.interface.tunnel_interface.per_tunnel_qos_mode, null)
  tunnel_qos_mode_variable                                = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_mode_variable}}}", null)
}

resource "sdwan_transport_wan_vpn_interface_cellular_feature_associate_tracker_feature" "transport_wan_vpn_interface_cellular_feature_associate_tracker_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.cellular_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-tracker" => interface_item
    if try(interface_item.interface.ipv4_tracker, null) != null
  }
  feature_profile_id                              = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                    = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_cellular_feature_id = sdwan_transport_wan_vpn_interface_cellular_feature.transport_wan_vpn_interface_cellular_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_tracker_feature_id                    = sdwan_transport_tracker_feature.transport_tracker_feature["${each.value.profile.name}-${each.value.interface.ipv4_tracker}"].id
}

resource "sdwan_transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature" "transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.cellular_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-trackergroup" => interface_item
    if try(interface_item.interface.ipv4_tracker_group, null) != null
  }
  feature_profile_id                              = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                    = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_cellular_feature_id = sdwan_transport_wan_vpn_interface_cellular_feature.transport_wan_vpn_interface_cellular_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_tracker_group_feature_id              = sdwan_transport_tracker_group_feature.transport_tracker_group_feature["${each.value.profile.name}-${each.value.interface.ipv4_tracker_group}"].id
}

resource "sdwan_transport_wan_vpn_interface_dsl_ipoe_feature" "transport_wan_vpn_interface_dsl_ipoe_feature" {
  for_each = {
    for item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for interface in try(profile.wan_vpn.dsl_ipoe_interfaces, []) : {
          profile   = profile
          interface = interface
        }
      ]
    ]) : "${item.profile.name}-wan_vpn-${item.interface.name}" => item
  }
  name                                                    = each.value.interface.name
  description                                             = try(each.value.interface.description, null)
  feature_profile_id                                      = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                            = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  vdsl_slot                                               = try(each.value.interface.controller_slot, null)
  vdsl_slot_variable                                      = try("{{${each.value.interface.controller_slot_variable}}}", null)
  vdsl_mode                                               = try(each.value.interface.controller_mode, null)
  vdsl_sra                                                = try(each.value.interface.controller_sra, null)
  vdsl_sra_variable                                       = try("{{${each.value.interface.controller_sra_variable}}}", null)
  interface_name                                          = try(each.value.interface.ethernet_interface_name, null)
  interface_name_variable                                 = try("{{${each.value.interface.ethernet_interface_name_variable}}}", null)
  interface_description                                   = try(each.value.interface.ethernet_interface_description, null)
  interface_description_variable                          = try("{{${each.value.interface.ethernet_interface_description_variable}}}", null)
  vlan_id                                                 = try(each.value.interface.vlan_id, null)
  vlan_id_variable                                        = try("{{${each.value.interface.vlan_id_variable}}}", null)
  ipv4_address_type                                       = try(each.value.interface.ipv4_address_type, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.dsl_ipoe_interfaces.ipv4_address_type)
  ipv4_address                                            = try(each.value.interface.ipv4_address, null)
  ipv4_address_variable                                   = try("{{${each.value.interface.ipv4_address_variable}}}", null)
  ipv4_subnet_mask                                        = try(each.value.interface.ipv4_subnet_mask, null)
  ipv4_subnet_mask_variable                               = try("{{${each.value.interface.ipv4_subnet_mask_variable}}}", null)
  ipv4_dhcp_distance                                      = try(each.value.interface.ipv4_dhcp_distance, null)
  ipv4_dhcp_distance_variable                             = try("{{${each.value.interface.ipv4_dhcp_distance_variable}}}", null)
  ipv4_dhcp_helper                                        = try(each.value.interface.ipv4_dhcp_helper_address, null)
  ipv4_dhcp_helper_variable                               = try("{{${each.value.interface.ipv4_dhcp_helper_address_variable}}}", null)
  shutdown                                                = try(each.value.interface.shutdown, null)
  shutdown_variable                                       = try("{{${each.value.interface.shutdown_variable}}}", null)
  service_provider                                        = try(each.value.interface.service_provider, null)
  service_provider_variable                               = try("{{${each.value.interface.service_provider_variable}}}", null)
  bandwidth_upstream                                      = try(each.value.interface.bandwidth_upstream, null)
  bandwidth_upstream_variable                             = try("{{${each.value.interface.bandwidth_upstream_variable}}}", null)
  bandwidth_downstream                                    = try(each.value.interface.bandwidth_downstream, null)
  bandwidth_downstream_variable                           = try("{{${each.value.interface.bandwidth_downstream_variable}}}", null)
  nat_enabled                                             = try(each.value.interface.ipv4_nat, null)
  nat_enabled_variable                                    = try("{{${each.value.interface.ipv4_nat_variable}}}", null)
  nat_tcp_timeout                                         = try(each.value.interface.ipv4_nat_tcp_timeout, null)
  nat_tcp_timeout_variable                                = try("{{${each.value.interface.ipv4_nat_tcp_timeout_variable}}}", null)
  nat_udp_timeout                                         = try(each.value.interface.ipv4_nat_udp_timeout, null)
  nat_udp_timeout_variable                                = try("{{${each.value.interface.ipv4_nat_udp_timeout_variable}}}", null)
  ip_mtu                                                  = try(each.value.interface.ip_mtu, null)
  ip_mtu_variable                                         = try("{{${each.value.interface.ip_mtu_variable}}}", null)
  tcp_mss                                                 = try(each.value.interface.tcp_mss, null)
  tcp_mss_variable                                        = try("{{${each.value.interface.tcp_mss_variable}}}", null)
  tloc_extension                                          = try(each.value.interface.tloc_extension, null)
  tloc_extension_variable                                 = try("{{${each.value.interface.tloc_extension_variable}}}", null)
  ip_directed_broadcast                                   = try(each.value.interface.ip_directed_broadcast, null)
  ip_directed_broadcast_variable                          = try("{{${each.value.interface.ip_directed_broadcast_variable}}}", null)
  shaping_rate                                            = try(each.value.interface.shaping_rate, null)
  shaping_rate_variable                                   = try("{{${each.value.interface.shaping_rate_variable}}}", null)
  adaptive_qos                                            = try(each.value.interface.adaptive_qos, null)
  adaptive_qos_period                                     = try(each.value.interface.adaptive_qos_period, null)
  adaptive_qos_period_variable                            = try("{{${each.value.interface.adaptive_qos_period_variable}}}", null)
  shaping_rate_upstream                                   = try(each.value.interface.adaptive_qos_shaping_rate_upstream != null, null)
  shaping_rate_downstream                                 = try(each.value.interface.adaptive_qos_shaping_rate_downstream != null, null)
  min_shaping_rate_upstream                               = try(each.value.interface.adaptive_qos_shaping_rate_upstream.minimum, null)
  min_shaping_rate_upstream_variable                      = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.minimum_variable}}}", null)
  max_shaping_rate_upstream                               = try(each.value.interface.adaptive_qos_shaping_rate_upstream.maximum, null)
  max_shaping_rate_upstream_variable                      = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.maximum_variable}}}", null)
  default_shaping_rate_upstream                           = try(each.value.interface.adaptive_qos_shaping_rate_upstream.default, null)
  default_shaping_rate_upstream_variable                  = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.default_variable}}}", null)
  min_shaping_rate_downstream                             = try(each.value.interface.adaptive_qos_shaping_rate_downstream.minimum, null)
  min_shaping_rate_downstream_variable                    = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.minimum_variable}}}", null)
  max_shaping_rate_downstream                             = try(each.value.interface.adaptive_qos_shaping_rate_downstream.maximum, null)
  max_shaping_rate_downstream_variable                    = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.maximum_variable}}}", null)
  default_shaping_rate_downstream                         = try(each.value.interface.adaptive_qos_shaping_rate_downstream.default, null)
  default_shaping_rate_downstream_variable                = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.default_variable}}}", null)
  acl_ipv4_ingress_feature_id                             = try(sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${each.value.profile.name}-${each.value.interface.ipv4_ingress_acl}"].id, null)
  acl_ipv4_ingress_feature_id_variable                    = try("{{${each.value.interface.ipv4_ingress_acl_variable}}}", null)
  acl_ipv4_egress_feature_id                              = try(sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${each.value.profile.name}-${each.value.interface.ipv4_egress_acl}"].id, null)
  acl_ipv4_egress_feature_id_variable                     = try("{{${each.value.interface.ipv4_egress_acl_variable}}}", null)
  acl_ipv6_ingress_feature_id                             = try(sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${each.value.profile.name}-${each.value.interface.ipv6_ingress_acl}"].id, null)
  acl_ipv6_ingress_feature_id_variable                    = try("{{${each.value.interface.ipv6_ingress_acl_variable}}}", null)
  acl_ipv6_egress_feature_id                              = try(sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${each.value.profile.name}-${each.value.interface.ipv6_egress_acl}"].id, null)
  acl_ipv6_egress_feature_id_variable                     = try("{{${each.value.interface.ipv6_egress_acl_variable}}}", null)
  tunnel_interface_enabled                                = try(each.value.interface.tunnel_interface != null, null)
  tunnel_per_tunnel_qos                                   = try(each.value.interface.tunnel_interface.per_tunnel_qos, null)
  tunnel_per_tunnel_qos_variable                          = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_variable}}}", null)
  tunnel_qos_mode                                         = try(each.value.interface.tunnel_interface.per_tunnel_qos_variable, null) != null ? null : try(each.value.interface.tunnel_interface.per_tunnel_qos_mode, try(each.value.interface.tunnel_interface.per_tunnel_qos, false) == true && try(each.value.interface.tunnel_interface.per_tunnel_qos_mode_variable, null) == null ? local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.dsl_ipoe_interfaces.tunnel_interface.per_tunnel_qos_mode : null)
  tunnel_qos_mode_variable                                = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_mode_variable}}}", null)
  tunnel_bandwidth_percent                                = try(each.value.interface.tunnel_interface.per_tunnel_qos_bandwidth_percent, null)
  tunnel_bandwidth_percent_variable                       = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_bandwidth_percent_variable}}}", null)
  tunnel_interface_color                                  = try(each.value.interface.tunnel_interface.color, null)
  tunnel_interface_color_variable                         = try("{{${each.value.interface.tunnel_interface.color_variable}}}", null)
  tunnel_interface_color_description                      = try(each.value.interface.tunnel_interface.color_description, null)
  tunnel_interface_color_description_variable             = try("{{${each.value.interface.tunnel_interface.color_description_variable}}}", null)
  tunnel_interface_color_restrict                         = try(each.value.interface.tunnel_interface.restrict, null)
  tunnel_interface_color_restrict_variable                = try("{{${each.value.interface.tunnel_interface.restrict_variable}}}", null)
  tunnel_interface_groups                                 = try(each.value.interface.tunnel_interface.groups, null)
  tunnel_interface_groups_variable                        = try("{{${each.value.interface.tunnel_interface.groups_variable}}}", null)
  tunnel_interface_exclude_controller_group_list          = try(each.value.interface.tunnel_interface.exclude_controller_groups, null)
  tunnel_interface_exclude_controller_group_list_variable = try("{{${each.value.interface.tunnel_interface.exclude_controller_groups_variable}}}", null)
  tunnel_interface_max_control_connections                = try(each.value.interface.tunnel_interface.max_control_connections, null)
  tunnel_interface_max_control_connections_variable       = try("{{${each.value.interface.tunnel_interface.max_control_connections_variable}}}", null)
  tunnel_interface_vmanage_connection_preference          = try(each.value.interface.tunnel_interface.vmanage_connection_preference, null)
  tunnel_interface_vmanage_connection_preference_variable = try("{{${each.value.interface.tunnel_interface.vmanage_connection_preference_variable}}}", null)
  tunnel_interface_tunnel_tcp_mss                         = try(each.value.interface.tunnel_interface.tcp_mss, null)
  tunnel_interface_tunnel_tcp_mss_variable                = try("{{${each.value.interface.tunnel_interface.tcp_mss_variable}}}", null)
  tunnel_interface_border                                 = try(each.value.interface.tunnel_interface.border, null)
  tunnel_interface_border_variable                        = try("{{${each.value.interface.tunnel_interface.border_variable}}}", null)
  tunnel_interface_port_hop                               = try(each.value.interface.tunnel_interface.port_hop, null)
  tunnel_interface_port_hop_variable                      = try("{{${each.value.interface.tunnel_interface.port_hop_variable}}}", null)
  tunnel_interface_full_port_hop                          = try(each.value.interface.tunnel_interface.full_port_hop, null)
  tunnel_interface_full_port_hop_variable                 = try("{{${each.value.interface.tunnel_interface.full_port_hop_variable}}}", null)
  tunnel_interface_low_bandwidth_link                     = try(each.value.interface.tunnel_interface.low_bandwidth_link, null)
  tunnel_interface_low_bandwidth_link_variable            = try("{{${each.value.interface.tunnel_interface.low_bandwidth_link_variable}}}", null)
  tunnel_interface_clear_dont_fragment                    = try(each.value.interface.tunnel_interface.clear_dont_fragment, null)
  tunnel_interface_clear_dont_fragment_variable           = try("{{${each.value.interface.tunnel_interface.clear_dont_fragment_variable}}}", null)
  tunnel_interface_network_broadcast                      = try(each.value.interface.tunnel_interface.network_broadcast, null)
  tunnel_interface_network_broadcast_variable             = try("{{${each.value.interface.tunnel_interface.network_broadcast_variable}}}", null)
  tunnel_interface_carrier                                = try(each.value.interface.tunnel_interface.carrier, null)
  tunnel_interface_carrier_variable                       = try("{{${each.value.interface.tunnel_interface.carrier_variable}}}", null)
  tunnel_interface_bind_loopback_tunnel                   = try(each.value.interface.tunnel_interface.bind_loopback_tunnel, null)
  tunnel_interface_bind_loopback_tunnel_variable          = try("{{${each.value.interface.tunnel_interface.bind_loopback_tunnel_variable}}}", null)
  tunnel_interface_nat_refresh_interval                   = try(each.value.interface.tunnel_interface.nat_refresh_interval, null)
  tunnel_interface_nat_refresh_interval_variable          = try("{{${each.value.interface.tunnel_interface.nat_refresh_interval_variable}}}", null)
  tunnel_interface_hello_interval                         = try(each.value.interface.tunnel_interface.hello_interval, null)
  tunnel_interface_hello_interval_variable                = try("{{${each.value.interface.tunnel_interface.hello_interval_variable}}}", null)
  tunnel_interface_hello_tolerance                        = try(each.value.interface.tunnel_interface.hello_tolerance, null)
  tunnel_interface_hello_tolerance_variable               = try("{{${each.value.interface.tunnel_interface.hello_tolerance_variable}}}", null)
  tunnel_interface_last_resort_circuit                    = try(each.value.interface.tunnel_interface.last_resort_circuit, null)
  tunnel_interface_last_resort_circuit_variable           = try("{{${each.value.interface.tunnel_interface.last_resort_circuit_variable}}}", null)
  tunnel_interface_vbond_as_stun_server                   = try(each.value.interface.tunnel_interface.vbond_as_stun_server, null)
  tunnel_interface_vbond_as_stun_server_variable          = try("{{${each.value.interface.tunnel_interface.vbond_as_stun_server_variable}}}", null)
  tunnel_interface_allow_all                              = try(each.value.interface.tunnel_interface.allow_service_all, null)
  tunnel_interface_allow_all_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_all_variable}}}", null)
  tunnel_interface_allow_bgp                              = try(each.value.interface.tunnel_interface.allow_service_bgp, null)
  tunnel_interface_allow_bgp_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_bgp_variable}}}", null)
  tunnel_interface_allow_dhcp                             = try(each.value.interface.tunnel_interface.allow_service_dhcp, null)
  tunnel_interface_allow_dhcp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_dhcp_variable}}}", null)
  tunnel_interface_allow_dns                              = try(each.value.interface.tunnel_interface.allow_service_dns, null)
  tunnel_interface_allow_dns_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_dns_variable}}}", null)
  tunnel_interface_allow_icmp                             = try(each.value.interface.tunnel_interface.allow_service_icmp, null)
  tunnel_interface_allow_icmp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_icmp_variable}}}", null)
  tunnel_interface_allow_netconf                          = try(each.value.interface.tunnel_interface.allow_service_netconf, null)
  tunnel_interface_allow_netconf_variable                 = try("{{${each.value.interface.tunnel_interface.allow_service_netconf_variable}}}", null)
  tunnel_interface_allow_ntp                              = try(each.value.interface.tunnel_interface.allow_service_ntp, null)
  tunnel_interface_allow_ntp_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_ntp_variable}}}", null)
  tunnel_interface_allow_ospf                             = try(each.value.interface.tunnel_interface.allow_service_ospf, null)
  tunnel_interface_allow_ospf_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_ospf_variable}}}", null)
  tunnel_interface_allow_snmp                             = try(each.value.interface.tunnel_interface.allow_service_snmp, null)
  tunnel_interface_allow_snmp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_snmp_variable}}}", null)
  tunnel_interface_allow_ssh                              = try(each.value.interface.tunnel_interface.allow_service_ssh, null)
  tunnel_interface_allow_ssh_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_ssh_variable}}}", null)
  tunnel_interface_allow_stun                             = try(each.value.interface.tunnel_interface.allow_service_stun, null)
  tunnel_interface_allow_stun_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_stun_variable}}}", null)
  tunnel_interface_ipsec_encapsulation                    = try(each.value.interface.tunnel_interface == null, true) ? null : try(each.value.interface.tunnel_interface.ipsec_encapsulation, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.dsl_ipoe_interfaces.tunnel_interface.ipsec_encapsulation)
  tunnel_interface_gre_encapsulation                      = try(each.value.interface.tunnel_interface.gre_encapsulation, null)
  tunnel_interface_ipsec_preference                       = try(each.value.interface.tunnel_interface.ipsec_preference, null)
  tunnel_interface_ipsec_preference_variable              = try("{{${each.value.interface.tunnel_interface.ipsec_preference_variable}}}", null)
  tunnel_interface_gre_preference                         = try(each.value.interface.tunnel_interface.gre_preference, null)
  tunnel_interface_gre_preference_variable                = try("{{${each.value.interface.tunnel_interface.gre_preference_variable}}}", null)
  tunnel_interface_ipsec_weight                           = try(each.value.interface.tunnel_interface.ipsec_weight, null)
  tunnel_interface_ipsec_weight_variable                  = try("{{${each.value.interface.tunnel_interface.ipsec_weight_variable}}}", null)
  tunnel_interface_gre_weight                             = try(each.value.interface.tunnel_interface.gre_weight, null)
  tunnel_interface_gre_weight_variable                    = try("{{${each.value.interface.tunnel_interface.gre_weight_variable}}}", null)
  multi_region_fabric_enable_core_region                  = try(each.value.interface.tunnel_interface.mrf_enable_core_region, null)
  multi_region_fabric_core_region                         = try(each.value.interface.tunnel_interface.mrf_core_region_type, null)
  multi_region_fabric_enable_secondary_region             = try(each.value.interface.tunnel_interface.mrf_enable_secondary_region, null)
  multi_region_fabric_secondary_region                    = try(each.value.interface.tunnel_interface.mrf_secondary_region_type, null)
}

resource "sdwan_transport_wan_vpn_interface_ethernet_feature" "transport_wan_vpn_interface_ethernet_member_link_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ethernet_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          } if try(interface.port_channel_member_interface, false) == true
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}" => interface_item
  }
  name                           = each.value.interface.name
  description                    = try(each.value.interface.description, null)
  feature_profile_id             = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id   = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  autonegotiate                  = try(each.value.interface.autonegotiate, null)
  autonegotiate_variable         = try("{{${each.value.interface.autonegotiate_variable}}}", null)
  duplex                         = try(each.value.interface.duplex, null)
  duplex_variable                = try("{{${each.value.interface.duplex_variable}}}", null)
  interface_description          = try(each.value.interface.interface_description, null)
  interface_description_variable = try("{{${each.value.interface.interface_description_variable}}}", null)
  interface_name                 = try(each.value.interface.interface_name, null)
  interface_name_variable        = try("{{${each.value.interface.interface_name_variable}}}", null)
  load_interval                  = try(each.value.interface.load_interval, null)
  load_interval_variable         = try("{{${each.value.interface.load_interval_variable}}}", null)
  media_type                     = try(each.value.interface.media_type, null)
  media_type_variable            = try("{{${each.value.interface.media_type_variable}}}", null)
  port_channel_interface         = try(each.value.interface.port_channel_interface, null)
  port_channel_member_interface  = true
  shutdown                       = try(each.value.interface.shutdown, null)
  shutdown_variable              = try("{{${each.value.interface.shutdown_variable}}}", null)
  speed                          = try(each.value.interface.speed, null)
  speed_variable                 = try("{{${each.value.interface.speed_variable}}}", null)
}

resource "sdwan_transport_wan_vpn_interface_ethernet_feature" "transport_wan_vpn_interface_ethernet_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ethernet_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          } if try(interface.port_channel_member_interface, false) == false
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}" => interface_item
  }
  name                         = each.value.interface.name
  description                  = try(each.value.interface.description, null)
  feature_profile_id           = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  acl_ipv4_egress_feature_id   = try(sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${each.value.profile.name}-${each.value.interface.ipv4_egress_acl}"].id, null)
  acl_ipv4_ingress_feature_id  = try(sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature["${each.value.profile.name}-${each.value.interface.ipv4_ingress_acl}"].id, null)
  acl_ipv6_egress_feature_id   = try(sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${each.value.profile.name}-${each.value.interface.ipv6_egress_acl}"].id, null)
  acl_ipv6_ingress_feature_id  = try(sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature["${each.value.profile.name}-${each.value.interface.ipv6_ingress_acl}"].id, null)
  arp_timeout                  = try(each.value.interface.arp_timeout, null)
  arp_timeout_variable         = try("{{${each.value.interface.arp_timeout_variable}}}", null)
  arps = try(length(each.value.interface.arp_entries) == 0, true) ? null : [for arp in each.value.interface.arp_entries : {
    ip_address           = try(arp.ip_address, null)
    ip_address_variable  = try("{{${arp.ip_address_variable}}}", null)
    mac_address          = try(arp.mac_address, null)
    mac_address_variable = try("{{${arp.mac_address_variable}}}", null)
  }]
  auto_detect_bandwidth                = try(each.value.interface.auto_detect_bandwidth, null)
  auto_detect_bandwidth_variable       = try("{{${each.value.interface.auto_detect_bandwidth_variable}}}", null)
  autonegotiate                        = try(each.value.interface.autonegotiate, null)
  autonegotiate_variable               = try("{{${each.value.interface.autonegotiate_variable}}}", null)
  bandwidth_downstream                 = try(each.value.interface.bandwidth_downstream, null)
  bandwidth_downstream_variable        = try("{{${each.value.interface.bandwidth_downstream_variable}}}", null)
  bandwidth_upstream                   = try(each.value.interface.bandwidth_upstream, null)
  bandwidth_upstream_variable          = try("{{${each.value.interface.bandwidth_upstream_variable}}}", null)
  block_non_source_ip                  = try(each.value.interface.block_non_source_ip, null)
  block_non_source_ip_variable         = try("{{${each.value.interface.block_non_source_ip_variable}}}", null)
  duplex                               = try(each.value.interface.duplex, null)
  duplex_variable                      = try("{{${each.value.interface.duplex_variable}}}", null)
  enable_dhcpv6                        = try(each.value.interface.ipv6_address_type, null) == "dynamic" ? true : null
  enable_enforced_propagation          = try(each.value.interface.trustsec.enable_enforced_propagation, null)
  enable_ha_interlink_interface        = try(each.value.interface.enable_ha_interlink_interface, null)
  enable_sgt_propagation               = try(each.value.interface.trustsec.enable_sgt_propagation, null)
  enforced_security_group_tag          = try(each.value.interface.trustsec.enforced_security_group_tag, null)
  enforced_security_group_tag_variable = try("{{${each.value.interface.trustsec.enforced_security_group_tag_variable}}}", null)
  gre_tunnel_source_ip                 = try(each.value.interface.gre_tloc_extension_source_ip, null)
  gre_tunnel_source_ip_variable        = try("{{${each.value.interface.gre_tloc_extension_source_ip_variable}}}", null)
  icmp_redirect_disable                = try(each.value.interface.icmp_redirect_disable, null)
  icmp_redirect_disable_variable       = try("{{${each.value.interface.icmp_redirect_disable_variable}}}", null)
  interface_description                = try(each.value.interface.interface_description, null)
  interface_description_variable       = try("{{${each.value.interface.interface_description_variable}}}", null)
  interface_mtu                        = try(each.value.interface.interface_mtu, null)
  interface_mtu_variable               = try("{{${each.value.interface.interface_mtu_variable}}}", null)
  interface_name                       = try(each.value.interface.interface_name, null)
  interface_name_variable              = try("{{${each.value.interface.interface_name_variable}}}", null)
  ip_directed_broadcast                = try(each.value.interface.ip_directed_broadcast, null)
  ip_directed_broadcast_variable       = try("{{${each.value.interface.ip_directed_broadcast_variable}}}", null)
  ip_mtu                               = try(each.value.interface.ip_mtu, null)
  ip_mtu_variable                      = try("{{${each.value.interface.ip_mtu_variable}}}", null)
  iperf_server                         = try(each.value.interface.iperf_server, null)
  iperf_server_variable                = try("{{${each.value.interface.iperf_server_variable}}}", null)
  ipv4_address                         = try(each.value.interface.ipv4_address, null)
  ipv4_address_variable                = try("{{${each.value.interface.ipv4_address_variable}}}", null)
  ipv4_address_type                    = try(each.value.interface.ipv4_address_type, null)
  ipv4_address_type_variable           = try("{{${each.value.interface.ipv4_address_type_variable}}}", null)
  ipv4_dhcp_distance                   = try(each.value.interface.ipv4_dhcp_distance, null)
  ipv4_dhcp_distance_variable          = try("{{${each.value.interface.ipv4_dhcp_distance_variable}}}", null)
  ipv4_dhcp_helper                     = try(each.value.interface.ipv4_dhcp_helpers, null)
  ipv4_dhcp_helper_variable            = try("{{${each.value.interface.ipv4_dhcp_helpers_variable}}}", null)
  ipv4_secondary_addresses = try(length(each.value.interface.ipv4_secondary_addresses) == 0, true) ? null : [for a in each.value.interface.ipv4_secondary_addresses : {
    address              = try(a.address, null)
    address_variable     = try("{{${a.address_variable}}}", null)
    subnet_mask          = try(a.subnet_mask, null)
    subnet_mask_variable = try("{{${a.subnet_mask_variable}}}", null)
  }]
  ipv4_subnet_mask           = try(each.value.interface.ipv4_subnet_mask, null)
  ipv4_subnet_mask_variable  = try("{{${each.value.interface.ipv4_subnet_mask_variable}}}", null)
  ipv6_address               = try(each.value.interface.ipv6_address, null)
  ipv6_address_variable      = try("{{${each.value.interface.ipv6_address_variable}}}", null)
  ipv6_address_type          = try(each.value.interface.ipv6_address_type, null)
  ipv6_address_type_variable = try("{{${each.value.interface.ipv6_address_type_variable}}}", null)
  ipv6_dhcp_secondary_address = try(length(each.value.interface.ipv6_dynamic_secondary_addresses) > 0, false) ? [for a in each.value.interface.ipv6_dynamic_secondary_addresses : {
    address          = try(a.address, null)
    address_variable = try("{{${a.address_variable}}}", null)
  }] : null
  ipv6_secondary_addresses = try(length(each.value.interface.ipv6_static_secondary_addresses) > 0, false) ? [for a in each.value.interface.ipv6_static_secondary_addresses : {
    address          = try(a.address, null)
    address_variable = try("{{${a.address_variable}}}", null)
  }] : null
  load_interval               = try(each.value.interface.load_interval, null)
  load_interval_variable      = try("{{${each.value.interface.load_interval_variable}}}", null)
  mac_address                 = try(each.value.interface.mac_address, null)
  mac_address_variable        = try("{{${each.value.interface.mac_address_variable}}}", null)
  media_type                  = try(each.value.interface.media_type, null)
  media_type_variable         = try("{{${each.value.interface.media_type_variable}}}", null)
  mrf_core_region_type        = try(each.value.interface.tunnel_interface.mrf_core_region_type, null)
  mrf_enable_core_region      = try(each.value.interface.tunnel_interface.mrf_enable_core_region, null)
  mrf_enable_secondary_region = try(each.value.interface.tunnel_interface.mrf_enable_secondary_region, null)
  mrf_secondary_region_type   = try(each.value.interface.tunnel_interface.mrf_secondary_region_type, null)
  nat64                       = try(each.value.interface.ipv6_nat_type == "nat64", null)
  nat66                       = try(each.value.interface.ipv6_nat_type == "nat66", null)
  nat_ipv4                    = try(each.value.interface.ipv4_nat, null)
  nat_ipv4_loopbacks = try(length(each.value.interface.ipv4_nat_loopbacks) == 0, true) ? null : [for loopback in each.value.interface.ipv4_nat_loopbacks : {
    loopback_interface          = try(loopback.loopback_interface, null)
    loopback_interface_variable = try("{{${loopback.loopback_interface_variable}}}", null)
  }]
  nat_ipv4_pools = try(length(each.value.interface.ipv4_nat_pools) == 0, true) ? null : [for nat_pool in each.value.interface.ipv4_nat_pools : {
    enable_dual_router_ha_mapping = try(nat_pool.enable_dual_router_ha_mapping, null)
    name                          = try(tonumber(nat_pool.id), null)
    name_variable                 = try("{{${nat_pool.id_variable}}}", null)
    overload                      = try(nat_pool.overload, null)
    overload_variable             = try("{{${nat_pool.overload_variable}}}", null)
    prefix_length                 = try(nat_pool.prefix_length, null)
    prefix_length_variable        = try("{{${nat_pool.prefix_length_variable}}}", null)
    range_end                     = try(nat_pool.range_end, null)
    range_end_variable            = try("{{${nat_pool.range_end_variable}}}", null)
    range_start                   = try(nat_pool.range_start, null)
    range_start_variable          = try("{{${nat_pool.range_start_variable}}}", null)
  }]
  nat_ipv4_variable            = try("{{${each.value.interface.ipv4_nat_variable}}}", null)
  nat_ipv6                     = try(each.value.interface.ipv6_nat, null)
  nat_ipv6_variable            = try("{{${each.value.interface.ipv6_nat_variable}}}", null)
  nat_loopback                 = try(each.value.interface.ipv4_nat_loopback_interface, null)
  nat_loopback_variable        = try("{{${each.value.interface.ipv4_nat_loopback_interface_variable}}}", null)
  nat_match_interface          = try(each.value.interface.ipv4_nat_match_interface, null)
  nat_match_interface_variable = try("{{${each.value.interface.ipv4_nat_match_interface_variable}}}", null)
  nat_overload                 = try(each.value.interface.ipv4_nat_pool_overload, null)
  nat_overload_variable        = try("{{${each.value.interface.ipv4_nat_pool_overload_variable}}}", null)
  nat_prefix_length            = try(each.value.interface.ipv4_nat_pool_prefix_length, null)
  nat_prefix_length_variable   = try("{{${each.value.interface.ipv4_nat_pool_prefix_length_variable}}}", null)
  nat_range_end                = try(each.value.interface.ipv4_nat_pool_range_end, null)
  nat_range_end_variable       = try("{{${each.value.interface.ipv4_nat_pool_range_end_variable}}}", null)
  nat_range_start              = try(each.value.interface.ipv4_nat_pool_range_start, null)
  nat_range_start_variable     = try("{{${each.value.interface.ipv4_nat_pool_range_start_variable}}}", null)
  nat_tcp_timeout              = try(each.value.interface.ipv4_nat_tcp_timeout, null)
  nat_tcp_timeout_variable     = try("{{${each.value.interface.ipv4_nat_tcp_timeout_variable}}}", null)
  nat_udp_timeout              = try(each.value.interface.ipv4_nat_udp_timeout, null)
  nat_udp_timeout_variable     = try("{{${each.value.interface.ipv4_nat_udp_timeout_variable}}}", null)
  nat_type                     = try(each.value.interface.ipv4_nat_type, null)
  new_static_nats = try(length(each.value.interface.ipv4_nat_static_entries) == 0, true) ? null : [for nat in each.value.interface.ipv4_nat_static_entries : {
    direction                     = try(nat.direction, null)
    enable_dual_router_ha_mapping = try(nat.enable_dual_router_ha_mapping, null)
    source_ip                     = try(nat.source_ip, null)
    source_ip_variable            = try("{{${nat.source_ip_variable}}}", null)
    source_vpn                    = try(nat.source_vpn_id, null)
    source_vpn_variable           = try("{{${nat.source_vpn_id_variable}}}", null)
    translated_ip                 = try(nat.translate_ip, null)
    translated_ip_variable        = try("{{${nat.translate_ip_variable}}}", null)
  }]
  per_tunnel_qos                             = try(each.value.interface.tunnel_interface.per_tunnel_qos, null)
  per_tunnel_qos_variable                    = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_variable}}}", null)
  port_channel_interface                     = try(each.value.interface.port_channel_interface, null)
  port_channel_lacp_fast_switchover          = try(each.value.interface.port_channel_lacp_fast_switchover, null)
  port_channel_lacp_fast_switchover_variable = try("{{${each.value.interface.port_channel_lacp_fast_switchover_variable}}}", null)
  port_channel_lacp_load_balance             = try(each.value.interface.port_channel_mode, null) == "lacp" ? try(each.value.interface.port_channel_load_balance, null) : null
  port_channel_lacp_load_balance_variable    = try(each.value.interface.port_channel_mode, null) == "lacp" ? try("{{${each.value.interface.port_channel_load_balance_variable}}}", null) : null
  port_channel_lacp_max_bundle               = try(each.value.interface.port_channel_lacp_max_bundle, null)
  port_channel_lacp_max_bundle_variable      = try("{{${each.value.interface.port_channel_lacp_max_bundle_variable}}}", null)
  port_channel_lacp_member_links = try(each.value.interface.port_channel_mode, null) == "lacp" && try(length(each.value.interface.port_channel_member_links) == 0, true) == false ? [for member_link in each.value.interface.port_channel_member_links : {
    interface_id                = try(sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_member_link_feature["${each.value.profile.name}-wan_vpn-${member_link.interface_feature_name}"].id, null)
    lacp_mode                   = try(member_link.lacp_mode, null)
    lacp_mode_variable          = try("{{${member_link.lacp_mode_variable}}}", null)
    lacp_port_priority          = try(member_link.lacp_port_priority, null)
    lacp_port_priority_variable = try("{{${member_link.lacp_port_priority_variable}}}", null)
    lacp_rate                   = try(member_link.lacp_rate, null)
    lacp_rate_variable          = try("{{${member_link.lacp_rate_variable}}}", null)
  }] : null
  port_channel_lacp_min_bundle              = try(each.value.interface.port_channel_lacp_min_bundle, null)
  port_channel_lacp_min_bundle_variable     = try("{{${each.value.interface.port_channel_lacp_min_bundle_variable}}}", null)
  port_channel_lacp_qos_aggregate           = try(each.value.interface.port_channel_mode, null) == "lacp" ? try(each.value.interface.port_channel_qos_aggregate, null) : null
  port_channel_lacp_qos_aggregate_variable  = try(each.value.interface.port_channel_mode, null) == "lacp" ? try("{{${each.value.interface.port_channel_qos_aggregate_variable}}}", null) : null
  port_channel_member_interface             = null
  port_channel_mode                         = try(each.value.interface.port_channel_mode, null)
  port_channel_static_load_balance          = try(each.value.interface.port_channel_mode, null) == "static" ? try(each.value.interface.port_channel_load_balance, null) : null
  port_channel_static_load_balance_variable = try(each.value.interface.port_channel_mode, null) == "static" ? try("{{${each.value.interface.port_channel_load_balance_variable}}}", null) : null
  port_channel_static_member_links = try(each.value.interface.port_channel_mode, null) == "static" && try(length(each.value.interface.port_channel_member_links) == 0, true) == false ? [for member_link in each.value.interface.port_channel_member_links : {
    interface_id = try(sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_member_link_feature["${each.value.profile.name}-wan_vpn-${member_link.interface_feature_name}"].id, null)
  }] : null
  port_channel_static_qos_aggregate          = try(each.value.interface.port_channel_mode, null) == "static" ? try(each.value.interface.port_channel_qos_aggregate, null) : null
  port_channel_static_qos_aggregate_variable = try(each.value.interface.port_channel_mode, null) == "static" ? try("{{${each.value.interface.port_channel_qos_aggregate_variable}}}", null) : null
  port_channel_subinterface                  = try(each.value.interface.port_channel_subinterface, null)
  propagate                                  = try(each.value.interface.trustsec.propagate, null)
  qos_adaptive                               = try(each.value.interface.adaptive_qos, false)
  qos_adaptive_bandwidth_downstream          = try(each.value.interface.adaptive_qos_shaping_rate_downstream != null, null)
  qos_adaptive_bandwidth_upstream            = try(each.value.interface.adaptive_qos_shaping_rate_upstream != null, null)
  qos_adaptive_default_downstream            = try(each.value.interface.adaptive_qos_shaping_rate_downstream.default, null)
  qos_adaptive_default_downstream_variable   = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.default_variable}}}", null)
  qos_adaptive_default_upstream              = try(each.value.interface.adaptive_qos_shaping_rate_upstream.default, null)
  qos_adaptive_default_upstream_variable     = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.default_variable}}}", null)
  qos_adaptive_max_downstream                = try(each.value.interface.adaptive_qos_shaping_rate_downstream.maximum, null)
  qos_adaptive_max_downstream_variable       = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.maximum_variable}}}", null)
  qos_adaptive_max_upstream                  = try(each.value.interface.adaptive_qos_shaping_rate_upstream.maximum, null)
  qos_adaptive_max_upstream_variable         = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.maximum_variable}}}", null)
  qos_adaptive_min_downstream                = try(each.value.interface.adaptive_qos_shaping_rate_downstream.minimum, null)
  qos_adaptive_min_downstream_variable       = try("{{${each.value.interface.adaptive_qos_shaping_rate_downstream.minimum_variable}}}", null)
  qos_adaptive_min_upstream                  = try(each.value.interface.adaptive_qos_shaping_rate_upstream.minimum, null)
  qos_adaptive_min_upstream_variable         = try("{{${each.value.interface.adaptive_qos_shaping_rate_upstream.minimum_variable}}}", null)
  qos_adaptive_period                        = try(each.value.interface.adaptive_qos_period, null)
  qos_adaptive_period_variable               = try("{{${each.value.interface.adaptive_qos_period_variable}}}", null)
  qos_shaping_rate                           = try(each.value.interface.shaping_rate, null)
  qos_shaping_rate_variable                  = try("{{${each.value.interface.shaping_rate_variable}}}", null)
  security_group_tag                         = try(each.value.interface.trustsec.security_group_tag, null)
  security_group_tag_variable                = try("{{${each.value.interface.trustsec.security_group_tag_variable}}}", null)
  service_provider                           = try(each.value.interface.service_provider, null)
  service_provider_variable                  = try("{{${each.value.interface.service_provider_variable}}}", null)
  shutdown                                   = try(each.value.interface.shutdown, null)
  shutdown_variable                          = try("{{${each.value.interface.shutdown_variable}}}", null)
  speed                                      = try(each.value.interface.speed, null)
  speed_variable                             = try("{{${each.value.interface.speed_variable}}}", null)
  static_nat66 = try(length(each.value.interface.ipv6_nat66_static_entries) == 0, true) ? null : [for nat in each.value.interface.ipv6_nat66_static_entries : {
    egress_interface                  = try(nat.egress_interface, null)
    egress_interface_variable         = try("{{${nat.egress_interface_variable}}}", null)
    source_prefix                     = try(nat.source_prefix, null)
    source_prefix_variable            = try("{{${nat.source_prefix_variable}}}", null)
    source_vpn_id                     = try(nat.source_vpn_id, null)
    source_vpn_id_variable            = try("{{${nat.source_vpn_id_variable}}}", null)
    translated_source_prefix          = try(nat.translate_prefix, null)
    translated_source_prefix_variable = try("{{${nat.translate_prefix_variable}}}", null)
  }]
  static_port_forwards = try(length(each.value.interface.ipv4_nat_port_forwarding_rules) == 0, true) ? null : [for pf_rule in each.value.interface.ipv4_nat_port_forwarding_rules : {
    direction                     = try(pf_rule.direction, null)
    enable_dual_router_ha_mapping = try(pf_rule.enable_dual_router_ha_mapping, null)
    protocol                      = try(pf_rule.protocol, null)
    protocol_variable             = try("{{${pf_rule.protocol_variable}}}", null)
    source_ip                     = try(pf_rule.source_ip, null)
    source_ip_variable            = try("{{${pf_rule.source_ip_variable}}}", null)
    source_port                   = try(pf_rule.source_port, null)
    source_port_variable          = try("{{${pf_rule.source_port_variable}}}", null)
    source_vpn                    = try(pf_rule.source_vpn, null)
    source_vpn_variable           = try("{{${pf_rule.source_vpn_variable}}}", null)
    translated_ip                 = try(pf_rule.translated_ip, null)
    translated_ip_variable        = try("{{${pf_rule.translated_ip_variable}}}", null)
    translated_port               = try(pf_rule.translated_port, null)
    translated_port_variable      = try("{{${pf_rule.translated_port_variable}}}", null)
  }]
  tcp_mss                           = try(each.value.interface.tcp_mss, null)
  tcp_mss_variable                  = try("{{${each.value.interface.tcp_mss_variable}}}", null)
  tloc_extension                    = try(each.value.interface.tloc_extension, null)
  tloc_extension_variable           = try("{{${each.value.interface.tloc_extension_variable}}}", null)
  trusted                           = try(each.value.interface.trustsec.trusted, null)
  tunnel_bandwidth_percent          = try(each.value.interface.tunnel_interface.per_tunnel_qos_bandwidth_percent, null)
  tunnel_bandwidth_percent_variable = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_bandwidth_percent_variable}}}", null)
  tunnel_interface                  = try(each.value.interface.tunnel_interface != null, null)
  tunnel_interface_encapsulations = try(each.value.interface.tunnel_interface == null, true) ? null : flatten([
    try(each.value.interface.tunnel_interface.ipsec_encapsulation, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ethernet_interfaces.tunnel_interface.ipsec_encapsulation) ? [{
      encapsulation       = "ipsec"
      preference          = try(each.value.interface.tunnel_interface.ipsec_preference, null)
      preference_variable = try("{{${each.value.interface.tunnel_interface.ipsec_preference_variable}}}", null)
      weight              = try(each.value.interface.tunnel_interface.ipsec_weight, null)
      weight_variable     = try("{{${each.value.interface.tunnel_interface.ipsec_weight_variable}}}", null)
    }] : [],
    try(each.value.interface.tunnel_interface.gre_encapsulation, false) ? [{
      encapsulation       = "gre"
      preference          = try(each.value.interface.tunnel_interface.gre_preference, null)
      preference_variable = try("{{${each.value.interface.tunnel_interface.gre_preference_variable}}}", null)
      weight              = try(each.value.interface.tunnel_interface.gre_weight, null)
      weight_variable     = try("{{${each.value.interface.tunnel_interface.gre_weight_variable}}}", null)
    }] : []
  ])
  tunnel_interface_allow_all                              = try(each.value.interface.tunnel_interface.allow_service_all, null)
  tunnel_interface_allow_all_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_all_variable}}}", null)
  tunnel_interface_allow_bfd                              = try(each.value.interface.tunnel_interface.allow_service_bfd, null)
  tunnel_interface_allow_bfd_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_bfd_variable}}}", null)
  tunnel_interface_allow_bgp                              = try(each.value.interface.tunnel_interface.allow_service_bgp, null)
  tunnel_interface_allow_bgp_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_bgp_variable}}}", null)
  tunnel_interface_allow_dhcp                             = try(each.value.interface.tunnel_interface.allow_service_dhcp, null)
  tunnel_interface_allow_dhcp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_dhcp_variable}}}", null)
  tunnel_interface_allow_dns                              = try(each.value.interface.tunnel_interface.allow_service_dns, null)
  tunnel_interface_allow_dns_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_dns_variable}}}", null)
  tunnel_interface_allow_fragmentation                    = try(each.value.interface.tunnel_interface.allow_fragmentation, null)
  tunnel_interface_allow_fragmentation_variable           = try("{{${each.value.interface.tunnel_interface.allow_fragmentation_variable}}}", null)
  tunnel_interface_allow_https                            = try(each.value.interface.tunnel_interface.allow_service_https, null)
  tunnel_interface_allow_https_variable                   = try("{{${each.value.interface.tunnel_interface.allow_service_https_variable}}}", null)
  tunnel_interface_allow_icmp                             = try(each.value.interface.tunnel_interface.allow_service_icmp, null)
  tunnel_interface_allow_icmp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_icmp_variable}}}", null)
  tunnel_interface_allow_netconf                          = try(each.value.interface.tunnel_interface.allow_service_netconf, null)
  tunnel_interface_allow_netconf_variable                 = try("{{${each.value.interface.tunnel_interface.allow_service_netconf_variable}}}", null)
  tunnel_interface_allow_ntp                              = try(each.value.interface.tunnel_interface.allow_service_ntp, null)
  tunnel_interface_allow_ntp_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_ntp_variable}}}", null)
  tunnel_interface_allow_ospf                             = try(each.value.interface.tunnel_interface.allow_service_ospf, null)
  tunnel_interface_allow_ospf_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_ospf_variable}}}", null)
  tunnel_interface_allow_snmp                             = try(each.value.interface.tunnel_interface.allow_service_snmp, null)
  tunnel_interface_allow_snmp_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_snmp_variable}}}", null)
  tunnel_interface_allow_ssh                              = try(each.value.interface.tunnel_interface.allow_service_ssh, null)
  tunnel_interface_allow_ssh_variable                     = try("{{${each.value.interface.tunnel_interface.allow_service_ssh_variable}}}", null)
  tunnel_interface_allow_stun                             = try(each.value.interface.tunnel_interface.allow_service_stun, null)
  tunnel_interface_allow_stun_variable                    = try("{{${each.value.interface.tunnel_interface.allow_service_stun_variable}}}", null)
  tunnel_interface_bind_loopback_tunnel                   = try(each.value.interface.tunnel_interface.bind_loopback_tunnel, null)
  tunnel_interface_bind_loopback_tunnel_variable          = try("{{${each.value.interface.tunnel_interface.bind_loopback_tunnel_variable}}}", null)
  tunnel_interface_border                                 = try(each.value.interface.tunnel_interface.border, null)
  tunnel_interface_border_variable                        = try("{{${each.value.interface.tunnel_interface.border_variable}}}", null)
  tunnel_interface_carrier                                = try(each.value.interface.tunnel_interface.carrier, null)
  tunnel_interface_carrier_variable                       = try("{{${each.value.interface.tunnel_interface.carrier_variable}}}", null)
  tunnel_interface_clear_dont_fragment                    = try(each.value.interface.tunnel_interface.clear_dont_fragment, null)
  tunnel_interface_clear_dont_fragment_variable           = try("{{${each.value.interface.tunnel_interface.clear_dont_fragment_variable}}}", null)
  tunnel_interface_color                                  = try(each.value.interface.tunnel_interface.color, null)
  tunnel_interface_color_description                      = try(each.value.interface.tunnel_interface.color_description, null)
  tunnel_interface_color_description_variable             = try("{{${each.value.interface.tunnel_interface.color_description_variable}}}", null)
  tunnel_interface_color_restrict                         = try(each.value.interface.tunnel_interface.restrict, null)
  tunnel_interface_color_restrict_variable                = try("{{${each.value.interface.tunnel_interface.restrict_variable}}}", null)
  tunnel_interface_color_variable                         = try("{{${each.value.interface.tunnel_interface.color_variable}}}", null)
  tunnel_interface_cts_sgt_propagation                    = try(each.value.interface.tunnel_interface.cts_sgt_propagation, null)
  tunnel_interface_cts_sgt_propagation_variable           = try("{{${each.value.interface.tunnel_interface.cts_sgt_propagation_variable}}}", null)
  tunnel_interface_exclude_controller_group_list          = try(each.value.interface.tunnel_interface.exclude_controller_groups, null)
  tunnel_interface_exclude_controller_group_list_variable = try("{{${each.value.interface.tunnel_interface.exclude_controller_groups_variable}}}", null)
  tunnel_interface_full_port_hop                          = try(each.value.interface.tunnel_interface.full_port_hop, null)
  tunnel_interface_full_port_hop_variable                 = try("{{${each.value.interface.tunnel_interface.full_port_hop_variable}}}", null)
  tunnel_interface_gre_tunnel_destination_ip              = try(each.value.interface.tunnel_interface.gre_tunnel_destination_ip, null)
  tunnel_interface_gre_tunnel_destination_ip_variable     = try("{{${each.value.interface.tunnel_interface.gre_tunnel_destination_ip_variable}}}", null)
  tunnel_interface_groups                                 = try(each.value.interface.tunnel_interface.group, null)
  tunnel_interface_groups_variable                        = try("{{${each.value.interface.tunnel_interface.group_variable}}}", null)
  tunnel_interface_hello_interval                         = try(each.value.interface.tunnel_interface.hello_interval, null)
  tunnel_interface_hello_interval_variable                = try("{{${each.value.interface.tunnel_interface.hello_interval_variable}}}", null)
  tunnel_interface_hello_tolerance                        = try(each.value.interface.tunnel_interface.hello_tolerance, null)
  tunnel_interface_hello_tolerance_variable               = try("{{${each.value.interface.tunnel_interface.hello_tolerance_variable}}}", null)
  tunnel_interface_last_resort_circuit                    = try(each.value.interface.tunnel_interface.last_resort_circuit, null)
  tunnel_interface_last_resort_circuit_variable           = try("{{${each.value.interface.tunnel_interface.last_resort_circuit_variable}}}", null)
  tunnel_interface_low_bandwidth_link                     = try(each.value.interface.tunnel_interface.low_bandwidth_link, null)
  tunnel_interface_low_bandwidth_link_variable            = try("{{${each.value.interface.tunnel_interface.low_bandwidth_link_variable}}}", null)
  tunnel_interface_max_control_connections                = try(each.value.interface.tunnel_interface.max_control_connections, null)
  tunnel_interface_max_control_connections_variable       = try("{{${each.value.interface.tunnel_interface.max_control_connections_variable}}}", null)
  tunnel_interface_nat_refresh_interval                   = try(each.value.interface.tunnel_interface.nat_refresh_interval, null)
  tunnel_interface_nat_refresh_interval_variable          = try("{{${each.value.interface.tunnel_interface.nat_refresh_interval_variable}}}", null)
  tunnel_interface_network_broadcast                      = try(each.value.interface.tunnel_interface.network_broadcast, null)
  tunnel_interface_network_broadcast_variable             = try("{{${each.value.interface.tunnel_interface.network_broadcast_variable}}}", null)
  tunnel_interface_port_hop                               = try(each.value.interface.tunnel_interface.port_hop, null)
  tunnel_interface_port_hop_variable                      = try("{{${each.value.interface.tunnel_interface.port_hop_variable}}}", null)
  tunnel_interface_set_sdwan_tunnel_mtu_to_max            = try(each.value.interface.tunnel_interface.set_sdwan_tunnel_mtu_to_max, null)
  tunnel_interface_set_sdwan_tunnel_mtu_to_max_variable   = try("{{${each.value.interface.tunnel_interface.set_sdwan_tunnel_mtu_to_max_variable}}}", null)
  tunnel_interface_tunnel_tcp_mss                         = try(each.value.interface.tunnel_interface.tcp_mss, null)
  tunnel_interface_tunnel_tcp_mss_variable                = try("{{${each.value.interface.tunnel_interface.tcp_mss_variable}}}", null)
  tunnel_interface_vbond_as_stun_server                   = try(each.value.interface.tunnel_interface.vbond_as_stun_server, null)
  tunnel_interface_vbond_as_stun_server_variable          = try("{{${each.value.interface.tunnel_interface.vbond_as_stun_server_variable}}}", null)
  tunnel_interface_vmanage_connection_preference          = try(each.value.interface.tunnel_interface.vmanage_connection_preference, null)
  tunnel_interface_vmanage_connection_preference_variable = try("{{${each.value.interface.tunnel_interface.vmanage_connection_preference_variable}}}", null)
  tunnel_qos_mode                                         = try(each.value.interface.tunnel_interface.per_tunnel_qos_mode, null)
  tunnel_qos_mode_variable                                = try("{{${each.value.interface.tunnel_interface.per_tunnel_qos_mode_variable}}}", null)
  xconnect                                                = try(each.value.interface.gre_tloc_extension_xconnect, null)
  xconnect_variable                                       = try("{{${each.value.interface.gre_tloc_extension_xconnect_variable}}}", null)
}

resource "sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature" "transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ethernet_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-tracker" => interface_item
    if try(interface_item.interface.ipv4_tracker, null) != null
  }
  feature_profile_id                              = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                    = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_ethernet_feature_id = sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_tracker_feature_id                    = sdwan_transport_tracker_feature.transport_tracker_feature["${each.value.profile.name}-${each.value.interface.ipv4_tracker}"].id
}

resource "sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature" "transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ethernet_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-trackergroup" => interface_item
    if try(interface_item.interface.ipv4_tracker_group, null) != null
  }
  feature_profile_id                              = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                    = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_ethernet_feature_id = sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_tracker_group_feature_id              = sdwan_transport_tracker_group_feature.transport_tracker_group_feature["${each.value.profile.name}-${each.value.interface.ipv4_tracker_group}"].id
}

resource "sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature" "transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ethernet_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-ipv6_tracker" => interface_item
    if try(interface_item.interface.ipv6_tracker, null) != null
  }
  feature_profile_id                              = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                    = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_ethernet_feature_id = sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_ipv6_tracker_feature_id               = sdwan_transport_ipv6_tracker_feature.transport_ipv6_tracker_feature["${each.value.profile.name}-${each.value.interface.ipv6_tracker}"].id
}

resource "sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature" "transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ethernet_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-ipv6_trackergroup" => interface_item
    if try(interface_item.interface.ipv6_tracker_group, null) != null
  }
  feature_profile_id                              = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                    = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_ethernet_feature_id = sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_ipv6_tracker_group_feature_id         = sdwan_transport_ipv6_tracker_group_feature.transport_ipv6_tracker_group_feature["${each.value.profile.name}-${each.value.interface.ipv6_tracker_group}"].id
}

resource "sdwan_transport_wan_vpn_interface_gre_feature" "transport_wan_vpn_interface_gre_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.gre_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}" => interface_item
  }
  name                         = each.value.interface.name
  description                  = try(each.value.interface.description, null)
  feature_profile_id           = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id

  application_tunnel_type                   = try(each.value.interface.application_tunnel_type, null)
  application_tunnel_type_variable          = try("{{${each.value.interface.application_tunnel_type_variable}}}", null)
  clear_dont_fragment                       = try(each.value.interface.clear_dont_fragment, null)
  clear_dont_fragment_variable              = try("{{${each.value.interface.clear_dont_fragment_variable}}}", null)
  dpd_interval                              = try(each.value.interface.dpd_interval, null)
  dpd_interval_variable                     = try("{{${each.value.interface.dpd_interval_variable}}}", null)
  dpd_retries                               = try(each.value.interface.dpd_retries, null)
  dpd_retries_variable                      = try("{{${each.value.interface.dpd_retries_variable}}}", null)
  ike_ciphersuite                           = try(each.value.interface.ike_cipher_suite, null)
  ike_ciphersuite_variable                  = try("{{${each.value.interface.ike_cipher_suite_variable}}}", null)
  ike_group                                 = try(each.value.interface.ike_diffie_hellman_group, null)
  ike_group_variable                        = try("{{${each.value.interface.ike_diffie_hellman_group_variable}}}", null)
  ike_local_id                              = try(each.value.interface.ike_id_for_local_endpoint, null)
  ike_local_id_variable                     = try("{{${each.value.interface.ike_id_for_local_endpoint_variable}}}", null)
  ike_remote_id                             = try(each.value.interface.ike_id_for_remote_endpoint, null)
  ike_remote_id_variable                    = try("{{${each.value.interface.ike_id_for_remote_endpoint_variable}}}", null)
  ike_mode                                  = try(each.value.interface.ike_integrity_protocol, null)
  ike_mode_variable                         = try("{{${each.value.interface.ike_integrity_protocol_variable}}}", null)
  ike_rekey_interval                        = try(each.value.interface.ike_rekey_interval, null)
  ike_rekey_interval_variable               = try("{{${each.value.interface.ike_rekey_interval_variable}}}", null)
  ike_version                               = try(each.value.interface.ike_version, null)
  interface_description                     = try(each.value.interface.interface_description, null)
  interface_description_variable            = try("{{${each.value.interface.interface_description_variable}}}", null)
  interface_name                            = try(each.value.interface.interface_name, null)
  interface_name_variable                   = try("{{${each.value.interface.interface_name_variable}}}", null)
  ipsec_ciphersuite                         = try(each.value.interface.ipsec_cipher_suite, null)
  ipsec_ciphersuite_variable                = try("{{${each.value.interface.ipsec_cipher_suite_variable}}}", null)
  ipsec_rekey_interval                      = try(each.value.interface.ipsec_rekey_interval, null)
  ipsec_rekey_interval_variable             = try("{{${each.value.interface.ipsec_rekey_interval_variable}}}", null)
  ipsec_replay_window                       = try(each.value.interface.ipsec_replay_window, null)
  ipsec_replay_window_variable              = try("{{${each.value.interface.ipsec_replay_window_variable}}}", null)
  ipv4_mtu                                  = try(each.value.interface.ipv4_mtu, null)
  ipv4_mtu_variable                         = try("{{${each.value.interface.ipv4_mtu_variable}}}", null)
  ipv4_address                              = try(each.value.interface.ipv4_address, null)
  ipv4_address_variable                     = try("{{${each.value.interface.ipv4_address_variable}}}", null)
  ipv4_subnet_mask                          = try(each.value.interface.ipv4_subnet_mask, null)
  ipv4_subnet_mask_variable                 = try("{{${each.value.interface.ipv4_subnet_mask_variable}}}", null)
  ipv4_tcp_mss                              = try(each.value.interface.ipv4_tcp_mss, null)
  ipv4_tcp_mss_variable                     = try("{{${each.value.interface.ipv4_tcp_mss_variable}}}", null)
  ipv6_address                              = try(each.value.interface.ipv6_address, null)
  ipv6_address_variable                     = try("{{${each.value.interface.ipv6_address_variable}}}", null)
  ipv6_mtu                                  = try(each.value.interface.ipv6_mtu, null)
  ipv6_mtu_variable                         = try("{{${each.value.interface.ipv6_mtu_variable}}}", null)
  ipv6_tcp_mss                              = try(each.value.interface.ipv6_tcp_mss, null)
  ipv6_tcp_mss_variable                     = try("{{${each.value.interface.ipv6_tcp_mss_variable}}}", null)
  multiplexing                              = try(each.value.interface.multiplexing, null)
  multiplexing_variable                     = try("{{${each.value.interface.multiplexing_variable}}}", null)
  perfect_forward_secrecy                   = try(each.value.interface.perfect_forward_secrecy, null)
  perfect_forward_secrecy_variable          = try("{{${each.value.interface.perfect_forward_secrecy_variable}}}", null)
  pre_shared_secret                         = try(each.value.interface.preshared_key_for_ike_version, null) == null ? try(each.value.interface.preshared_key_for_ike, null) : null
  pre_shared_secret_wo                      = try(each.value.interface.preshared_key_for_ike_version, null) != null && try(each.value.interface.preshared_key_for_ike_variable, null) == null ? try(each.value.interface.preshared_key_for_ike, null) : null
  pre_shared_secret_wo_version              = try(each.value.interface.preshared_key_for_ike, null) == null || try(each.value.interface.preshared_key_for_ike_variable, null) != null ? null : try(each.value.interface.preshared_key_for_ike_version, null)
  pre_shared_secret_variable                = try("{{${each.value.interface.preshared_key_for_ike_variable}}}", null)
  shutdown                                  = try(each.value.interface.shutdown, null)
  shutdown_variable                         = try("{{${each.value.interface.shutdown_variable}}}", null)
  tunnel_destination_ipv4_address           = try(each.value.interface.tunnel_destination_ipv4_address, null)
  tunnel_destination_ipv4_address_variable  = try("{{${each.value.interface.tunnel_destination_ipv4_address_variable}}}", null)
  tunnel_destination_ipv6_address           = try(each.value.interface.tunnel_destination_ipv6_address, null)
  tunnel_destination_ipv6_address_variable  = try("{{${each.value.interface.tunnel_destination_ipv6_address_variable}}}", null)
  tunnel_mode                               = try(each.value.interface.tunnel_mode, null)
  tunnel_protection                         = try(each.value.interface.tunnel_protection, null)
  tunnel_route_via_loopback                 = try(each.value.interface.tunnel_route_via_loopback, null)
  tunnel_route_via_loopback_variable        = try("{{${each.value.interface.tunnel_route_via_loopback_variable}}}", null)
  tunnel_source_interface                   = try(each.value.interface.tunnel_source_interface, null)
  tunnel_source_interface_variable          = try("{{${each.value.interface.tunnel_source_interface_variable}}}", null)
  tunnel_source_interface_loopback          = try(each.value.interface.tunnel_source_interface_loopback, null)
  tunnel_source_interface_loopback_variable = try("{{${each.value.interface.tunnel_source_interface_loopback_variable}}}", null)
  tunnel_source_ipv4_address                = try(each.value.interface.tunnel_source_ipv4_address, null)
  tunnel_source_ipv4_address_variable       = try("{{${each.value.interface.tunnel_source_ipv4_address_variable}}}", null)
  tunnel_source_ipv6_address                = try(each.value.interface.tunnel_source_ipv6_address, null)
  tunnel_source_ipv6_address_variable       = try("{{${each.value.interface.tunnel_source_ipv6_address_variable}}}", null)
}

resource "sdwan_transport_wan_vpn_interface_gre_feature_associate_tracker_feature" "transport_wan_vpn_interface_gre_feature_associate_tracker_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.gre_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-tracker" => interface_item
    if try(interface_item.interface.ipv4_tracker, null) != null
  }
  feature_profile_id                         = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id               = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_gre_feature_id = sdwan_transport_wan_vpn_interface_gre_feature.transport_wan_vpn_interface_gre_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_tracker_feature_id               = sdwan_transport_tracker_feature.transport_tracker_feature["${each.value.profile.name}-${each.value.interface.ipv4_tracker}"].id
}

resource "sdwan_transport_wan_vpn_interface_ipsec_feature" "transport_wan_vpn_interface_ipsec_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ipsec_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}" => interface_item
  }
  name                                     = each.value.interface.name
  description                              = try(each.value.interface.description, null)
  feature_profile_id                       = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id             = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  application_tunnel_type                  = try(each.value.interface.application_tunnel_type_variable, null) != null ? null : try(each.value.interface.application_tunnel_type, local.defaults.sdwan.feature_profiles.transport_profiles.wan_vpn.ipsec_interfaces.application_tunnel_type)
  application_tunnel_type_variable         = try("{{${each.value.interface.application_tunnel_type_variable}}}", null)
  clear_dont_fragment                      = try(each.value.interface.clear_dont_fragment, null)
  clear_dont_fragment_variable             = try("{{${each.value.interface.clear_dont_fragment_variable}}}", null)
  dpd_interval                             = try(each.value.interface.dpd_interval, null)
  dpd_interval_variable                    = try("{{${each.value.interface.dpd_interval_variable}}}", null)
  dpd_retries                              = try(each.value.interface.dpd_retries, null)
  dpd_retries_variable                     = try("{{${each.value.interface.dpd_retries_variable}}}", null)
  ike_ciphersuite                          = try(each.value.interface.ike_cipher_suite, null)
  ike_ciphersuite_variable                 = try("{{${each.value.interface.ike_cipher_suite_variable}}}", null)
  ike_diffie_hellman_group                 = try(each.value.interface.ike_diffie_hellman_group, null)
  ike_diffie_hellman_group_variable        = try("{{${each.value.interface.ike_diffie_hellman_group_variable}}}", null)
  ike_integrity_protocol                   = try(each.value.interface.ike_integrity_protocol, null)
  ike_integrity_protocol_variable          = try("{{${each.value.interface.ike_integrity_protocol_variable}}}", null)
  ike_id_local_end_point                   = try(each.value.interface.ike_local_endpoint_id, null)
  ike_id_local_end_point_variable          = try("{{${each.value.interface.ike_local_endpoint_id_variable}}}", null)
  ike_preshared_key                        = try(each.value.interface.ike_preshared_key_version, null) == null ? try(each.value.interface.ike_preshared_key, null) : null
  ike_preshared_key_wo                     = try(each.value.interface.ike_preshared_key_version, null) != null && try(each.value.interface.ike_preshared_key_variable, null) == null ? try(each.value.interface.ike_preshared_key, null) : null
  ike_preshared_key_wo_version             = try(each.value.interface.ike_preshared_key, null) == null || try(each.value.interface.ike_preshared_key_variable, null) != null ? null : try(each.value.interface.ike_preshared_key_version, null)
  ike_preshared_key_variable               = try("{{${each.value.interface.ike_preshared_key_variable}}}", null)
  ike_rekey_interval                       = try(each.value.interface.ike_rekey_interval, null)
  ike_rekey_interval_variable              = try("{{${each.value.interface.ike_rekey_interval_variable}}}", null)
  ike_id_remote_end_point                  = try(each.value.interface.ike_remote_endpoint_id, null)
  ike_id_remote_end_point_variable         = try("{{${each.value.interface.ike_remote_endpoint_id_variable}}}", null)
  ike_version                              = try(each.value.interface.ike_version, null)
  interface_description                    = try(each.value.interface.interface_description, null)
  interface_description_variable           = try("{{${each.value.interface.interface_description_variable}}}", null)
  interface_name                           = try(each.value.interface.interface_name, null)
  interface_name_variable                  = try("{{${each.value.interface.interface_name_variable}}}", null)
  ipsec_ciphersuite                        = try(each.value.interface.ipsec_cipher_suite, null)
  ipsec_ciphersuite_variable               = try("{{${each.value.interface.ipsec_cipher_suite_variable}}}", null)
  perfect_forward_secrecy                  = try(each.value.interface.ipsec_perfect_forward_secrecy, null)
  perfect_forward_secrecy_variable         = try("{{${each.value.interface.ipsec_perfect_forward_secrecy_variable}}}", null)
  ipsec_rekey_interval                     = try(each.value.interface.ipsec_rekey_interval, null)
  ipsec_rekey_interval_variable            = try("{{${each.value.interface.ipsec_rekey_interval_variable}}}", null)
  ipsec_replay_window                      = try(each.value.interface.ipsec_replay_window, null)
  ipsec_replay_window_variable             = try("{{${each.value.interface.ipsec_replay_window_variable}}}", null)
  ipv4_address                             = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try(each.value.interface.ipv4_address, null) : null
  ipv4_address_variable                    = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try("{{${each.value.interface.ipv4_address_variable}}}", null) : null
  ipv4_mtu                                 = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try(each.value.interface.ipv4_mtu, null) : null
  ipv4_mtu_variable                        = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try("{{${each.value.interface.ipv4_mtu_variable}}}", null) : null
  ipv4_subnet_mask                         = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try(each.value.interface.ipv4_subnet_mask, null) : null
  ipv4_subnet_mask_variable                = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try("{{${each.value.interface.ipv4_subnet_mask_variable}}}", null) : null
  ipv4_tcp_mss                             = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try(each.value.interface.ipv4_tcp_mss, null) : null
  ipv4_tcp_mss_variable                    = try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" ? try("{{${each.value.interface.ipv4_tcp_mss_variable}}}", null) : null
  ipv6_address                             = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay" ? try(each.value.interface.ipv6_address, null) : null
  ipv6_address_variable                    = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay" ? try("{{${each.value.interface.ipv6_address_variable}}}", null) : null
  ipv6_mtu                                 = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay" ? try(each.value.interface.ipv6_mtu, null) : null
  ipv6_mtu_variable                        = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay" ? try("{{${each.value.interface.ipv6_mtu_variable}}}", null) : null
  ipv6_tcp_mss                             = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay" ? try(each.value.interface.ipv6_tcp_mss, null) : null
  ipv6_tcp_mss_variable                    = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay" ? try("{{${each.value.interface.ipv6_tcp_mss_variable}}}", null) : null
  multiplexing                             = try(each.value.interface.multiplexing, null)
  multiplexing_variable                    = try("{{${each.value.interface.multiplexing_variable}}}", null)
  shutdown                                 = try(each.value.interface.shutdown, null)
  shutdown_variable                        = try("{{${each.value.interface.shutdown_variable}}}", null)
  tunnel_destination_ipv4_address          = (try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay") ? try(each.value.interface.tunnel_destination_ipv4_address, null) : null
  tunnel_destination_ipv4_address_variable = (try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay") ? try("{{${each.value.interface.tunnel_destination_ipv4_address_variable}}}", null) : null
  tunnel_destination_ipv6_address          = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" ? try(each.value.interface.tunnel_destination_ipv6_address, null) : null
  tunnel_destination_ipv6_address_variable = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" ? try("{{${each.value.interface.tunnel_destination_ipv6_address_variable}}}", null) : null
  tunnel_mode                              = try(each.value.interface.tunnel_mode, null)
  tunnel_route_via                         = try(each.value.interface.tunnel_route_via, null)
  tunnel_route_via_variable                = try("{{${each.value.interface.tunnel_route_via_variable}}}", null)
  tunnel_source_interface                  = try(each.value.interface.tunnel_source_interface, null)
  tunnel_source_interface_variable         = try("{{${each.value.interface.tunnel_source_interface_variable}}}", null)
  tunnel_source_ipv4_address               = (try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay") ? try(each.value.interface.tunnel_source_ipv4_address, null) : null
  tunnel_source_ipv4_address_variable      = (try(each.value.interface.tunnel_mode, "ipv4") == "ipv4" || try(each.value.interface.tunnel_mode, "ipv4") == "ipv4-v6overlay") ? try("{{${each.value.interface.tunnel_source_ipv4_address_variable}}}", null) : null
  tunnel_source_ipv6_address               = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" ? try(each.value.interface.tunnel_source_ipv6_address, null) : null
  tunnel_source_ipv6_address_variable      = try(each.value.interface.tunnel_mode, "ipv4") == "ipv6" ? try("{{${each.value.interface.tunnel_source_ipv6_address_variable}}}", null) : null
}

resource "sdwan_transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature" "transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature" {
  for_each = {
    for interface_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, {}) : [
        for wan_vpn in try([profile.wan_vpn], []) : [
          for interface in try(wan_vpn.ipsec_interfaces, []) : {
            profile   = profile
            wan_vpn   = wan_vpn
            interface = interface
          }
        ]
      ]
    ])
    : "${interface_item.profile.name}-wan_vpn-${interface_item.interface.name}-tracker" => interface_item
    if try(interface_item.interface.ipv4_tracker, null) != null
  }
  feature_profile_id                           = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  transport_wan_vpn_feature_id                 = sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature["${each.value.profile.name}-wan_vpn"].id
  transport_wan_vpn_interface_ipsec_feature_id = sdwan_transport_wan_vpn_interface_ipsec_feature.transport_wan_vpn_interface_ipsec_feature["${each.value.profile.name}-wan_vpn-${each.value.interface.name}"].id
  transport_tracker_feature_id                 = sdwan_transport_tracker_feature.transport_tracker_feature["${each.value.profile.name}-${each.value.interface.ipv4_tracker}"].id
}

resource "sdwan_transport_ipv6_acl_feature" "transport_ipv6_acl_feature" {
  for_each = {
    for acl_item in flatten([
      for profile in try(local.feature_profiles.transport_profiles, []) : [
        for acl in try(profile.ipv6_acls, []) : {
          profile = profile
          acl     = acl
        }
      ]
    ])
    : "${acl_item.profile.name}-${acl_item.acl.name}" => acl_item
  }
  name               = each.value.acl.name
  description        = try(each.value.acl.description, null)
  feature_profile_id = sdwan_transport_feature_profile.transport_feature_profile[each.value.profile.name].id
  default_action     = try(each.value.acl.default_action, "drop")
  sequences = try(length(each.value.acl.sequences) == 0, true) ? null : [for s in each.value.acl.sequences : {
    actions = length(keys(try(s.actions, {}))) > 0 ? [{
      accept_counter_name                        = s.base_action == "accept" ? try(s.actions.counter_name, null) : null
      accept_log                                 = s.base_action == "accept" ? try(s.actions.log, null) : null
      accept_mirror_list_id                      = s.base_action == "accept" && can(s.actions.mirror) ? local.policy_object_ids.mirror[s.actions.mirror] : null
      accept_policer_id                          = s.base_action == "accept" && can(s.actions.policer) ? local.policy_object_ids.policer[s.actions.policer] : null
      accept_traffic_class                       = s.base_action == "accept" ? try(s.actions.traffic_class, null) : null
      accept_set_next_hop                        = s.base_action == "accept" ? try(s.actions.ipv6_next_hop, null) : null
      accept_set_service_chain_fallback          = s.base_action == "accept" ? try(s.actions.service_chain_fallback, null) : null
      accept_set_service_chain_fallback_variable = s.base_action == "accept" ? try("{{${s.actions.service_chain_fallback_variable}}}", null) : null
      accept_set_service_chain_name              = s.base_action == "accept" ? try(upper(s.actions.service_chain_name), null) : null
      accept_set_service_chain_name_variable     = s.base_action == "accept" ? try("{{${s.actions.service_chain_name_variable}}}", null) : null
      accept_set_service_chain_vpn               = s.base_action == "accept" ? try(s.actions.service_chain_vpn, null) : null
      accept_set_service_chain_vpn_variable      = s.base_action == "accept" ? try("{{${s.actions.service_chain_vpn_variable}}}", null) : null
      drop_counter_name                          = s.base_action == "drop" ? try(s.actions.counter_name, null) : null
      drop_log                                   = s.base_action == "drop" ? try(s.actions.log, null) : null
    }] : null
    base_action = length(keys(try(s.actions, {}))) > 0 ? null : s.base_action
    match_entries = length(keys(try(s.match_entries, {}))) > 0 ? [{
      destination_data_prefix         = try(s.match_entries.destination_data_prefix, null)
      destination_data_prefix_list_id = can(s.match_entries.destination_data_prefix_list) ? local.policy_object_ids.data_ipv6_prefix_list[s.match_entries.destination_data_prefix_list] : null
      destination_ports = try(length(s.match_entries.destination_ports) == 0, true) ? null : [for p in s.match_entries.destination_ports : {
        port = p
      }]
      traffic_class              = try(s.match_entries.traffic_classes, null)
      icmp_messages              = try(s.match_entries.icmpv6_messages, null)
      packet_length              = try(s.match_entries.packet_length, null)
      source_data_prefix         = try(s.match_entries.source_data_prefix, null)
      source_data_prefix_list_id = can(s.match_entries.source_data_prefix_list) ? local.policy_object_ids.data_ipv6_prefix_list[s.match_entries.source_data_prefix_list] : null
      source_ports = try(length(s.match_entries.source_ports) == 0, true) ? null : [for p in s.match_entries.source_ports : {
        port = p
      }]
      tcp_state   = try(s.match_entries.tcp_state, null)
      next_header = try(s.match_entries.next_header, null)
    }] : null
    sequence_id   = s.id
    sequence_name = try(s.name, local.defaults.sdwan.feature_profiles.transport_profiles.ipv6_acls.sequences.name)
    }
  ]
}
