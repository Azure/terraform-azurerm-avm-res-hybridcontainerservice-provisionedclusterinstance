terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.12"
    }
  }
}

data "azapi_resource" "resource_group" {
  count = var.resource_group_name != null ? 1 : 0

  name                   = var.resource_group_name
  parent_id              = "/subscriptions/${var.subscription_id}"
  type                   = "Microsoft.Resources/resourceGroups@2024-03-01"
  response_export_values = []
}

resource "azapi_resource" "resource_group" {
  count = var.resource_group_name == null ? 1 : 0

  location               = var.location
  name                   = local.resource_group_name
  parent_id              = "/subscriptions/${var.subscription_id}"
  type                   = "Microsoft.Resources/resourceGroups@2024-03-01"
  body                   = {}
  response_export_values = []
}

resource "terraform_data" "suffix" {}

module "test" {
  source = "../.."

  agent_pool_profiles         = var.agent_pool_profiles
  custom_location_id          = var.custom_location_id
  location                    = var.location
  logical_network_id          = var.logical_network_id
  name                        = local.aks_arc_name
  resource_group_id           = local.resource_group_id
  additional_nodepools        = var.additional_nodepools
  azure_hybrid_benefit        = var.azure_hybrid_benefit
  control_plane_count         = var.control_plane_count
  control_plane_ip            = var.control_plane_ip
  control_plane_vm_size       = var.control_plane_vm_size
  enable_azure_rbac           = var.enable_azure_rbac
  enable_telemetry            = var.enable_telemetry # see variables.tf
  kubernetes_version          = var.kubernetes_version
  nfs_csi_driver_enabled      = var.nfs_csi_driver_enabled
  rbac_admin_group_object_ids = var.rbac_admin_group_object_ids
  smb_csi_driver_enabled      = var.smb_csi_driver_enabled
  ssh_public_key              = var.ssh_public_key
}
