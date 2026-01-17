<#
.SYNOPSIS
    Export distribution group members to CSV.

.DESCRIPTION
    This script exports the email addresses of all members of a specified
    distribution group to a CSV file.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or View-Only Recipients
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$groupIdentity = "team@contoso.com"
$exportPath = "$HOME\DL_Members.csv"

# Connect to Exchange Online
Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Get members of the distribution group and export
Get-DistributionGroupMember -Identity $groupIdentity | 
Select-Object PrimarySmtpAddress | 
Export-Csv -Path $exportPath -NoTypeInformation

# Disconnect from Exchange Online
Disconnect-ExchangeOnline -Confirm:$false

Write-Host "Members exported to $exportPath" -ForegroundColor Green