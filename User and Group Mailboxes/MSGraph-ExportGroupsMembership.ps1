<#
.SYNOPSIS
    Export user group memberships and SharePoint sites to CSV.

.DESCRIPTION
    This script retrieves all groups a user is a member of and exports them to CSV.
    For Microsoft 365 Groups, it attempts to retrieve the associated SharePoint site URL.

.NOTES
    Requires: Microsoft.Graph PowerShell SDK
    Permissions: User.Read.All, Group.Read.All, Directory.Read.All
#>

# Configuration variables - update before running
$userUPN = "user@contoso.com"
$outputCsv = "$HOME\UserGroupsAndSites.csv"

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
Connect-MgGraph -Scopes "User.Read.All", "Group.Read.All", "Directory.Read.All"

# Get the user object
$user = Get-MgUser -UserId $userUPN

if (-not $user) {
    Write-Host "User $userUPN not found." -ForegroundColor Red
    exit
}

# Collect results
$results = @()

# Get groups the user is a member of
Write-Host "Retrieving group memberships for $userUPN..." -ForegroundColor Cyan
$groups = Get-MgUserMemberOf -UserId $user.Id -All

foreach ($grp in $groups) {
    if ($grp.AdditionalProperties['@odata.type'] -eq "#microsoft.graph.group") {
        $isUnified = $grp.GroupTypes -contains "Unified"

        # Try to get SharePoint site for Unified (M365) Groups
        $spSite = ""
        if ($isUnified) {
            try {
                $site = Get-MgGroupDrive -GroupId $grp.Id -ErrorAction SilentlyContinue
                if ($site.AdditionalProperties["webUrl"]) {
                    $spSite = $site.AdditionalProperties["webUrl"]
                }
            }
            catch {
                $spSite = ""
            }
        }

        $results += [PSCustomObject]@{
            UserUPN        = $userUPN
            GroupName      = $grp.DisplayName
            GroupEmail     = $grp.Mail
            GroupType      = if ($isUnified) { "Microsoft 365 Group" } else { "Security/Distribution Group" }
            SharePointSite = $spSite
        }
    }
}

# Export results
if ($results.Count -gt 0) {
    $results | Export-Csv -Path $outputCsv -NoTypeInformation -Encoding UTF8
    Write-Host "Export complete. File saved to: $outputCsv" -ForegroundColor Green
}
else {
    Write-Host "No group memberships found for $userUPN" -ForegroundColor Yellow
}

# Disconnect
Disconnect-MgGraph