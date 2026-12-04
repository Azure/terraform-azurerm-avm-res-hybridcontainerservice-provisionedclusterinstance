variable "custom_location_id" {
  type        = string
  description = "The ARM resource ID of the existing custom location."

  validation {
    condition     = can(provider::azapi::parse_resource_id("Microsoft.ExtendedLocation/customLocations", var.custom_location_id))
    error_message = "`custom_location_id` must be a valid custom location resource ID."
  }
}

variable "location" {
  type        = string
  description = "The Azure region of the existing Azure Local environment and the example resource group."
}

variable "logical_network_id" {
  type        = string
  description = "The ARM resource ID of the existing logical network."

  validation {
    condition     = can(provider::azapi::parse_resource_id("Microsoft.AzureStackHCI/logicalNetworks", var.logical_network_id))
    error_message = "`logical_network_id` must be a valid logical network resource ID."
  }
}

variable "ssh_public_key" {
  type        = string
  description = "The SSH public key for cluster node access. CI generates a one-run key in `pre.ps1`; local runs must provide a key."
}

variable "subscription_id" {
  type        = string
  description = "The Azure subscription ID."
}

variable "additional_nodepools" {
  type = list(object({
    name              = string
    count             = number
    enableAutoScaling = optional(bool)
    nodeTaints        = optional(list(string))
    nodeLabels        = optional(map(string))
    maxPods           = optional(number)
    osSKU             = optional(string, "CBLMariner")
    osType            = optional(string, "Linux")
    vmSize            = optional(string)
    original          = optional(bool, false)
  }))
  default = [
    {
      name    = "pool1"
      count   = 1
      os_sku  = "CBLMariner"
      os_type = "Linux"
    }
  ]
  description = "Map of agent pool configurations"
}

variable "agent_pool_profiles" {
  type = list(object({
    count             = number
    enableAutoScaling = optional(bool, false)
    nodeTaints        = optional(list(string))
    nodeLabels        = optional(map(string))
    maxPods           = optional(number)
    name              = optional(string)
    osSKU             = optional(string, "CBLMariner")
    osType            = optional(string, "Linux")
    vmSize            = optional(string)
  }))
  default = [{
    count             = 1
    enableAutoScaling = false
    nodeTaints = [
      "key1=value1:NoExecute"
    ]
    nodeLabels = {
      "nodepool" = "default"
    }
    maxPods = 30
    },
    {
      count             = 1
      enableAutoScaling = false
      nodeTaints = [
        "key2=value2:NoExecute"
      ]
      nodeLabels = {
        "nodepool" = "default"
      }
      maxPods = 30
    }
  ]
  description = "The agent pool profiles for the Kubernetes cluster."
}

variable "aks_arc_name" {
  type        = string
  default     = null
  description = "The name of the AKS Arc cluster. A name is generated when this value is omitted."
}

variable "azure_hybrid_benefit" {
  type        = string
  default     = "False"
  description = "The Azure Hybrid Benefit for the kubernetes cluster."
}

variable "control_plane_count" {
  type        = number
  default     = 1
  description = "The count of the control plane"
}

variable "control_plane_ip" {
  type        = string
  default     = null
  description = "The IP address of the control plane"
}

variable "control_plane_vm_size" {
  type        = string
  default     = "Standard_A4_v2"
  description = "The size of the control plane VM"
}

variable "enable_azure_rbac" {
  type        = bool
  default     = false
  description = "Enable Azure RBAC for the kubernetes cluster"
}

variable "enable_telemetry" {
  type        = bool
  default     = true
  description = <<DESCRIPTION
This variable controls whether or not telemetry is enabled for the module.
For more information see <https://aka.ms/avm/telemetryinfo>.
If it is set to false, then no telemetry will be collected.
DESCRIPTION
}

variable "kubernetes_version" {
  type        = string
  default     = ""
  description = "The kubernetes version"

  validation {
    condition     = var.kubernetes_version == "" || can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.kubernetes_version))
    error_message = "kubernetes_version must be in the format of 'x.y.z'"
  }
}

variable "nfs_csi_driver_enabled" {
  type        = bool
  default     = true
  description = "Enable the NFS CSI driver for the kubernetes cluster."
}

variable "rbac_admin_group_object_ids" {
  type        = list(string)
  default     = ["ed888f99-66c1-48fe-992f-030f49ba50ed"]
  description = "The object IDs of the Azure AD groups that will be granted admin access to the Kubernetes cluster."
}

variable "resource_group_name" {
  type        = string
  default     = null
  description = "The name of an existing resource group in which to deploy. When omitted, the example creates and later destroys a disposable resource group."
}

variable "smb_csi_driver_enabled" {
  type        = bool
  default     = true
  description = "Enable the SMB CSI driver for the kubernetes cluster."
}
