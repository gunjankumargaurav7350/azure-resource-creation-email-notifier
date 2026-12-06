variable "location" {
  type        = string
  description = "Default Azure region."
  default     = "centralindia"
}

variable "notification_webhook_url" {
  type        = string
  description = "Webhook endpoint receiving Event Grid resource creation events."
  default     = "https://example.invalid/azure-resource-email-webhook"
  sensitive   = true
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
    tags     = optional(map(string), {})
  }))
  description = "Map of Resource Groups."
  default = {
    "rg-resource-notifier-prod" = {
      location = "centralindia"
      tags     = { Environment = "prod", Purpose = "ResourceCreationEmailNotifier" }
    }
  }
}

variable "workspaces" {
  type = map(object({
    resource_group_key = string
    retention_in_days  = optional(number, 30)
  }))
  description = "Map of Log Analytics Workspaces."
  default = {
    "law-resource-notifier-prod" = {
      resource_group_key = "rg-resource-notifier-prod"
    }
  }
}

variable "event_subscriptions" {
  type = map(object({
    exclude_validation = optional(bool, true)
  }))
  description = "Map of Event Grid resource-creation subscriptions."
  default = {
    "evgs-new-resource-email-prod" = {}
  }
}

variable "virtual_networks" {
  type = map(object({
    resource_group_key = string
    address_space      = list(string)
    subnets = map(object({
      address_prefixes = list(string)
    }))
  }))
  description = "Map of Virtual Networks for monitored compute workloads."
  default = {
    "vnet-monitored-prod" = {
      resource_group_key = "rg-resource-notifier-prod"
      address_space      = ["10.30.0.0/16"]
      subnets = {
        "snet-workload" = { address_prefixes = ["10.30.1.0/24"] }
      }
    }
  }
}

variable "virtual_machines" {
  type = map(object({
    resource_group_key = string
    vnet_key           = string
    subnet_name        = string
    size               = optional(string, "Standard_D2s_v5")
  }))
  description = "Map of sample Linux VMs monitored by resource creation alerts."
  default = {
    "vm-notifier-test-01" = {
      resource_group_key = "rg-resource-notifier-prod"
      vnet_key           = "vnet-monitored-prod"
      subnet_name        = "snet-workload"
    }
  }
}
