<#
.SYNOPSIS
    Create a new distribution list and add members.

.DESCRIPTION
    This script creates a new distribution group with specified members.
    Useful for quickly setting up team distribution lists.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$teamName = "Team Name"
$distributionListAlias = "team.alias"
$distributionListEmail = "team.alias@contoso.com"

# Members to add
$members = @(
    "user1@contoso.com",
    "user2@contoso.com",
    "user3@contoso.com"
)

Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Create distribution list
try {
    New-DistributionGroup -Name $teamName -Alias $distributionListAlias -PrimarySmtpAddress $distributionListEmail -Type Distribution -ErrorAction Stop
    Write-Host "Distribution list created successfully" -ForegroundColor Green
}
catch {
    Write-Host "Failed to create distribution list: $_" -ForegroundColor Red
    Disconnect-ExchangeOnline -Confirm:$false
    exit
}

# Add members
foreach ($member in $members) {
    try {
        Add-DistributionGroupMember -Identity $distributionListEmail -Member $member -ErrorAction Stop
        Write-Host "Added: $member" -ForegroundColor Green
    }
    catch {
        Write-Host "Failed to add: $member" -ForegroundColor Red
    }
}

Write-Host "Done!"

Disconnect-ExchangeOnline -Confirm:$false