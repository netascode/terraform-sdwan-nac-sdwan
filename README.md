<!-- BEGIN_TF_DOCS -->
# Terraform Network-as-Code Cisco SD-WAN Module

A Terraform module to configure Cisco SD-WAN.

## Usage

This module supports an inventory driven approach, where a complete SD-WAN configuration or parts of it are either modeled in one or more YAML files or natively using Terraform variables.

## Examples

Configuring a Banner Feature Template using YAML:

#### `banner_feature_template.yaml`

```yaml
sdwan:
  edge_feature_templates:
    banner_templates:
      - name: FT-CEDGE-BANNER-01
        description: Base banner template; support carrier returns
        login: "login banner: new\n"
        motd: "motd banner:\r\nNo message today\n"
```

#### `main.tf`

```hcl
module "sdwan" {
  source  = "netascode/nac-sdwan/sdwan"
  version = "0.1.0"

  yaml_files = ["banner_feature_template.yaml"]
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_local"></a> [local](#requirement\_local) | >= 2.3.0 |
| <a name="requirement_sdwan"></a> [sdwan](#requirement\_sdwan) | ~> 0.12.0 |
| <a name="requirement_utils"></a> [utils](#requirement\_utils) | >= 2.0.1, < 3.0.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_handover_sites"></a> [handover\_sites](#input\_handover\_sites) | IDs of the sites whose routers this state hands over to another state. Their routers leave the configuration and policy group device resources without being released from their groups (`retain_devices`), so they stay associated and deployed. Set it in the change that moves the sites to another state, and clear it in the next change. | `list(number)` | `[]` | no |
| <a name="input_local_set"></a> [local\_set](#input\_local\_set) | Key of this state's entry in `ownership.local_definitions`, for a site/region state (`manage_global = false`). The state manages the routers of the entry's `sites` and the groups, feature profiles and policy objects the entry claims. | `string` | `null` | no |
| <a name="input_manage_global"></a> [manage\_global](#input\_manage\_global) | Manage everything that no entry of `ownership` claims: settings, network hierarchy, custom applications, the policy object profile and its objects, feature profiles and their features, configuration and policy groups, tags, topology, scopes and classic (feature and device templates, their attachments and classic policies), and deploy every router that belongs to no entry. `true` for a single state and for the global state of a split deployment; `false` for a site/region state, which manages only what its `local_set` entry claims and reads the rest from SD-WAN Manager by name. | `bool` | `true` | no |
| <a name="input_model"></a> [model](#input\_model) | As an alternative to YAML files, a native Terraform data structure can be provided as well. | `map(any)` | `{}` | no |
| <a name="input_ownership"></a> [ownership](#input\_ownership) | Which site/region state manages what, for a deployment split across several states that load the same data. Pass the same value to every state (e.g. `yamldecode(file("../ownership.yaml"))`). `local_definitions` maps an entry key to `sites` (site IDs and `from-to` ranges, matched against the sites in the data), `configuration_groups` and `policy_groups` (names), `feature_profiles` and `policy_objects` (a list of names, `exclusive` for those only the entry uses, or `none`, the default), and `tags` (a list of names, or `none`, the default: tags only the entry's routers carry and only its configuration groups name). A claimed configuration or policy group brings its routers to the entry; a router can belong to one entry only. Anything not claimed, and every router outside the entries, is managed by the global state. A scope can't list a claimed item. `null` for a single state. | `any` | `null` | no |
| <a name="input_write_default_values_file"></a> [write\_default\_values\_file](#input\_write\_default\_values\_file) | Write all default values to a YAML file. Value is a path pointing to the file to be created. | `string` | `""` | no |
| <a name="input_yaml_directories"></a> [yaml\_directories](#input\_yaml\_directories) | List of paths to YAML directories. | `list(string)` | `[]` | no |
| <a name="input_yaml_files"></a> [yaml\_files](#input\_yaml\_files) | List of paths to YAML files. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_default_values"></a> [default\_values](#output\_default\_values) | All default values. |
| <a name="output_model"></a> [model](#output\_model) | Full model. |
| <a name="output_nac_test_scope"></a> [nac\_test\_scope](#output\_nac\_test\_scope) | What this state manages, for running nac-test per state: whether it manages the global blocks (settings, hierarchy, topology, tags, scopes, classic), and the names of the configuration groups, policy groups, feature profiles, policy objects and tags it manages, plus the sites and routers its device resources deploy. Written to a data file under the key `nac_test_scope`, it lets the test templates render only this state's objects. |
| <a name="output_ownership"></a> [ownership](#output\_ownership) | What this state manages: manage\_global, its local\_set, the site IDs whose routers its device resources hold, and the groups, feature profiles, policy objects and tags its entry claims. |
| <a name="output_topology_site_resolution"></a> [topology\_site\_resolution](#output\_topology\_site\_resolution) | Named failure for an unresolvable site name, instead of a bare "Invalid index" from local.nh\_site\_name\_to\_id further down.  An output precondition rather than a resource: it fails the plan the same way, and also propagates when this module is used as a child module. |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_local"></a> [local](#provider\_local) | >= 2.3.0 |
| <a name="provider_sdwan"></a> [sdwan](#provider\_sdwan) | ~> 0.12.0 |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Resources

| Name | Type |
|------|------|
| [local_sensitive_file.defaults](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/sensitive_file) | resource |
| [sdwan_activate_centralized_policy.activate_centralized_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/activate_centralized_policy) | resource |
| [sdwan_activate_topology_group.activate_topology_group](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/activate_topology_group) | resource |
| [sdwan_app_probe_class_policy_object.app_probe_class_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/app_probe_class_policy_object) | resource |
| [sdwan_application_aware_routing_policy_definition.application_aware_routing_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/application_aware_routing_policy_definition) | resource |
| [sdwan_application_list_policy_object.application_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/application_list_policy_object) | resource |
| [sdwan_application_priority_feature_profile.application_priority_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/application_priority_feature_profile) | resource |
| [sdwan_application_priority_policy_settings_policy.application_priority_policy_settings_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/application_priority_policy_settings_policy) | resource |
| [sdwan_application_priority_qos_policy.application_priority_qos_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/application_priority_qos_policy) | resource |
| [sdwan_application_priority_traffic_policy_policy.application_priority_traffic_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/application_priority_traffic_policy_policy) | resource |
| [sdwan_as_path_list_policy_object.as_path_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/as_path_list_policy_object) | resource |
| [sdwan_attach_feature_device_template.attach_feature_device_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/attach_feature_device_template) | resource |
| [sdwan_cedge_aaa_feature_template.cedge_aaa_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cedge_aaa_feature_template) | resource |
| [sdwan_cedge_global_feature_template.cedge_global_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cedge_global_feature_template) | resource |
| [sdwan_cedge_igmp_feature_template.cedge_igmp_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cedge_igmp_feature_template) | resource |
| [sdwan_cedge_multicast_feature_template.cedge_multicast_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cedge_multicast_feature_template) | resource |
| [sdwan_cedge_pim_feature_template.cedge_pim_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cedge_pim_feature_template) | resource |
| [sdwan_cellular_cedge_profile_feature_template.cellular_cedge_profile_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cellular_cedge_profile_feature_template) | resource |
| [sdwan_cellular_controller_feature_template.cellular_controller_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cellular_controller_feature_template) | resource |
| [sdwan_centralized_policy.centralized_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/centralized_policy) | resource |
| [sdwan_cflowd_policy_definition.cflowd_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cflowd_policy_definition) | resource |
| [sdwan_cisco_banner_feature_template.cisco_banner_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_banner_feature_template) | resource |
| [sdwan_cisco_bfd_feature_template.cisco_bfd_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_bfd_feature_template) | resource |
| [sdwan_cisco_bgp_feature_template.cisco_bgp_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_bgp_feature_template) | resource |
| [sdwan_cisco_dhcp_server_feature_template.cisco_dhcp_server_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_dhcp_server_feature_template) | resource |
| [sdwan_cisco_logging_feature_template.cisco_logging_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_logging_feature_template) | resource |
| [sdwan_cisco_ntp_feature_template.cisco_ntp_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_ntp_feature_template) | resource |
| [sdwan_cisco_omp_feature_template.cisco_omp_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_omp_feature_template) | resource |
| [sdwan_cisco_ospf_feature_template.cisco_ospf_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_ospf_feature_template) | resource |
| [sdwan_cisco_secure_internet_gateway_feature_template.cisco_secure_internet_gateway_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_secure_internet_gateway_feature_template) | resource |
| [sdwan_cisco_security_feature_template.cisco_security_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_security_feature_template) | resource |
| [sdwan_cisco_sig_credentials_feature_template.cisco_sig_credentials_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_sig_credentials_feature_template) | resource |
| [sdwan_cisco_snmp_feature_template.cisco_snmp_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_snmp_feature_template) | resource |
| [sdwan_cisco_system_feature_template.cisco_system_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_system_feature_template) | resource |
| [sdwan_cisco_thousandeyes_feature_template.cisco_thousandeyes_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_thousandeyes_feature_template) | resource |
| [sdwan_cisco_vpn_feature_template.cisco_vpn_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_vpn_feature_template) | resource |
| [sdwan_cisco_vpn_interface_feature_template.cisco_vpn_interface_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_vpn_interface_feature_template) | resource |
| [sdwan_cisco_vpn_interface_gre_feature_template.cisco_vpn_interface_gre_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_vpn_interface_gre_feature_template) | resource |
| [sdwan_cisco_vpn_interface_ipsec_feature_template.cisco_vpn_interface_ipsec_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cisco_vpn_interface_ipsec_feature_template) | resource |
| [sdwan_class_map_policy_object.class_map_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/class_map_policy_object) | resource |
| [sdwan_cli_config_feature.cli_config_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cli_config_feature) | resource |
| [sdwan_cli_feature_profile.cli_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cli_feature_profile) | resource |
| [sdwan_cli_template_feature_template.cli_template_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cli_template_feature_template) | resource |
| [sdwan_cloud_provider_settings.cloud_provider_settings](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/cloud_provider_settings) | resource |
| [sdwan_color_list_policy_object.color_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/color_list_policy_object) | resource |
| [sdwan_configuration_group.configuration_group](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/configuration_group) | resource |
| [sdwan_configuration_group_devices.configuration_group_devices](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/configuration_group_devices) | resource |
| [sdwan_custom_application.custom_application](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/custom_application) | resource |
| [sdwan_custom_control_topology_policy_definition.custom_control_topology_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/custom_control_topology_policy_definition) | resource |
| [sdwan_data_fqdn_prefix_list_policy_object.fqdn_prefix_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/data_fqdn_prefix_list_policy_object) | resource |
| [sdwan_data_ipv4_prefix_list_policy_object.data_ipv4_prefix_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/data_ipv4_prefix_list_policy_object) | resource |
| [sdwan_data_ipv6_prefix_list_policy_object.data_ipv6_prefix_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/data_ipv6_prefix_list_policy_object) | resource |
| [sdwan_embedded_security_feature_profile.embedded_security_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/embedded_security_feature_profile) | resource |
| [sdwan_embedded_security_ngfw_policy.embedded_security_ngfw_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/embedded_security_ngfw_policy) | resource |
| [sdwan_embedded_security_policy.embedded_security_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/embedded_security_policy) | resource |
| [sdwan_expanded_community_list_policy_object.expanded_community_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/expanded_community_list_policy_object) | resource |
| [sdwan_extended_community_list_policy_object.extended_community_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/extended_community_list_policy_object) | resource |
| [sdwan_feature_device_template.feature_device_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/feature_device_template) | resource |
| [sdwan_hub_and_spoke_topology_policy_definition.hub_and_spoke_topology_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/hub_and_spoke_topology_policy_definition) | resource |
| [sdwan_intrusion_prevention_policy_definition.intrusion_prevention_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/intrusion_prevention_policy_definition) | resource |
| [sdwan_ipv4_acl_policy_definition.ipv4_acl_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/ipv4_acl_policy_definition) | resource |
| [sdwan_ipv4_device_acl_policy_definition.ipv4_device_acl_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/ipv4_device_acl_policy_definition) | resource |
| [sdwan_ipv4_prefix_list_policy_object.ipv4_prefix_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/ipv4_prefix_list_policy_object) | resource |
| [sdwan_ipv6_acl_policy_definition.ipv6_acl_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/ipv6_acl_policy_definition) | resource |
| [sdwan_ipv6_device_acl_policy_definition.ipv6_device_acl_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/ipv6_device_acl_policy_definition) | resource |
| [sdwan_ipv6_prefix_list_policy_object.ipv6_prefix_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/ipv6_prefix_list_policy_object) | resource |
| [sdwan_local_application_list_policy_object.local_application_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/local_application_list_policy_object) | resource |
| [sdwan_localized_policy.localized_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/localized_policy) | resource |
| [sdwan_mesh_topology_policy_definition.mesh_topology_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/mesh_topology_policy_definition) | resource |
| [sdwan_mirror_policy_object.mirror_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/mirror_policy_object) | resource |
| [sdwan_network_hierarchy_cflowd.network_hierarchy_cflowd](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_cflowd) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_group_l0](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_group_l1](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_group_l2](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_region_l0](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_region_l1](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_region_l2](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_node.network_hierarchy_site](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_node) | resource |
| [sdwan_network_hierarchy_security_logging.network_hierarchy_security_logging](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/network_hierarchy_security_logging) | resource |
| [sdwan_other_feature_profile.other_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/other_feature_profile) | resource |
| [sdwan_other_thousandeyes_feature.other_thousandeyes_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/other_thousandeyes_feature) | resource |
| [sdwan_other_trustsec_feature.other_trustsec_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/other_trustsec_feature) | resource |
| [sdwan_other_ucse_feature.other_ucse_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/other_ucse_feature) | resource |
| [sdwan_policer_policy_object.policer_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policer_policy_object) | resource |
| [sdwan_policy_group.policy_group](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_group) | resource |
| [sdwan_policy_group_devices.policy_group_devices](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_group_devices) | resource |
| [sdwan_policy_object_app_probe_class.policy_object_app_probe_class](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_app_probe_class) | resource |
| [sdwan_policy_object_application_list.policy_object_application_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_application_list) | resource |
| [sdwan_policy_object_as_path_list.policy_object_as_path_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_as_path_list) | resource |
| [sdwan_policy_object_class_map.policy_object_class_map](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_class_map) | resource |
| [sdwan_policy_object_color_list.policy_object_color_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_color_list) | resource |
| [sdwan_policy_object_data_ipv4_prefix_list.policy_object_data_ipv4_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_data_ipv4_prefix_list) | resource |
| [sdwan_policy_object_data_ipv6_prefix_list.policy_object_data_ipv6_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_data_ipv6_prefix_list) | resource |
| [sdwan_policy_object_expanded_community_list.policy_object_expanded_community_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_expanded_community_list) | resource |
| [sdwan_policy_object_extended_community_list.policy_object_extended_community_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_extended_community_list) | resource |
| [sdwan_policy_object_feature_profile.policy_object_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_feature_profile) | resource |
| [sdwan_policy_object_ipv4_prefix_list.policy_object_ipv4_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_ipv4_prefix_list) | resource |
| [sdwan_policy_object_ipv6_prefix_list.policy_object_ipv6_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_ipv6_prefix_list) | resource |
| [sdwan_policy_object_mirror.policy_object_mirror](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_mirror) | resource |
| [sdwan_policy_object_policer.policy_object_policer](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_policer) | resource |
| [sdwan_policy_object_preferred_color_group.policy_object_preferred_color_group](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_preferred_color_group) | resource |
| [sdwan_policy_object_security_data_ipv4_prefix_list.policy_object_security_data_ipv4_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_data_ipv4_prefix_list) | resource |
| [sdwan_policy_object_security_data_ipv6_prefix_list.policy_object_security_data_ipv6_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_data_ipv6_prefix_list) | resource |
| [sdwan_policy_object_security_fqdn_list.policy_object_security_fqdn_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_fqdn_list) | resource |
| [sdwan_policy_object_security_geolocation_list.policy_object_security_geolocation_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_geolocation_list) | resource |
| [sdwan_policy_object_security_ips_signature.policy_object_security_ips_signature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_ips_signature) | resource |
| [sdwan_policy_object_security_local_application_list.policy_object_security_local_application_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_local_application_list) | resource |
| [sdwan_policy_object_security_local_domain_list.policy_object_security_local_domain_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_local_domain_list) | resource |
| [sdwan_policy_object_security_object_group.policy_object_security_object_group](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_object_group) | resource |
| [sdwan_policy_object_security_port_list.policy_object_security_port_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_port_list) | resource |
| [sdwan_policy_object_security_protocol_list.policy_object_security_protocol_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_protocol_list) | resource |
| [sdwan_policy_object_security_rule_set.policy_object_security_rule_set](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_rule_set) | resource |
| [sdwan_policy_object_security_url_allow_list.policy_object_security_url_allow_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_url_allow_list) | resource |
| [sdwan_policy_object_security_url_block_list.policy_object_security_url_block_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_url_block_list) | resource |
| [sdwan_policy_object_security_zone.policy_object_security_zone](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_security_zone) | resource |
| [sdwan_policy_object_sla_class_list.policy_object_sla_class_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_sla_class_list) | resource |
| [sdwan_policy_object_standard_community_list.policy_object_standard_community_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_standard_community_list) | resource |
| [sdwan_policy_object_tloc_list.policy_object_tloc_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_tloc_list) | resource |
| [sdwan_policy_object_unified_advanced_inspection_profile.policy_object_unified_advanced_inspection_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_unified_advanced_inspection_profile) | resource |
| [sdwan_policy_object_unified_advanced_malware_protection.policy_object_unified_advanced_malware_protection](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_unified_advanced_malware_protection) | resource |
| [sdwan_policy_object_unified_intrusion_prevention.policy_object_unified_intrusion_prevention](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_unified_intrusion_prevention) | resource |
| [sdwan_policy_object_unified_url_filtering.policy_object_unified_url_filtering](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/policy_object_unified_url_filtering) | resource |
| [sdwan_port_list_policy_object.port_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/port_list_policy_object) | resource |
| [sdwan_preferred_color_group_policy_object.preferred_color_group_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/preferred_color_group_policy_object) | resource |
| [sdwan_qos_map_policy_definition.qos_map_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/qos_map_policy_definition) | resource |
| [sdwan_region_list_policy_object.region_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/region_list_policy_object) | resource |
| [sdwan_rewrite_rule_policy_definition.rewrite_rule_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/rewrite_rule_policy_definition) | resource |
| [sdwan_route_policy_definition.route_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/route_policy_definition) | resource |
| [sdwan_scope.scope](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/scope) | resource |
| [sdwan_security_app_hosting_feature_template.security_app_hosting_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/security_app_hosting_feature_template) | resource |
| [sdwan_security_policy.security_policy](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/security_policy) | resource |
| [sdwan_send_wan_edge_list_to_controllers.send_wan_edge_list_to_controllers](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/send_wan_edge_list_to_controllers) | resource |
| [sdwan_service_appqoe_feature.service_appqoe_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_appqoe_feature) | resource |
| [sdwan_service_dhcp_server_feature.service_dhcp_server_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_dhcp_server_feature) | resource |
| [sdwan_service_dual_router_ha_feature.service_dual_router_ha_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_dual_router_ha_feature) | resource |
| [sdwan_service_feature_profile.service_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_feature_profile) | resource |
| [sdwan_service_ipv4_acl_feature.service_ipv4_acl_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_ipv4_acl_feature) | resource |
| [sdwan_service_ipv6_acl_feature.service_ipv6_acl_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_ipv6_acl_feature) | resource |
| [sdwan_service_lan_vpn_feature.service_lan_vpn_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature) | resource |
| [sdwan_service_lan_vpn_feature_associate_multicast_feature.service_lan_vpn_feature_associate_multicast_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature_associate_multicast_feature) | resource |
| [sdwan_service_lan_vpn_feature_associate_routing_bgp_feature.service_lan_vpn_feature_associate_routing_bgp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature_associate_routing_bgp_feature) | resource |
| [sdwan_service_lan_vpn_feature_associate_routing_eigrp_feature.service_lan_vpn_feature_associate_routing_eigrp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature_associate_routing_eigrp_feature) | resource |
| [sdwan_service_lan_vpn_feature_associate_routing_ospf_feature.service_lan_vpn_feature_associate_routing_ospf_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature_associate_routing_ospf_feature) | resource |
| [sdwan_service_lan_vpn_feature_associate_routing_ospfv3_ipv4_feature.service_lan_vpn_feature_associate_routing_ospfv3_ipv4_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature_associate_routing_ospfv3_ipv4_feature) | resource |
| [sdwan_service_lan_vpn_feature_associate_routing_ospfv3_ipv6_feature.service_lan_vpn_feature_associate_routing_ospfv3_ipv6_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_feature_associate_routing_ospfv3_ipv6_feature) | resource |
| [sdwan_service_lan_vpn_interface_ethernet_feature.service_lan_vpn_interface_ethernet_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_ethernet_feature) | resource |
| [sdwan_service_lan_vpn_interface_ethernet_feature.service_lan_vpn_interface_ethernet_member_link_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_ethernet_feature) | resource |
| [sdwan_service_lan_vpn_interface_ethernet_feature_associate_dhcp_server_feature.service_lan_vpn_interface_ethernet_feature_associate_dhcp_server_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_ethernet_feature_associate_dhcp_server_feature) | resource |
| [sdwan_service_lan_vpn_interface_ethernet_feature_associate_tracker_feature.service_lan_vpn_interface_ethernet_feature_associate_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_ethernet_feature_associate_tracker_feature) | resource |
| [sdwan_service_lan_vpn_interface_ethernet_feature_associate_tracker_group_feature.service_lan_vpn_interface_ethernet_feature_associate_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_ethernet_feature_associate_tracker_group_feature) | resource |
| [sdwan_service_lan_vpn_interface_gre_feature.service_lan_vpn_interface_gre_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_gre_feature) | resource |
| [sdwan_service_lan_vpn_interface_ipsec_feature.service_lan_vpn_interface_ipsec_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_ipsec_feature) | resource |
| [sdwan_service_lan_vpn_interface_svi_feature.service_lan_vpn_interface_svi_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_svi_feature) | resource |
| [sdwan_service_lan_vpn_interface_svi_feature_associate_dhcp_server_feature.service_lan_vpn_interface_svi_feature_associate_dhcp_server_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_lan_vpn_interface_svi_feature_associate_dhcp_server_feature) | resource |
| [sdwan_service_multicast_feature.service_multicast_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_multicast_feature) | resource |
| [sdwan_service_object_tracker_feature.service_object_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_object_tracker_feature) | resource |
| [sdwan_service_object_tracker_group_feature.service_object_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_object_tracker_group_feature) | resource |
| [sdwan_service_route_policy_feature.service_route_policy_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_route_policy_feature) | resource |
| [sdwan_service_routing_bgp_feature.service_routing_bgp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_routing_bgp_feature) | resource |
| [sdwan_service_routing_eigrp_feature.service_routing_eigrp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_routing_eigrp_feature) | resource |
| [sdwan_service_routing_ospf_feature.service_routing_ospf_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_routing_ospf_feature) | resource |
| [sdwan_service_routing_ospfv3_ipv4_feature.service_routing_ospfv3_ipv4_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_routing_ospfv3_ipv4_feature) | resource |
| [sdwan_service_routing_ospfv3_ipv6_feature.service_routing_ospfv3_ipv6_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_routing_ospfv3_ipv6_feature) | resource |
| [sdwan_service_switchport_feature.service_switchport_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_switchport_feature) | resource |
| [sdwan_service_tracker_feature.service_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_tracker_feature) | resource |
| [sdwan_service_tracker_group_feature.service_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/service_tracker_group_feature) | resource |
| [sdwan_sig_feature.sig_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/sig_feature) | resource |
| [sdwan_sig_security_feature_profile.sig_security_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/sig_security_feature_profile) | resource |
| [sdwan_site_list_policy_object.site_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/site_list_policy_object) | resource |
| [sdwan_sla_class_policy_object.sla_class_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/sla_class_policy_object) | resource |
| [sdwan_sse_cisco_feature.sse_cisco_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/sse_cisco_feature) | resource |
| [sdwan_sse_feature_profile.sse_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/sse_feature_profile) | resource |
| [sdwan_sse_zscaler_feature.sse_zscaler_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/sse_zscaler_feature) | resource |
| [sdwan_standard_community_list_policy_object.standard_community_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/standard_community_list_policy_object) | resource |
| [sdwan_switchport_feature_template.switchport_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/switchport_feature_template) | resource |
| [sdwan_system_aaa_feature.system_aaa_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_aaa_feature) | resource |
| [sdwan_system_banner_feature.system_banner_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_banner_feature) | resource |
| [sdwan_system_basic_feature.system_basic_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_basic_feature) | resource |
| [sdwan_system_bfd_feature.system_bfd_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_bfd_feature) | resource |
| [sdwan_system_ca_certificate_feature.system_ca_certificate_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_ca_certificate_feature) | resource |
| [sdwan_system_feature_profile.system_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_feature_profile) | resource |
| [sdwan_system_flexible_port_speed_feature.system_flexible_port_speed_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_flexible_port_speed_feature) | resource |
| [sdwan_system_global_feature.system_global_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_global_feature) | resource |
| [sdwan_system_ipv4_device_access_feature.system_ipv4_device_access_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_ipv4_device_access_feature) | resource |
| [sdwan_system_ipv6_device_access_feature.system_ipv6_device_access_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_ipv6_device_access_feature) | resource |
| [sdwan_system_logging_feature.system_logging_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_logging_feature) | resource |
| [sdwan_system_mrf_feature.system_mrf_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_mrf_feature) | resource |
| [sdwan_system_ntp_feature.system_ntp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_ntp_feature) | resource |
| [sdwan_system_omp_feature.system_omp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_omp_feature) | resource |
| [sdwan_system_performance_monitoring_feature.system_performance_monitoring_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_performance_monitoring_feature) | resource |
| [sdwan_system_security_feature.system_security_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_security_feature) | resource |
| [sdwan_system_snmp_feature.system_snmp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/system_snmp_feature) | resource |
| [sdwan_tag.tag](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/tag) | resource |
| [sdwan_tloc_list_policy_object.tloc_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/tloc_list_policy_object) | resource |
| [sdwan_topology_custom_control_feature.topology_custom_control_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/topology_custom_control_feature) | resource |
| [sdwan_topology_feature_profile.topology_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/topology_feature_profile) | resource |
| [sdwan_topology_group.topology_group](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/topology_group) | resource |
| [sdwan_topology_hub_spoke_feature.topology_hub_spoke_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/topology_hub_spoke_feature) | resource |
| [sdwan_topology_mesh_feature.topology_mesh_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/topology_mesh_feature) | resource |
| [sdwan_traffic_data_policy_definition.traffic_data_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/traffic_data_policy_definition) | resource |
| [sdwan_transport_cellular_controller_feature.transport_cellular_controller_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_cellular_controller_feature) | resource |
| [sdwan_transport_cellular_controller_feature_associate_cellular_profile_feature.transport_cellular_controller_feature_associate_cellular_profile_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_cellular_controller_feature_associate_cellular_profile_feature) | resource |
| [sdwan_transport_cellular_controller_feature_associate_gps_feature.transport_cellular_controller_feature_associate_gps_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_cellular_controller_feature_associate_gps_feature) | resource |
| [sdwan_transport_cellular_profile_feature.transport_cellular_profile_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_cellular_profile_feature) | resource |
| [sdwan_transport_feature_profile.transport_feature_profile](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_feature_profile) | resource |
| [sdwan_transport_gps_feature.transport_gps_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_gps_feature) | resource |
| [sdwan_transport_ipv4_acl_feature.transport_ipv4_acl_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_ipv4_acl_feature) | resource |
| [sdwan_transport_ipv6_acl_feature.transport_ipv6_acl_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_ipv6_acl_feature) | resource |
| [sdwan_transport_ipv6_tracker_feature.transport_ipv6_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_ipv6_tracker_feature) | resource |
| [sdwan_transport_ipv6_tracker_group_feature.transport_ipv6_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_ipv6_tracker_group_feature) | resource |
| [sdwan_transport_management_vpn_feature.transport_management_vpn_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_management_vpn_feature) | resource |
| [sdwan_transport_management_vpn_interface_ethernet_feature.transport_management_vpn_interface_ethernet_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_management_vpn_interface_ethernet_feature) | resource |
| [sdwan_transport_route_policy_feature.transport_route_policy_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_route_policy_feature) | resource |
| [sdwan_transport_routing_bgp_feature.transport_routing_bgp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_routing_bgp_feature) | resource |
| [sdwan_transport_routing_ospf_feature.transport_routing_ospf_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_routing_ospf_feature) | resource |
| [sdwan_transport_tracker_feature.transport_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_tracker_feature) | resource |
| [sdwan_transport_tracker_group_feature.transport_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_tracker_group_feature) | resource |
| [sdwan_transport_wan_vpn_feature.transport_wan_vpn_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_feature) | resource |
| [sdwan_transport_wan_vpn_feature_associate_routing_bgp_feature.transport_wan_vpn_feature_associate_routing_bgp_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_feature_associate_routing_bgp_feature) | resource |
| [sdwan_transport_wan_vpn_feature_associate_routing_ospf_feature.transport_wan_vpn_feature_associate_routing_ospf_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_feature_associate_routing_ospf_feature) | resource |
| [sdwan_transport_wan_vpn_interface_cellular_feature.transport_wan_vpn_interface_cellular_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_cellular_feature) | resource |
| [sdwan_transport_wan_vpn_interface_cellular_feature_associate_tracker_feature.transport_wan_vpn_interface_cellular_feature_associate_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_cellular_feature_associate_tracker_feature) | resource |
| [sdwan_transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature.transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_cellular_feature_associate_tracker_group_feature) | resource |
| [sdwan_transport_wan_vpn_interface_dsl_ipoe_feature.transport_wan_vpn_interface_dsl_ipoe_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_dsl_ipoe_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ethernet_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ethernet_feature.transport_wan_vpn_interface_ethernet_member_link_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ethernet_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature.transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature.transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ethernet_feature_associate_ipv6_tracker_group_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature.transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ethernet_feature_associate_tracker_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature.transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ethernet_feature_associate_tracker_group_feature) | resource |
| [sdwan_transport_wan_vpn_interface_gre_feature.transport_wan_vpn_interface_gre_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_gre_feature) | resource |
| [sdwan_transport_wan_vpn_interface_gre_feature_associate_tracker_feature.transport_wan_vpn_interface_gre_feature_associate_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_gre_feature_associate_tracker_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ipsec_feature.transport_wan_vpn_interface_ipsec_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ipsec_feature) | resource |
| [sdwan_transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature.transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/transport_wan_vpn_interface_ipsec_feature_associate_tracker_feature) | resource |
| [sdwan_vpn_interface_cellular_feature_template.vpn_interface_cellular_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/vpn_interface_cellular_feature_template) | resource |
| [sdwan_vpn_interface_ethernet_pppoe_feature_template.vpn_interface_ethernet_pppoe_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/vpn_interface_ethernet_pppoe_feature_template) | resource |
| [sdwan_vpn_interface_svi_feature_template.vpn_interface_svi_feature_template](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/vpn_interface_svi_feature_template) | resource |
| [sdwan_vpn_list_policy_object.vpn_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/vpn_list_policy_object) | resource |
| [sdwan_vpn_membership_policy_definition.vpn_membership_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/vpn_membership_policy_definition) | resource |
| [sdwan_wan_edge_certificate_validate.wan_edge_certificate_validate](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/wan_edge_certificate_validate) | resource |
| [sdwan_zone_based_firewall_policy_definition.zone_based_firewall_policy_definition](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/zone_based_firewall_policy_definition) | resource |
| [sdwan_zone_list_policy_object.zone_list_policy_object](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/resources/zone_list_policy_object) | resource |
| [terraform_data.validation](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [sdwan_application_priority_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/application_priority_feature_profile) | data source |
| [sdwan_cli_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/cli_feature_profile) | data source |
| [sdwan_configuration_group.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/configuration_group) | data source |
| [sdwan_embedded_security_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/embedded_security_feature_profile) | data source |
| [sdwan_network_hierarchy_nodes.application_priority_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/network_hierarchy_nodes) | data source |
| [sdwan_network_hierarchy_nodes.scope_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/network_hierarchy_nodes) | data source |
| [sdwan_network_hierarchy_nodes.topology_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/network_hierarchy_nodes) | data source |
| [sdwan_other_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/other_feature_profile) | data source |
| [sdwan_policy_group.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/policy_group) | data source |
| [sdwan_policy_object_class_map.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/policy_object_class_map) | data source |
| [sdwan_policy_object_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/policy_object_feature_profile) | data source |
| [sdwan_policy_object_feature_profile_parcels.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/policy_object_feature_profile_parcels) | data source |
| [sdwan_policy_object_feature_profile_parcels.system_app_list](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/policy_object_feature_profile_parcels) | data source |
| [sdwan_policy_object_feature_profile_parcels.system_data_prefix](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/policy_object_feature_profile_parcels) | data source |
| [sdwan_service_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/service_feature_profile) | data source |
| [sdwan_service_feature_profile.route_policy_lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/service_feature_profile) | data source |
| [sdwan_service_route_policy_feature.route_policy_lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/service_route_policy_feature) | data source |
| [sdwan_sig_security_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/sig_security_feature_profile) | data source |
| [sdwan_sse_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/sse_feature_profile) | data source |
| [sdwan_system_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/system_feature_profile) | data source |
| [sdwan_transport_feature_profile.lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/transport_feature_profile) | data source |
| [sdwan_transport_feature_profile.route_policy_lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/transport_feature_profile) | data source |
| [sdwan_transport_route_policy_feature.route_policy_lookup](https://registry.terraform.io/providers/CiscoDevNet/sdwan/latest/docs/data-sources/transport_route_policy_feature) | data source |

## Modules

No modules.
<!-- END_TF_DOCS -->