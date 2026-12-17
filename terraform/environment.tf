
resource "azurerm_container_app_environment" "cloud_monitor" {
  name                = "cloud-monitor-env-ne"
  location            = "northeurope"
  resource_group_name = azurerm_resource_group.managed.name

  log_analytics_workspace_id = azurerm_log_analytics_workspace.cloud_monitor.id

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }

  lifecycle {
    prevent_destroy = true
  }
}

