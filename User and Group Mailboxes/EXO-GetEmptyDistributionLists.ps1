# Connect to Exchange Online
Connect-ExchangeOnline

# Get all distribution lists and filter for those with no members
$emptyDLs = Get-DistributionGroup -ResultSize Unlimited | Where-Object {
    (Get-DistributionGroupMember -Identity $_.DistinguishedName).Count -eq 0
}

# Export the empty distribution lists to a CSV file
$outputPath = "$HOME/Desktop/EmptyDistributionLists.csv"
$emptyDLs | Select-Object Name, PrimarySmtpAddress | Export-Csv -Path $outputPath -NoTypeInformation

Write-Host "Empty distribution lists have been exported to $outputPath"

# Disconnect from Exchange Online
Disconnect-ExchangeOnline -Confirm:$false