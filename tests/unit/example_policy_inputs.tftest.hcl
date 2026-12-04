mock_provider "azapi" {
  alias = "mock"

  mock_resource "azapi_resource" {
    defaults = {
      id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test/providers/Microsoft.HybridContainerService/provisionedClusterInstances/test"
      tags = {}
    }
  }

  mock_data "azapi_client_config" {
    defaults = {
      subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000"
    }
  }
}

mock_provider "azurerm" {
  alias = "mock"

  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "00000000-0000-0000-0000-000000000001"
    }
  }
}

mock_provider "terraform" {
  alias = "mock"
}

mock_provider "tls" {
  alias = "mock"
}

override_data {
  target = data.azapi_resource.resource_group

  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/policy-only-rg"
  }
}

override_resource {
  target = azapi_resource.resource_group

  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/generated"
  }
}

run "uses_projected_ids_and_existing_resource_group" {
  command = plan

  module {
    source = "./examples/default"
  }

  providers = {
    azapi     = azapi.mock
    azurerm   = azurerm.mock
    terraform = terraform.mock
    tls       = tls.mock
  }

  variables {
    location            = "eastus"
    aks_arc_name        = "policy-only-cluster"
    resource_group_name = "policy-only-rg"
    subscription_id     = "00000000-0000-0000-0000-000000000000"
    custom_location_id  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/policy-only-rg/providers/Microsoft.ExtendedLocation/customLocations/policy-only"
    logical_network_id  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/policy-only-rg/providers/Microsoft.AzureStackHCI/logicalNetworks/policy-only"
    ssh_public_key      = "ssh-rsa mocked-policy-key"
    enable_telemetry    = false
  }

  assert {
    condition = (
      length(data.azapi_resource.resource_group) == 1 &&
      length(azapi_resource.resource_group) == 0 &&
      local.resource_group_id == data.azapi_resource.resource_group[0].id &&
      module.test.rsa_private_key == ""
    )
    error_message = "Projected fixture inputs and an existing deployment group must remain outside example-owned cleanup."
  }
}

run "creates_disposable_resource_group_without_fixture_writes" {
  command = plan

  module {
    source = "./examples/default"
  }

  providers = {
    azapi     = azapi.mock
    azurerm   = azurerm.mock
    terraform = terraform.mock
    tls       = tls.mock
  }

  variables {
    location           = "eastus"
    subscription_id    = "00000000-0000-0000-0000-000000000000"
    custom_location_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/fixture/providers/Microsoft.ExtendedLocation/customLocations/fixture"
    logical_network_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/fixture/providers/Microsoft.AzureStackHCI/logicalNetworks/fixture"
    enable_telemetry   = false
    ssh_public_key     = "ssh-rsa mocked-policy-key"
  }

  assert {
    condition = (
      length(data.azapi_resource.resource_group) == 0 &&
      length(azapi_resource.resource_group) == 1 &&
      var.resource_group_name == null &&
      module.test.rsa_private_key == ""
    )
    error_message = "Shared fixture use must create an example-owned resource group without requiring fixture Key Vault access."
  }
}
