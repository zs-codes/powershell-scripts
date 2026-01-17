<#
.SYNOPSIS
    Add members to a distribution group from a CSV file.

.DESCRIPTION
    This script imports user email addresses from a CSV file and adds them to a specified distribution group.
    Note: You must be an owner of the distribution group to manage its membership.
    
    CSV Format:
    UserEmail
    user1@contoso.com
    user2@contoso.com

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or distribution group owner
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$distributionList = "team@contoso.com"
$csvPath = "$HOME\members.csv"

Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Import users from CSV
$users = Import-Csv $csvPath

Write-Host "`nAdding $($users.Count) members to distribution list: $distributionList`n" -ForegroundColor Cyan

# Loop through each user and add them to the distribution list
foreach ($user in $users) {
    $userEmail = $user.UserEmail
    try {
        Add-DistributionGroupMember -Identity $distributionList -Member $userEmail -ErrorAction Stop
        Write-Host "Successfully added: $userEmail" -ForegroundColor Green
    }
    catch {
        if ($_.Exception.Message -like "*already a member*") {
            Write-Host "Already a member: $userEmail" -ForegroundColor Yellow
        }
        elseif ($_.Exception.Message -like "*couldn't be found*") {
            Write-Host "User not found: $userEmail" -ForegroundColor Red
        }
        else {
            Write-Host "Failed to add $userEmail : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

Write-Host "`nOperation completed.`n" -ForegroundColor Cyan

Disconnect-ExchangeOnline -Confirm:$false