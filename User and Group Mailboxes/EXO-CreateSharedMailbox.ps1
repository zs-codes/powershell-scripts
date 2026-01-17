<#
.SYNOPSIS
    Create a shared mailbox with aliases and permissions.

.DESCRIPTION
    This script creates a new shared mailbox, adds email aliases,
    and grants Full Access and Send As permissions to specified users.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"

# Shared mailbox details
$mailboxName = "Team Mailbox"
$mailboxDisplayName = "Team Shared Mailbox"
$mailboxEmail = "team@contoso.com"

# Email aliases to add
$aliases = @(
    "team.alias1@contoso.com",
    "team.alias2@contoso.com"
)

# Users to grant permissions
$users = @(
    "user1@contoso.com",
    "user2@contoso.com"
)

Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Create the shared mailbox
Write-Host "Creating shared mailbox: $mailboxEmail" -ForegroundColor Cyan
New-Mailbox -Shared -Name $mailboxName -DisplayName $mailboxDisplayName -PrimarySmtpAddress $mailboxEmail

# Add aliases
Write-Host "`nAdding aliases..." -ForegroundColor Cyan
foreach ($alias in $aliases) {
    Set-Mailbox -Identity $mailboxEmail -EmailAddresses @{add = "smtp:$alias" }
    Write-Host "✓ Added alias: $alias" -ForegroundColor Green
}

# Grant permissions
Write-Host "`nGranting permissions..." -ForegroundColor Cyan
foreach ($user in $users) {
    Add-MailboxPermission -Identity $mailboxEmail -User $user -AccessRights FullAccess -InheritanceType All
    Add-RecipientPermission -Identity $mailboxEmail -Trustee $user -AccessRights SendAs -Confirm:$false
    Write-Host "✓ Granted Full Access and Send As to: $user" -ForegroundColor Green
}

# Verify mailbox settings
Write-Host "`n=== Mailbox Settings ===" -ForegroundColor Cyan
Get-Mailbox -Identity $mailboxEmail | Format-List Name, DisplayName, PrimarySmtpAddress, EmailAddresses

# Verify permissions
Write-Host "`n=== Full Access Permissions ===" -ForegroundColor Cyan
Get-MailboxPermission -Identity $mailboxEmail | Where-Object { $_.User -like "*@contoso.com" } | Format-Table User, AccessRights

Write-Host "`n=== Send As Permissions ===" -ForegroundColor Cyan
Get-RecipientPermission -Identity $mailboxEmail | Where-Object { $_.Trustee -like "*@contoso.com" } | Format-Table Trustee, AccessRights

Disconnect-ExchangeOnline -Confirm:$false

Write-Host "`nDone!" -ForegroundColor Green