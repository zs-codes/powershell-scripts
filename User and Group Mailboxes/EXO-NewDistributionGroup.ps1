<#
.SYNOPSIS
    Create a new distribution group with specific settings.

.DESCRIPTION
    This script creates a distribution group with closed membership,
    meaning only owners can add or remove members.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$name = "Team Name"
$displayName = "Team Name"
$owner = "owner@contoso.com"
$email = "team@contoso.com"
$alias = "team"

Connect-ExchangeOnline -UserPrincipalName $adminUPN

New-DistributionGroup -Name $name -DisplayName $displayName -ManagedBy $owner -MemberDepartRestriction Closed -MemberJoinRestriction Closed -PrimarySmtpAddress $email -Alias $alias

Write-Host "Distribution group created successfully" -ForegroundColor Green

Disconnect-ExchangeOnline -Confirm:$false