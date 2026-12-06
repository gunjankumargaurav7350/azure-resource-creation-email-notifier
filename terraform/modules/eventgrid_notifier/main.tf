resource "azurerm_eventgrid_event_subscription" "this" {
  name  = var.subscription_name
  scope = var.subscription_scope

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
    url = var.webhook_url
  }

  retry_policy {
    max_delivery_attempts = 10
    event_time_to_live    = 1440
  }
}
