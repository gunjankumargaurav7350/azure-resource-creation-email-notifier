<#
.SYNOPSIS
    Parses newly created Terraform/Azure resources and sends an HTML email report.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$PlanJsonPath,
    [string]$SmtpServer = $env:SMTP_SERVER,
    [int]$SmtpPort = 587,
    [string]$SmtpUser = $env:SMTP_USER,
    [string]$SmtpPassword = $env:SMTP_PASSWORD,
    [string]$EmailTo = $env:NOTIFY_EMAIL_TO,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$parsedJson = node "$PSScriptRoot/parse-tf-plan.js" "$PlanJsonPath" | ConvertFrom-Json
if ($parsedJson.count -eq 0) {
    Write-Host "[INFO] No newly created resources found in $PlanJsonPath."
    exit 0
}

$rows = foreach ($res in $parsedJson.created) {
    $tagsText = ($res.tags.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ", "
    "<tr><td>$($res.address)</td><td>$($res.type)</td><td>$($res.name)</td><td>$($res.resourceGroup)</td><td>$($res.location)</td><td>$tagsText</td></tr>"
}

$html = @"
<html><body>
<h2>New Azure Resources Provisioned ($($parsedJson.count))</h2>
<table border="1" cellpadding="6" cellspacing="0">
  <tr><th>Address</th><th>Type</th><th>Name</th><th>Resource Group</th><th>Location</th><th>Tags</th></tr>
  $($rows -join "`n  ")
</table>
<p>Generated at $(Get-Date -Format 'u')</p>
</body></html>
"@

if ($DryRun -or [string]::IsNullOrWhiteSpace($SmtpServer) -or [string]::IsNullOrWhiteSpace($EmailTo)) {
    Write-Host "[DRY-RUN] Email report generated for $($parsedJson.count) created resource(s):"
    Write-Host $html
    exit 0
}

$msg = New-Object System.Net.Mail.MailMessage
$msg.From = if ($SmtpUser) { $SmtpUser } else { "azure-notifier@automation.local" }
$msg.To.Add($EmailTo)
$msg.Subject = "[Azure Inventory] $($parsedJson.count) New Resource(s) Created"
$msg.IsBodyHtml = $true
$msg.Body = $html

$client = New-Object System.Net.Mail.SmtpClient($SmtpServer, $SmtpPort)
$client.EnableSsl = $true
if ($SmtpUser -and $SmtpPassword) {
    $client.Credentials = New-Object System.Net.NetworkCredential($SmtpUser, $SmtpPassword)
}
$client.Send($msg)
Write-Host "[OK] Email notification sent to $EmailTo."
