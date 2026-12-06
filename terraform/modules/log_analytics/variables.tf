variable "name" {
  type        = string
  description = "Log Analytics Workspace name."
}

variable "location" {
  type        = string
  description = "Azure region."
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name."
}

variable "retention_in_days" {
  type        = number
  description = "Workspace retention days."
  default     = 30
}

variable "tags" {
  type        = map(string)
  description = "Resource tags."
  default     = {}
}
