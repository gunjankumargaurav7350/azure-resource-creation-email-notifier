variable "location" {
  type        = string
  description = "Azure region for Event Grid & notification resources."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Deployment environment."
  default     = "prod"
}

variable "notification_webhook_url" {
  type        = string
  description = "Logic App / Function webhook endpoint that dispatches resource creation emails."
  default     = "https://example.invalid/azure-resource-email-webhook"
  sensitive   = true
}
