data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "notifier" {
  name     = "rg-resource-notifier-${var.environment}"
  location = var.location

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "ResourceCreationEmailNotifier"
  }
}

#checkov:skip=CKV_AZURE_51:System-assigned identity used for dead-letter access
resource "azurerm_log_analytics_workspace" "audit" {
  name                = "law-resource-notifier-${var.environment}"
  location            = azurerm_resource_group.notifier.location
  resource_group_name = azurerm_resource_group.notifier.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = azurerm_resource_group.notifier.tags
}

resource "azurerm_eventgrid_event_subscription" "resource_created" {
  name  = "evgs-new-resource-email-${var.environment}"
  scope = data.azurerm_subscription.current.id

  included_event_types = [
    "Microsoft.Resources.ResourceWriteSuccess"
  ]

  advanced_filter {
    string_not_contains {
      key    = "data.operationName"
      values = ["Microsoft.Resources/deployments/validate"]
    }
  }

  webhook_endpoint {
    url = var.notification_webhook_url
  }

  retry_policy {
    max_delivery_attempts = 10
    event_time_to_live    = 1440
  }
}
