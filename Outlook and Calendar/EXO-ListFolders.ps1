<#
.SYNOPSIS
    List all calendar folders for a mailbox.

.DESCRIPTION
    This script retrieves and displays all calendar folders for a specified user.
    Useful for troubleshooting calendar issues or reviewing folder structure.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or View-Only Recipients
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$targetUser = "user@contoso.com"


# Connect to Exchange Online
Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Get all calendar folders for the affected user
$folders = Get-MailboxFolderStatistics -Identity $targetUser -FolderScope Calendar

# Display all calendar folders (for review)
Write-Host "All calendar folders found:" -ForegroundColor Green
$folders | Select-Object Name, FolderPath, FolderType | Format-Table

Write-Host "Disconnecting from Exchange Online..." -ForegroundColor Cyan
Disconnect-ExchangeOnline -Confirm:$false