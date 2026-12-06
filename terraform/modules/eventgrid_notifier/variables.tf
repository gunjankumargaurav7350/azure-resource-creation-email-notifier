variable "subscription_scope" {
  type        = string
  description = "Azure Subscription scope ID."
}

variable "subscription_name" {
  type        = string
  description = "Event Grid subscription resource name."
}

variable "webhook_url" {
  type        = string
  description = "Logic App / webhook endpoint for email delivery."
  sensitive   = true
}
