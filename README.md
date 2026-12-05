# Azure New Resource Creation Email Notifier

Automatically sends an **HTML email with complete resource details** whenever any new Azure resource is created — combining:
1. **Azure Event Grid Subscription** (`Microsoft.Resources.ResourceWriteSuccess`) deployed via Terraform to capture real-time resource creations across the subscription (Portal, CLI, ARM, or Terraform).
2. **CI/CD Terraform Plan/Apply Parser (`parse-tf-plan.js` + `Send-ResourceEmailReport.ps1`)** that extracts every newly created resource (`actions: ["create"]`), formats resource type, name, location, tags, and subscription, and emails stakeholders via SMTP.

## Architecture
```
[ New Azure Resource Created (Portal / CLI / Terraform) ]
           |
           +--> [ Azure Event Grid System Topic ] ---> [ Webhook / Logic App / Email ]
           |
           `--> [ Terraform Plan JSON Parser ] ---> [ HTML Email Report via SMTP ]
```

## Local Test
```powershell
node scripts/parse-tf-plan.js tests/sample-plan.json
pwsh ./scripts/Send-ResourceEmailReport.ps1 -PlanJsonPath tests/sample-plan.json -DryRun
```
