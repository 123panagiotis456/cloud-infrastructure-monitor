
resource "azurerm_container_app" "cloud_monitor" {

  name                         = "cloud-monitor-app"
  resource_group_name          = azurerm_resource_group.managed.name
  container_app_environment_id = azurerm_container_app_environment.cloud_monitor.id

  revision_mode          = "Single"
  max_inactive_revisions = 100
  workload_profile_name  = "Consumption"

  identity {
    type = "UserAssigned"

    identity_ids = [
      azurerm_user_assigned_identity.cloud_monitor.id
    ]
  }


  registry {
    server = azurerm_container_registry.cloud_monitor.login_server

    identity = replace(
      azurerm_user_assigned_identity.cloud_monitor.id,
      "/resourceGroups/",
      "/resourcegroups/"
    )
  }


  template {
    min_replicas = 0
    max_replicas = 1

    container {
      name   = "cloud-monitor-app"
      image  = "ca7a35924b05acr.azurecr.io/cloud-monitor:1.0"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled           = true
    target_port                = 8000
    allow_insecure_connections = false
    transport                  = "auto"
    client_certificate_mode    = "ignore"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  depends_on = [
    azurerm_role_assignment.acr_pull
  ]



  lifecycle {
    prevent_destroy = true

    # Authentication secrets are managed separately in Azure.
    # Registry identity casing differs between Azure and Terraform.
    ignore_changes = [
      secret,
      registry[0].identity
    ]
  }


}

