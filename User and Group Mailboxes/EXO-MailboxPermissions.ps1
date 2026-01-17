<#
.SYNOPSIS
    Manage mailbox delegation permissions.

.DESCRIPTION
    This script provides examples for managing mailbox permissions:
    - Add/Remove Full Access permissions
    - Add Send As permissions
    - Export delegation permissions to CSV

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$sharedMailbox = "shared@contoso.com"
$users = @(
    "user1@contoso.com",
    "user2@contoso.com"
)

Connect-ExchangeOnline -UserPrincipalName $adminUPN

# --- EXAMPLE OPERATIONS (uncomment as needed) ---

# Get mailboxes matching a pattern
# $mailboxes = Get-Mailbox -Filter "DisplayName -like '*Sales*'" | Select-Object DisplayName

# Remove Full Access permission
# Remove-MailboxPermission -Identity $sharedMailbox -User "user@contoso.com" -AccessRights FullAccess -Confirm:$false

# Grant Full Access permission to multiple users
# foreach ($user in $users) {
#     Add-MailboxPermission -Identity $sharedMailbox -User $user -AccessRights FullAccess -InheritanceType All
#     Write-Host "Added Full Access for $user to $sharedMailbox" -ForegroundColor Green
# }

# Grant Send As permission
# Add-RecipientPermission -Identity $sharedMailbox -Trustee $users[0] -AccessRights SendAs -Confirm:$false

# Export delegation permissions for all shared mailboxes
# Get-Mailbox -RecipientTypeDetails SharedMailbox -ResultSize Unlimited | 
#     Get-MailboxPermission | 
#     Select-Object Identity, User, AccessRights | 
#     Where-Object { $_.User -like "*@*" } | 
#     Export-Csv -Path "$HOME\MailboxPermissions.csv" -NoTypeInformation

# Add Full Access for specific users to a shared mailbox
foreach ($user in $users) {
    Add-MailboxPermission -Identity $sharedMailbox -User $user -AccessRights FullAccess -InheritanceType All
    Write-Host "Added $user to $sharedMailbox with Full Access permissions" -ForegroundColor Green
}

Disconnect-ExchangeOnline -Confirm:$false