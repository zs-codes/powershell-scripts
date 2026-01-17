<#
.SYNOPSIS
    Add email aliases to shared mailboxes from a CSV file.

.DESCRIPTION
    This script imports a CSV file with shared mailbox addresses and their aliases,
    then adds the aliases to the respective mailboxes.
    
    CSV Format:
    sharedMailbox,smtpAlias
    sales@contoso.com,smtp:sales.team@contoso.com
    support@contoso.com,smtp:helpdesk@contoso.com

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$csvPath = "$HOME\aliases.csv"

Connect-ExchangeOnline -UserPrincipalName $adminUPN

$mailboxes = Import-Csv $csvPath

foreach ($mailbox in $mailboxes) {
    try {
        # Ensure SMTP prefix exists
        $alias = $mailbox.smtpAlias
        if ($alias -notmatch "^smtp:" -and $alias -notmatch "^SMTP:") {
            $alias = "smtp:$alias"
        }
        
        Set-Mailbox -Identity $mailbox.sharedMailbox -EmailAddresses @{Add = $alias } -ErrorAction Stop
        Write-Host "✓ Added alias $alias to $($mailbox.sharedMailbox)" -ForegroundColor Green
    }
    catch {
        Write-Warning "✗ Failed to add alias to $($mailbox.sharedMailbox): $_"
    }
}

Disconnect-ExchangeOnline -Confirm:$false
Write-Host "`nScript completed." -ForegroundColor Cyan