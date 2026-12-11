resource "azurerm_log_analytics_workspace" "cloud_monitor" {
  name                = "workspace-rgcloudmonitordevcuVU"
  location            = "northeurope"
  resource_group_name = azurerm_resource_group.managed.name

  sku               = "PerGB2018"
  retention_in_days = 30

  lifecycle {
    prevent_destroy = true
  }
}
