<#
.SYNOPSIS
    Hide all Microsoft 365 Groups from the Global Address List.

.DESCRIPTION
    This script retrieves all Microsoft 365 Groups and hides them from the GAL.
    Optionally, you can hide specific groups by importing from a CSV file.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
    CSV Format: DisplayName
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$csvPath = "$HOME\groups_to_hide.csv"

Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Hide all 365 groups from GAL
$Groups = Get-UnifiedGroup -ResultSize Unlimited
Foreach ($Group in $Groups) { 
    Set-UnifiedGroup -Identity $Group.Name -HiddenFromAddressListsEnabled $true 
    Write-Host "Hidden: $($Group.DisplayName)" -ForegroundColor Green
}

# Alternatively, hide specific groups from CSV file
# Import-Csv $csvPath | ForEach-Object {
#     Set-UnifiedGroup -Identity $_.DisplayName -HiddenFromAddressListsEnabled $true
#     Write-Host "Hidden: $($_.DisplayName)" -ForegroundColor Green
# }

Disconnect-ExchangeOnline -Confirm:$false