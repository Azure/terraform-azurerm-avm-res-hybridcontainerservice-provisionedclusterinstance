locals {
  aks_arc_name      = var.aks_arc_name != null ? var.aks_arc_name : "aks-${local.deployment_suffix}"
  deployment_suffix = substr(terraform_data.suffix.id, 0, 8)
  resource_group_id = var.resource_group_name != null ? data.azapi_resource.resource_group[0].id : azapi_resource.resource_group[0].id
  resource_group_name = coalesce(
    var.resource_group_name,
    "dep-avm-hci-${local.deployment_suffix}",
  )
}
