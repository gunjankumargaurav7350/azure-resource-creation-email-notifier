# High-Level Design — Azure Resource Creation Email Notifier

## Context
In multi-team Azure subscriptions, new resources often appear without the FinOps or security team noticing until the end-of-month invoice. Relying solely on CI/CD notifications misses Portal or CLI deployments, while relying solely on Activity Logs lacks pre-apply Terraform context.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Design Choices
1. **Dual Capture Model:** Terraform deploys a subscription-scoped `azurerm_eventgrid_event_subscription` for live ARM `ResourceWriteSuccess` events, while CI pipelines run `parse-tf-plan.js` against JSON plan artifacts so Terraform deployments get an immediate human-readable HTML breakdown.
2. **Noise Filtering:** The Event Grid subscription uses an `advanced_filter` (`string_not_contains` on `Microsoft.Resources/deployments/validate`) so dry-run ARM validations do not spam mailboxes.
3. **Delivery Reliability:** Event Grid retry policy is configured for `max_delivery_attempts = 10` and `event_time_to_live = 1440` minutes, and the webhook URL variable is marked `sensitive = true`.
