data "azurerm_subscription" "current" {}

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = each.value.tags
}

module "log_analytics" {
  source   = "./modules/log_analytics"
  for_each = var.workspaces

  name                = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  retention_in_days   = each.value.retention_in_days
  tags                = { Environment = "prod", ManagedBy = "Terraform" }
}

module "networks" {
  source   = "./modules/network"
  for_each = var.virtual_networks

  vnet_name           = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  tags                = { Environment = "prod", ManagedBy = "Terraform" }
}

module "linux_vms" {
  source   = "./modules/linux_vm"
  for_each = var.virtual_machines

  vm_name             = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  subnet_id           = module.networks[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  size                = each.value.size
  tags                = { Environment = "prod", ManagedBy = "Terraform" }
}

module "eventgrid_notifiers" {
  source   = "./modules/eventgrid_notifier"
  for_each = var.event_subscriptions

  subscription_name  = each.key
  subscription_scope = data.azurerm_subscription.current.id
  webhook_url        = var.notification_webhook_url
}
