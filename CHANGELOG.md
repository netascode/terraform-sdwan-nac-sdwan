## 1.6.1

- Add support for VPN DSL PPPOE interface feature template (`sdwan_vpn_dsl_pppoe_interface_templates`) in the transport side

## 1.6.0

- **BREAKING CHANGE**: device association, variables and deploy move from `sdwan_configuration_group` / `sdwan_policy_group` to `sdwan_configuration_group_devices` / `sdwan_policy_group_devices` (one per group with routers; provider 0.12.0). An existing state upgrades in place: the new resources adopt the devices already on their groups and deploy only devices that are out of date or whose variables changed
- **BREAKING CHANGE**: network hierarchy sites are keyed by `site_id` and nested groups and regions by their `key` (defaults to `name`), so existing network hierarchy resources must be moved in the Terraform state (`moved` blocks) before the first apply; `site_id` is now required on network hierarchy sites
- **BREAKING CHANGE**: fix typo in service LAN VPN ethernet interface TrustSec attributes: `trustsec_enable_enforced_propogation` → `trustsec_enable_enforced_propagation`, `trustsec_enable_sgt_propogation` → `trustsec_enable_sgt_propagation`, `trustsec_propogate` → `trustsec_propagate`
- **BREAKING CHANGE**: raise minimum Terraform and OpenTofu version to 1.11.0 (required by write-only attributes)
- add WAN VPN DSL IPoE interfaces to the features that can be listed per device tag of a dual device configuration group (`device_tags.features`), so a DSL IPoE interface can be excluded from the other device
- add support for SIG security feature profile (`sdwan_sig_security_feature_profile`) and SIG feature (`sdwan_sig_feature`)
- add support for WAN VPN DSL IPoE interfaces (`sdwan_transport_wan_vpn_interface_dsl_ipoe_feature`)
- add support for UX 1.0 ethernet PPPoE interface feature template (`sdwan_vpn_interface_ethernet_pppoe_feature_template`) in the transport side
- add support for WAN Edge certificate management (`sdwan_wan_edge_certificate_validate` and `sdwan_send_wan_edge_list_to_controllers`). The validity is set by the state that deploys the router; only the global state pushes the WAN edge list, also when SD-WAN Manager reports the controllers out of sync
- add support for `source_interface` on network hierarchy cflowd collectors (SD-WAN Manager 20.18.1+)
- add `manage_global`, `local_set` and `ownership` inputs to split a deployment into one global state and site/region states that load the same data. `ownership.local_definitions` lists, per site/region state, its sites and the groups, feature profiles and policy objects it manages; the global state manages the rest. A state reads what it references but doesn't manage from SD-WAN Manager by name, and the plan fails on claims that a global item, a scope or another entry would use
- add `tags` to the `ownership` entries: a site/region state can manage the tags that only its routers carry and only its configuration groups name (for example the device tags of a dual-device group it claims on SD-WAN Manager 20.15, so a new router needs no global apply); other tags stay with the global state
- add `handover_sites` input: hand the routers of the listed sites over to another state without releasing them from their groups (`retain_devices`), so they are not redeployed
- add `ownership` and `nac_test_scope` outputs: what a state manages, and the scope for running nac-test per state
- warn in a split state when a topology profile, or a global application priority profile or security zone, names a LAN VPN of a claimed service profile (SD-WAN Manager resolves the names when it deploys them and leaves out a VPN that doesn't exist yet)
- add write-only support for secrets of UX 2.0 features and cloud provider settings (provider 0.12.0): a write-only secret is sent through the provider's `<attr>_wo` / `<attr>_wo_version` pair and is never stored in Terraform state
  - opt in per secret by adding `<key>_version` next to the secret in the data model, e.g. `password_version: 1` next to `password`; secrets without it keep the existing behavior (stored in state)
  - to rotate, change the value and increment `<key>_version` (e.g. `password_version: 2`). A changed value without a new version is not sent
  - changing `<key>_version` (up or down) always re-sends the feature and redeploys its configuration group, even if the value is unchanged
  - adding `<key>_version` to an already deployed secret with an unchanged value sends nothing (no redeploy); removing it re-sends the feature and stores the secret in state again
  - a secret that also sets `<key>_variable` keeps using the variable
- add optional `key` to network hierarchy groups and regions, to rename them in place
- read the policy object profile and its objects from SD-WAN Manager when configuration groups name a profile that the data doesn't define (shared definitions kept in another repository)
- read QoS forwarding classes that the data doesn't define from SD-WAN Manager by name
- configuration groups track only the policy objects their system, transport and service profiles reference, so a change to an object redeploys only the groups that use it
- add the transport OSPF feature and its WAN VPN association to the configuration group versions, so a change to them deploys in the same apply
- key the devices of `sdwan_attach_feature_device_template` by chassis ID (provider 0.12.0), so adding, removing or changing one router shows only that router in the plan
- fix renaming network hierarchy sites, groups and regions, or moving them under another parent at the same level, failing on apply
- fix `sdwan_cisco_vpn_feature_template` failing to plan with `Inconsistent conditional result types` when `ipv4_dns_hosts` or `ipv6_dns_hosts` mix hosts defined with `hostname` and with `hostname_variable`
- fix route policies (service and transport), BGP neighbor prefix lists and system IPv6 device access policies planning a policy object reference as null when the named object can't be resolved: the plan now fails, naming the object

## 1.5.1

- add support for service AppQoE feature (`sdwan_service_appqoe_feature`)
- add support for `scopes` (`sdwan_scope`)
- add support for referencing sites, groups and regions that exist on SD-WAN Manager but are not declared under `sdwan.network_hierarchy` in `scopes` (`network_hierarchy_nodes`, which may also reference the built-in `Global` root), topology policies (a region stands for the sites under it) and Application Priority traffic policy match entries: they are read with the `sdwan_network_hierarchy_nodes` data source in a single call, made only when a model references one, and a name that does not exist on the Manager fails the plan; models that declare every referenced node never call the data source. In topology policies the member sites are sent as hierarchy UUIDs, which needs Manager 20.18 or higher; an unset `sdwan.manager_version` is read as 20.18, so set it to `20.15` for a 20.15 Manager
- add support for security object groups and rule sets in the policy-object profile (Manager 20.18.2+)
- add support for Security Data IPv6 Prefix List policy object (`sdwan_policy_object_security_data_ipv6_prefix_list`, Manager 20.18.2+) via `policy_object_profile.security_data_ipv6_prefix_lists`, referenced by NGFW `source_data_ipv6_prefix_lists` / `destination_data_ipv6_prefix_lists`
- add support for new 20.18 attributes in NGFW security policy (`sdwan_embedded_security_ngfw_policy`): `is_rule_set`, `sequence_comment`, `sequence_ip_type`, and IPv6 match entries (`source_data_ipv6_prefix_lists`, `source_data_ipv6_prefixes`, `source_data_ipv6_prefixes_variable`, `destination_data_ipv6_prefix_lists`, `destination_data_ipv6_prefixes`, `destination_data_ipv6_prefixes_variable`)
- add support for security object group and ruleset references in NGFW security policy (`sdwan_embedded_security_ngfw_policy`)
- add support for new 20.18 attributes in NGFW security settings (`sdwan_embedded_security_policy`): `high_speed_logging_servers`, `syslog_server_source_interface`, `syslog_server_source_interface_variable`, and `optimized`
- add support for new 20.18 attributes in Application Priority traffic policy (`sdwan_application_priority_traffic_policy_policy`): `match_entries.sites` and `match_entries.site_groups` (sent as network hierarchy UUIDs, `site_groups` expand to their member sites), and `preferred_color_group_restrict` in `actions` and `actions.sla_class`
- add support for new 20.18 attributes in Custom Application (`sdwan_custom_application`): `endpoint_type` and `endpoint_value`
- add support for transport cellular controller associations with cellular profile and GPS features
- fix `sdwan_policy_group` `devices.variables` failing to plan with `Inconsistent conditional result types` when a router's `policy_variables` mixes scalar and list values (e.g. a string variable alongside a list variable)

## 1.5.0

- **BREAKING CHANGE**: system AAA TACACS/RADIUS `group_name` auto-generation format changed; name is now resolved in priority order: explicit `group_name` field → `tacacs-{index}-{vpn}` / `radius-{index}-{vpn}` (if `vpn` is set) → `tacacs-{index}-{index}` / `radius-{index}-{index}` (fallback); previously only `tacacs-{vpn}` / `radius-{vpn}` (without index) was generated; to avoid a breaking push when upgrading, set `group_name` explicitly to the previously auto-generated name (e.g. add `group_name: tacacs-511` for a TACACS group with `vpn: 511`) — this preserves the existing group name in Manager without any configuration change
- add support for the `sdwan_network_hierarchy_node` resource with nested groups, regions, and sites
- add support for the network hierarchy cflowd (`sdwan_network_hierarchy_cflowd`) and security logging (`sdwan_network_hierarchy_security_logging`) collectors
- add support for topology feature profile (`sdwan_topology_feature_profile`)
- add support for topology group (`sdwan_topology_group`)
- add support for topology group activation (`sdwan_activate_topology_group`)
- add support for topology custom control feature (`sdwan_topology_custom_control_feature`)
- add support for topology hub spoke feature (`sdwan_topology_hub_spoke_feature`)
- add support for topology mesh feature (`sdwan_topology_mesh_feature`)
- add network hierarchy UUID support to topology site targeting: site names resolve to hierarchy UUIDs, required for sequence match entries to render in the GUI. An unset `manager_version` means 20.18.1+ (UUIDs); set it below 20.18 (e.g. `20.15`) to send site names instead
- add `inbound_site_groups`/`outbound_site_groups`/`match_entries.site_groups` to topology custom policies, `site_groups` to mesh policies, and `spoke_site_groups` to hub spoke policies - each names a network hierarchy group or region and expands to its member sites, unioned with any sites listed directly. Hub sites (`selected_hub_sites`, `hub_preferences.hub_sites`) stay literal site lists only
- topology site targeting now fails the plan, naming the site, when a referenced name is not declared under `network_hierarchy` while UUID resolution is active
- topology mesh and hub spoke (spoke-side) policies now fail the plan, instead of sending an empty array, when a site selection resolves to no sites
- add support for transport WAN VPN cellular interface
- add support for transport cellular controller
- add support for policy object security local domain list
- add support for external services cloud provider credentials settings
- add support for sse feature profile and sse zscaler feature
- add support for custom application feature
- add support for other TrustSec feature
- add support for service dual router HA feature
- add support for Cor for SaaS variables in UX 2.0 through policy groups (`sdwan_policy_groups`)
- add support for new 20.18 attributes in system AAA (`sdwan_system_aaa_feature`): RADIUS/TACACS groups `vpn_variable`, `trustsec_cts_auth_list`, `trustsec_cts_auth_list_variable`, `trustsec_radius_group`
- add support for new 20.18 attributes in transport cellular profile (`sdwan_transport_cellular_profile_feature`): `slice_type`/`slice_type_variable`, `slice_differentiator`/`slice_differentiator_variable`
- add support for new 20.18 attributes in transport WAN VPN ethernet interface (`sdwan_transport_wan_vpn_interface_ethernet_feature`): `enable_ha_interlink_interface`, `tunnel_interface_color_description`/`_variable`, `tunnel_interface_full_port_hop`/`_variable`, TrustSec/SGT propagation attributes (`enable_sgt_propagation`, `propagate`, `security_group_tag`/`_variable`, `trusted`, `enable_enforced_propagation`, `enforced_security_group_tag`/`_variable`)
- add support for new 20.18 attributes in transport WAN VPN cellular interface (`sdwan_transport_wan_vpn_interface_cellular_feature`): `tunnel_interface_color_description`/`_variable`, `tunnel_interface_full_port_hop`/`_variable`
- add support for new 20.18 attributes in service DHCP server feature (`sdwan_service_dhcp_server_feature`): `dhcp_ha_enable`, `dhcp_ha_enable_variable`
- add support for new 20.18 attributes in service LAN VPN ethernet interface (`sdwan_service_lan_vpn_interface_ethernet_feature`): `trustsec_trusted` (only sent when `trustsec_propogate` and `trustsec_enable_sgt_propogation` are `true`, `port_channel_member_interface` is not `true`, and a security group tag is set)
- add support for new 20.18 attributes in service multicast `auto_rp_announces` (`sdwan_service_multicast_feature`): `access_list`, `interval`
- add support for `follow_dual_router_high_availability` in service LAN VPN ethernet interface IPv4 VRRP groups (`sdwan_service_lan_vpn_interface_ethernet_feature`)
- add support for new NTP 26.1 auth key types
- add support for referencing built-in (read-only) system data prefix lists (e.g. `rfc1918_default_dataprefixes`) and application lists (e.g. `office365_apps`) by name in service IPv4 ACL, transport IPv4 ACL, system IPv4 device access policy, and application priority traffic policy match entries
- allow combining `yaml_directories`/`yaml_files` with `model` variable for deep merge
- use Terraform provider functions for YAML merge instead of data sources (requires Terraform >= 1.8.0, previously >= 1.3.0)
- update `netascode/utils` provider requirement to >= 2.0.1, < 3.0.0
- fix duplicate service LAN VPN version entry in configuration group feature_versions
- fix NGFW policy `inspect` + `log` action without advanced inspection profile (missing `connectionEvents` action)
- fix wrong traffic category value in `application priority profile`
- fix tracker in `transport WAN VPN ipsec interface`
- fix `cflowd` action in traffic data policy causing a perpetual diff on import of GUI-created policies (upgrading to version with this fix may trigger a one-time reactivation of policies referencing it)
- fix dependency issue of custom app usage in the application list
- fix null crash when `sequences` is omitted from centralized policy definitions (`sdwan_custom_control_topology_policy_definition`, `sdwan_traffic_data_policy_definition`, `sdwan_application_aware_routing_policy_definition`)
- fix service multicast `pim_bsr_rp_candidates` reading the variable from `access_list_id_variable` instead of the data model's `access_list_variable`, which left the variable unresolved

## 1.4.0

- add support for application priority settings
- add support for application priority traffic policy
- add support for embedded security NGFW feature profile, NGFW policy and embedded security policy (settings)
- add support for policy object security advanced inspection profile
- add support for policy object security advanced malware protection profile
- add support for policy object security data IP prefix
- add support for policy object security fqdn list
- add support for policy object security geolocation list
- add support for policy object security intrusion prevention profile
- add support for policy object security ips signature list
- add support for policy object security local application list
- add support for policy object security port list
- add support for policy object security protocol list
- add support for policy object security url allow list
- add support for policy object security url block list
- add support for policy object security url filtering profile
- add support for policy object security zone
- add support for service multicast
- add support for service LAN VPN GRE interface
- add support for service LAN VPN IPsec interface
- add support for service LAN VPN SVI interface
- add support for service OSPFv3 IPv4
- add support for service OSPFv3 IPv6
- add support for service switchport
- add support for system CA certificate
- add support for system mrf in versions 20.13 and higher
- add support for transport WAN VPN GRE interface
- add support for transport WAN VPN IPsec interface
- add support for new 20.15 attributes in policy object app probe class (`sdwan_policy_object_app_probe_class`): `forwarding_class_id` (replacing direct forwarding class mapping)
- add support for new 20.15 attributes in service BGP (`sdwan_service_routing_bgp_feature`): `metric`, `metric_variable`, `ospf_match_route`, `ospf_match_route_variable`
- add support for new 20.15 attributes in service IPv4 ACL (`sdwan_service_ipv4_acl_feature`): `accept_set_service_chain_fallback`, `accept_set_service_chain_fallback_variable`, `accept_set_service_chain_name`, `accept_set_service_chain_name_variable`, `accept_set_service_chain_vpn`, `accept_set_service_chain_vpn_variable`
- add support for new 20.15 attributes in service IPv6 ACL (`sdwan_service_ipv6_acl_feature`): `accept_set_service_chain_fallback`, `accept_set_service_chain_fallback_variable`, `accept_set_service_chain_name`, `accept_set_service_chain_name_variable`, `accept_set_service_chain_vpn`, `accept_set_service_chain_vpn_variable`
- add support for new 20.15 attributes in service LAN VPN (`sdwan_service_lan_vpn_feature`): static route interface gateway handling, `administrative_distance`, `administrative_distance_variable`, `sse_instance`, `sse_instance_variable`, `static_nat_subnets` and variable-capable subfields
- add support for new 20.15 attributes in service LAN VPN ethernet interface (`sdwan_service_lan_vpn_interface_ethernet_feature`): port-channel/member-link support, VRRP additions (`min_preempt_delay`, IPv6 follow-HA), subinterface primary/secondary interface fields with variable support
- add support for new 20.15 attributes in system basic (`sdwan_system_basic_feature`): `tracker_dia_stabilize_status`, `tracker_dia_stabilize_status_variable`
- add support for new 20.15 attributes in system aaa (`sdwan_system_aaa_feature`): TACACS/RADIUS `key_variable`, users `key_string_variable`
- add support for new 20.15 attributes in system global (`sdwan_system_global_feature`): `bgp_community_new_format`, `bgp_community_new_format_variable`, `etherchannel_flow_load_balance`, `etherchannel_flow_load_balance_variable`, `etherchannel_vlan_load_balance`, `etherchannel_vlan_load_balance_variable`, `lacp_system_priority`, `lacp_system_priority_variable`
- add support for new 20.15 attributes in system OMP (`sdwan_system_omp_feature`): `aspath_auto_translation`, `aspath_auto_translation_variable`, site-type mapping update for transport gateway
- add support for new 20.15 attributes in system SNMP (`sdwan_system_snmp_feature`): community `name_variable`
- add support for new 20.15 attributes in transport BGP (`sdwan_transport_routing_bgp_feature`): `metric`, `metric_variable`, `ospf_match_route`, `ospf_match_route_variable`
- add support for new 20.15 attributes in transport IPv4 ACL (`sdwan_transport_ipv4_acl_feature`): `accept_set_service_chain_fallback`, `accept_set_service_chain_fallback_variable`, `accept_set_service_chain_name`, `accept_set_service_chain_name_variable`, `accept_set_service_chain_vpn`, `accept_set_service_chain_vpn_variable`
- add support for new 20.15 attributes in transport IPv6 ACL (`sdwan_transport_ipv6_acl_feature`): `accept_set_service_chain_fallback`, `accept_set_service_chain_fallback_variable`, `accept_set_service_chain_name`, `accept_set_service_chain_name_variable`, `accept_set_service_chain_vpn`, `accept_set_service_chain_vpn_variable`
- add support for new 20.15 attributes in transport IPv4 tracker (`sdwan_transport_tracker_feature`): `icmp_interval`, `icmp_interval_variable`, endpoint tracker type mapping cleanup
- add support for new 20.15 attributes in transport IPv6 tracker (`sdwan_transport_ipv6_tracker_feature`): `icmp_interval`, `icmp_interval_variable`, endpoint tracker type mapping cleanup
- add support for new 20.15 attributes in transport WAN VPN ethernet (`sdwan_transport_wan_vpn_interface_ethernet_feature`): MRF core/secondary region fields, port-channel model/member links, NAT extensions (`nat_ipv4_pools`, loopbacks, match-interface, static port forwards), tunnel additions (`allow_fragmentation`, `set_sdwan_tunnel_mtu_to_max`) with variable support
- add support for `cloud_qos` and `cloud_qos_service_side` in `sdwan_localized_policy`
- add support for `policy_version` in `sdwan_zone_based_firewall_policy_definition`
- add `topology_label` attribute to configuration group
- rename `traffic_class` to `traffic_classes` in both transport and service IPv6 ACL match actions
- rename `ipv4_configuration_type`/`ipv6_configuration_type` to `ipv4_address_type`/`ipv6_address_type` and add `ipv4_address_type_variable`/`ipv6_address_type_variable` in service LAN VPN ethernet interface, transport management VPN ethernet interface and transport WAN VPN ethernet interface
- rename `fw` to `FW`, `ids` to `IDS`, `idp` to `IDP` in traffic policy action service `type` and service LAN VPN `service_type`
- rename `sc1`-`sc16` to `SC1`-`SC16` in traffic policy action service chain `type`, service IPv4/IPv6 ACL `service_chain_name` and transport IPv4/IPv6 ACL `service_chain_name`
- rename `local-as` to `local-AS` in policy object standard community list `standard_communities` and transport route policy action `communities`
- rename `internal` to `Internal`, `external-type1` to `External-type1`, `external-type2` to `External-type2` in service BGP IPv4/IPv6 redistribute `ospf_match_route` and transport BGP IPv4/IPv6 redistribute `ospf_match_route`
- rename `decrement` to `Decrement`, `shutdown` to `Shutdown` in service LAN VPN ethernet interface IPv4 VRRP tracking object `action`
- rename `bgp` to `BGP`, `ospf` to `OSPF`, `connected` to `Connected`, `static` to `Static`, `network` to `Network`, `aggregate` to `Aggregate` in service LAN VPN IPv6 OMP advertise route `protocol`
- rename `nat64` to `NAT64`, `nat66` to `NAT66` in service LAN VPN IPv6 static route `nat`, transport management VPN IPv6 static route `nat` and transport WAN VPN IPv6 static route `nat`
- rename `tcp` to `TCP`, `udp` to `UDP` in service LAN VPN NAT port forward `protocol`
- rename `sig` to `SIG`, `sse` to `SSE` in service LAN VPN service routes `service`
- rename `cisco-secure-access` to `Cisco-Secure-Access`, `zscaler` to `zScaler` in service LAN VPN service routes `sse_instance`
- rename `te` to `TE` in service LAN VPN `service_type` and transport WAN VPN `services`
- fix service bgp and transport bgp failing when ipv6 neighbor has `maximum_prefix_reach_policy` set to `off`
- fix configuration group `feature_versions` not tracking DHCP server association changes for service LAN VPN ethernet and SVI interfaces
- move device types to defaults for SIG credentials feature template
- fix nat fallback default behaviour in centralized data policy
- fix match `region_id` bug in custom control policy
- fix an issue where the `route_policy_variable` was not being correctly applied in `sdwan_cisco_ospf_feature_template`
- fix an issue where the SIG `fallback_to_routing` set to false was still getting applied in `sdwan_traffic_data_policy_definition`

## 1.3.0

- add support for application priority feature profile
- add support for application priority qos policy
- add support for policy groups
- add support for policy object color list
- add support for policy object preferred color group
- add support for policy object SLA class
- add support for service BGP
- add support for service EIGRP
- add support for service IPv4 ACL
- add support for service IPv6 ACL
- add support for service LAN VPN Ethernet Interface
- add support for service LAN VPN GRE Interface
- add support for service OSPF
- add support for transport BGP
- add support for transport IPv4 ACL
- add support for transport IPv6 ACL
- add support for transport OSPF
- add support for UX 1.0 PIM feature template
- add support for UX 1.0 policy object port list
- add support for UX 1.0 unified security policy and unified firewall
- add support for `default_action` in UX 1.0 application aware routing policy
- add support for queue 0 in UX 1.0 QoS Map which contains no class map id
- add support for `enhanced_app_aware_routing_variable` parameter in system feature template
- rename LAN VPN etherent interface DHCP server association from `...dhcp` to `...dhcp_server`
- remove `secret_key` from `tacacs` and `radius` server configuration in AAA feature
- fix `backup_interface` to consider `none` as `None` in Secure Internet Gateway feature template
- fix logging_feature_template `custom_profile` attribute logic (`null` in case tls_profile is not configured)
- fix route policy `standard_community_lists` to properly handle both single and multiple community list entries
- fix `trunk_allowed_vlans_variable` not being set correctly in switchport feature template
- use default names `Cisco-Umbrella-Global-Credentials` and `Cisco-Zscaler-Global-Credentials` for SIG credentials feature template
- fix `vpn_name_variable` not being set in VPN feature template
- fix vpn feature template service route failing during device template push
- move UX 1.0 route policy sequence name from hardcoded value to defaults

## 1.2.0

- add support for UX 1.0 IGMP feature template
- add support for UX 1.0 multicast feature template
- add support for service LAN VPN feature
- add support for service route policy
- add support for transport cellular profile
- add support for transport GPS
- add support for transport route policy
- add support for policy object application list
- add support for policy object app probe class
- add default handling of `ip_type` in UX 1.0 route policy
- add `expanded_community_list_variable` parameter in UX 1.0 route policy
- add `destination_ip_prefix_variable` and `source_ip_prefix_variable` parameters support in UX 1.0 IPv4 acl policy IPv6 device acl policy
- add `enhanced_app_aware_routing` parameter support in UX 1.0 system feature template
- fix `local_tloc_list` `encaps` parameter to be optional in UX 1.0 traffic data policy
- fix `nat_pool` action not being set correctly in UX 1.0 traffic data policy
- fix `sdwan_attach_feature_device_template` resource to be generated per template, not per device
- fix `devices` and `feature_versions` parameters of configuration group to be null when empty
- fix `id` parameter in system IPv4 device access and IPv6 device access features
- fix `administrative_distance_variable` parameter not being set in the transport management VPN feature
- fix UX 2.0 enum values to be lowercase wherever possible

## 1.1.0

- fix vty_line_logging parameter not being set in sdwan_system_global_feature
- add support for sdwan_policy_object_as_path_list resource
- add support for sdwan_policy_object_standard_community_list resource
- fix ipv4_dhcp_helpers_variable not being set when configuring sdwan_transport_management_vpn_interface_ethernet_feature and sdwan_transport_wan_vpn_interface_ethernet_feature
- change sdwan_transport_wan_vpn_interface_ethernet_feature_associateX_feature resources names to match name logic
- fix dhcp parameter logic for sdwan_cisco_vpn_interface_feature_template
- fix VRRP prefix_variable parameter for sdwan_cisco_vpn_interface_feature_template and sdwan_vpn_interface_svi_feature_template
- fix ascii_variable parameter for sdwan_cisco_dhcp_server_feature_template
- add support for sdwan_system_ipv4_device_access_feature resource
- add support for sdwan_system_ipv6_device_access_feature resource
- add support for sdwan_service_dhcp_server_feature resource
- add support for sdwan_configuration_group resource
- add support for sdwan_tag resource

## 1.0.0

- provide default value for name if not explicitly set for sdwan_system_basic_feature, sdwan_system_omp_feature, sdwan_system_performance_monitoring_feature, sdwan_system_security_feature, sdwan_system_snmp_feature and sdwan_transport_wan_vpn_feature
- simplify default feature name from "profile_name-feature_name" to "feature_name"
- add support for sdwan_policy_object_feature_profile resource
- add support for sdwan_policy_object_class_map resource
- add support for sdwan_policy_object_data_ipv4_prefix_list resource
- add support for sdwan_policy_object_data_ipv6_prefix_list resource
- add support for sdwan_policy_object_expanded_community_list resource
- add support for sdwan_policy_object_extended_community_list resource
- add support for sdwan_policy_object_ipv4_prefix_list resource
- add support for sdwan_policy_object_ipv6_prefix_list resource
- add support for sdwan_policy_object_mirror resource
- add support for sdwan_policy_object_policer resource
- add support for sdwan_policy_object_tloc_list resource
- add support for variables in secure app hosting feature template
- fix issue where sdwan_custom_control_topology_policy_definition always shows diff when match_criterias or actions are not configured in data model
- fix issue where sdwan_traffic_data_policy_definition always shows diff when match_criterias or actions are not configured in data model
- fix issue where sdwan_application_aware_routing_policy_definition always shows diff when match_criterias or actions are not configured in data model
- fix issue where certain parameters were required by sdwan_cflowd_policy_definition resource, but are optional in the UI
- fix issue where authentication_type_variable was not configurable with sdwan_cisco_security_feature_template
- in sdwan_cflowd_policy_definition, fix export_spreading to be optional
- add gateway parameter to ipv6_static_routes of sdwan_transport_wan_vpn_feature
- add support for sdwan_other_ucse_feature resource
- add support for sdwan_transport_management_vpn_feature resource
- add support for sdwan_transport_management_vpn_interface_ethernet_feature resource
- separate "sdwan_profile_parcels.tf" into "sdwan_features_cli.tf", "sdwan_features_other.tf", "sdwan_features_service.tf", "sdwan_features_system.tf" and "sdwan_features_transport.tf"
- rename sdwan_system_performance_monitoring_feature resources from "...-performance_monitor" to "...-perfmonitor"
- add support for sdwan_transport_wan_vpn_ethernet_interface resource
- add support for sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature resource
- add support for sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature resource
- add support for sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature resource
- add support for sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature resource
- add support for sdwan_cellular_controller_feature_template resource
- add support for sdwan_cellular_cedge_profile_feature_template resource
- add support for sdwan_cisco_vpn_interface_gre_feature_template resource
- add support for sdwan_vpn_interface_cellular_feature_template resource

## 0.1.0

- Initial release
