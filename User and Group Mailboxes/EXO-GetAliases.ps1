<#
.SYNOPSIS
    Export all email aliases for mailboxes matching a specific domain.

.DESCRIPTION
    This script retrieves all mailboxes and exports their SMTP aliases
    that match the specified domain to a CSV file.

.PARAMETER searchDomain
    The domain to search for in aliases (default: contoso.com)

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or View-Only Recipients
#>

param(
    [Parameter(Mandatory = $false)]
    [string]$searchDomain = "contoso.com"
)

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$exportPath = "$HOME\Aliases_$($searchDomain.Split('.')[0]).csv"

# Connect to Exchange Online
Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Get all mailboxes and their email addresses
$mailboxes = Get-Mailbox -ResultSize Unlimited

# Initialize an array to store the results
$results = @()

# Loop through each mailbox
foreach ($mailbox in $mailboxes) {
    # Get all email addresses for the mailbox
    $emailAddresses = $mailbox.EmailAddresses

    # Filter for SMTP aliases with the specified domain
    $domainAliases = $emailAddresses | Where-Object { $_ -clike "smtp:*@$searchDomain" }

    # If there are matching aliases, add them to the results
    if ($domainAliases) {
        foreach ($alias in $domainAliases) {
            $results += [PSCustomObject]@{
                Mailbox = $mailbox.PrimarySmtpAddress
                Alias   = ($alias -split ":")[1]
            }
        }
    }
}

# Export the results to a CSV file
$results | Export-Csv -Path $exportPath -NoTypeInformation

# Disconnect from Exchange Online
Disconnect-ExchangeOnline -Confirm:$false

Write-Host "Export complete. Results saved to $exportPath"