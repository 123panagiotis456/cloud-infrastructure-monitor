
resource "azurerm_role_assignment" "acr_pull" {
  scope                = azurerm_container_registry.cloud_monitor.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.cloud_monitor.principal_id

  lifecycle {
    prevent_destroy = true
  }
}
