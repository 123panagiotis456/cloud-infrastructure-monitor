
resource "azurerm_user_assigned_identity" "cloud_monitor" {
  name                = "id-cloud-monitor-acr"
  resource_group_name = azurerm_resource_group.managed.name
  location            = "northeurope"

  lifecycle {
    prevent_destroy = true
  }
}
