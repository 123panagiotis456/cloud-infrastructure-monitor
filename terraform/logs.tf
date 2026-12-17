
resource "azurerm_log_analytics_workspace" "cloud_monitor" {
  name                = "workspace-rgcloudmonitordevcuVU"
  location            = "northeurope"
  resource_group_name = azurerm_resource_group.managed.name

  sku               = "PerGB2018"
  retention_in_days = 30


  lifecycle {
    prevent_destroy = true

    # Temporary: local authentication is managed outside Terraform.
    ignore_changes = [
      local_authentication_enabled
    ]
  }

}
