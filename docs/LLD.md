# Low-Level Design — Azure Resource Creation Email Notifier

## Parent Input Maps (`terraform/variables.tf`)
- `var.resource_groups`, `var.workspaces`, `var.virtual_networks`, `var.virtual_machines`, `var.event_subscriptions` (`map(object(...))`)

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/log_analytics` | `azurerm_log_analytics_workspace` | `id` |
| `modules/network` | `azurerm_virtual_network`, `azurerm_subnet` | `vnet_id`, `subnet_ids` |
| `modules/linux_vm` | `azurerm_network_interface`, `azurerm_linux_virtual_machine` (Ubuntu 22.04 LTS Gen2) | `vm_id`, `private_ip_address` |
| `modules/eventgrid_notifier` | `azurerm_eventgrid_event_subscription` | `id` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant P as Parent (terraform/)
    participant EG as modules/eventgrid_notifier
    participant JS as parse-tf-plan.js
    participant PS as Send-ResourceEmailReport.ps1
    P->>EG: Deploy Event Grid subscription via for_each
    JS->>PS: Pass newly created resources JSON
    PS-->>PS: Render HTML report / Send SMTP mail
```
