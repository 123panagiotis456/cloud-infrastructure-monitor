
data "azurerm_resource_group" "cloud_monitor" {
  name = "rg-cloud-monitor-dev"
}

resource "azurerm_resource_group" "managed" {
  name     = "rg-cloud-monitor-dev"
  location = "westeurope"

  lifecycle {
    prevent_destroy = true
  }
}

output "resource_group_name" {
  value = data.azurerm_resource_group.cloud_monitor.name
}

output "resource_group_location" {
  value = data.azurerm_resource_group.cloud_monitor.location
}
