
resource "azurerm_container_registry" "cloud_monitor" {
  name                = "ca7a35924b05acr"
  resource_group_name = azurerm_resource_group.managed.name
  location            = "northeurope"

  sku                           = "Basic"
  admin_enabled                 = true
  public_network_access_enabled = true

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}
