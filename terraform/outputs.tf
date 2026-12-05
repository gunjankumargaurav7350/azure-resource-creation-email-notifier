output "resource_group_id" {
  description = "Resource group hosting notifier components."
  value       = azurerm_resource_group.notifier.id
}

output "event_subscription_id" {
  description = "Event Grid subscription ID monitoring new resource creations."
  value       = azurerm_eventgrid_event_subscription.resource_created.id
}
