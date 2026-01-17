# Connect to Exchange Online
$adminAccount = "admin@example.com"
$csvPath = "/path/to/distribution-groups.csv"

# CSV Format:
# Group Mail
# group1@example.com
# group2@example.com

Connect-ExchangeOnline -UserPrincipalName $adminAccount

# Import the CSV file
$distributionLists = Import-Csv -Path $csvPath

Write-Host "`nDeleting $($distributionLists.Count) distribution groups...`n" -ForegroundColor Cyan

# Loop through each distribution list and delete it
foreach ($dl in $distributionLists) {
    $dlEmail = $dl.'Group Mail'
    
    try {
        Remove-DistributionGroup -Identity $dlEmail -Confirm:$false -ErrorAction Stop
        Write-Host "✓ Deleted: $dlEmail" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ Failed to delete: $dlEmail - $_" -ForegroundColor Red
    }
}

Write-Host "`nDone!" -ForegroundColor Cyan

Disconnect-ExchangeOnline -Confirm:$false