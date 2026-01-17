<#
.SYNOPSIS
    Export distribution list members to CSV.

.DESCRIPTION
    This script retrieves members from multiple distribution lists
    and exports them to a single CSV file with timestamp.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or View-Only Recipients
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$exportDir = "$HOME\DL_Exports"

# Distribution lists to export
$distributionLists = @(
    "team1@contoso.com",
    "team2@contoso.com",
    "team3@contoso.com"
)

# Connect to Exchange Online
Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Create the directory if it doesn't exist
if (-not (Test-Path -Path $exportDir)) {
    New-Item -Path $exportDir -ItemType Directory -Force
}

# Create a timestamp for the filename
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

# Create a list to store all members
$allMembers = @()

# Get members for each distribution list
foreach ($dl in $distributionLists) {
    Write-Host ("Getting members for " + $dl) -ForegroundColor Green
    try {
        $members = Get-DistributionGroupMember -Identity $dl -ErrorAction Stop
        
        # Add to the combined list
        foreach ($member in $members) {
            $memberInfo = [PSCustomObject]@{
                DistributionList   = $dl
                DisplayName        = $member.DisplayName
                PrimarySmtpAddress = $member.PrimarySmtpAddress
                RecipientType      = $member.RecipientType
            }
            $allMembers += $memberInfo
        }
        
        # Display count
        Write-Host ("Found " + $members.Count + " members") -ForegroundColor Cyan
        Write-Host ""
    }
    catch {
        Write-Host ("Error getting members for " + $dl + ": " + $_) -ForegroundColor Red
    }
}

# Export all members to a single CSV
$csvPath = Join-Path -Path $exportDir -ChildPath \"DL_Members_$timestamp.csv\"
$allMembers | Export-Csv -Path $csvPath -NoTypeInformation
Write-Host \"Exported all members to $csvPath\" -ForegroundColor Green

# Disconnect from Exchange Online
Disconnect-ExchangeOnline -Confirm:$false

Write-Host "All distribution lists processed and exported to a single file." -ForegroundColor Green