# Existing Azure Container Apps Environment.
# This is a Terraform description only: creating this file does not create,
# change, or import any Azure resource.
#
# Import the existing environment before considering terraform apply.
# Review the imported state and the full plan for any drift first.

resource "azurerm_container_app_environment" "cloud_monitor" {
  name                = "cloud-monitor-env-ne"
  location            = "northeurope"
  resource_group_name = azurerm_resource_group.managed.name

  log_analytics_workspace_id = azurerm_log_analytics_workspace.cloud_monitor.id

  lifecycle {
    prevent_destroy = true
  }
}
