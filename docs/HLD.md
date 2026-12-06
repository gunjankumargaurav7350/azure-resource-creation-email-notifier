# High-Level Design — Azure Resource Creation Email Notifier

## Overview
Subscription-level Event Grid resource-creation alerting paired with a Terraform plan JSON HTML email reporter across modular Azure workloads.

## Parent & Child Module Architecture
The root `terraform/` directory acts strictly as the **Parent (Composition) Layer**, iterating over typed `map(object(...))` input variables using `for_each` to invoke focused **Child Modules** under `terraform/modules/`.

```mermaid
flowchart LR
    P["Parent (terraform/)"] -->|"for_each"| RG["modules/resource_group"]
    P -->|"for_each"| EG["modules/eventgrid_notifier"]
    P -->|"for_each"| VM["modules/linux_vm (Ubuntu 22.04 LTS)"]
    EG --> WH["Webhook / SMTP Emailer"]
```

## Why Parent/Child Modules with `for_each` + `map`?
1. **No Index-Shift Destruction:** Unlike `count`, removing a middle key from a `map(object(...))` only destroys that specific resource key without cascading replacements across sibling resources.
2. **Clear Ownership Boundaries:** Child modules own single-domain Azure resources and validation constraints, while the Parent layer wires cross-module dependencies (e.g., passing `module.resource_groups[each.value.rg_key].name` or `module.networks[each.value.vnet_key].subnet_ids`).
3. **Cross-Region VM Image Safety:** Where Linux VMs are provisioned, child module `modules/linux_vm` uses the verified multi-region Marketplace image `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5`, ensuring availability across regions regardless of cost tier.
