<#
.SYNOPSIS
    Control whether copies of "Send on Behalf" messages appear in Sent Items.

.DESCRIPTION
    This script enables or disables the feature that saves copies of messages 
    sent on behalf of a shared mailbox to the user's Sent Items folder.
    
    Set to $false: No copy saved in user's Sent Items
    Set to $true: Copy saved in user's Sent Items

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$targetMailbox = "sharedmailbox@contoso.com"
$enableCopy = $false  # Set to $true to enable, $false to disable

Connect-ExchangeOnline -UserPrincipalName $adminUPN
 
Set-Mailbox -Identity $targetMailbox -MessageCopyForSendOnBehalfEnabled $enableCopy

Write-Host "Message copy for Send on Behalf set to: $enableCopy" -ForegroundColor Green
 
Disconnect-ExchangeOnline -Confirm:$false