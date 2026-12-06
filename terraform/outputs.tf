output "event_subscription_ids" {
  description = "Map of Event Grid subscription IDs."
  value       = { for k, m in module.eventgrid_notifiers : k => m.id }
}

output "vm_ids" {
  description = "Map of monitored Linux VM IDs."
  value       = { for k, m in module.linux_vms : k => m.vm_id }
}
