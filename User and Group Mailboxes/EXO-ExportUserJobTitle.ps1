# Connect to Exchange Online
Connect-ExchangeOnline -UserPrincipalName simeonov.la@iodigital.com -ShowProgress $true

# Set the city to filter by
$cityFilter = @("Antwerp", "Brussels", "Herentals", "Ghent")

# Get all users where the City is in the filter list AND job title starts with "Account "
$users = Get-User -ResultSize Unlimited | Where-Object { 
    $cityFilter -contains $_.City -and 
    $_.Title -like "Account*" 
}

# Create an array to store the output
$userInfo = @()

# Loop through the users and get the required information
foreach ($user in $users) {
    $userDetails = @{
        EmailAddress = $user.UserPrincipalName
        JobTitle     = $user.Title
    }
    $userInfo += New-Object PSObject -Property $userDetails
}

# Export the information to a CSV file
$userInfo | Export-Csv -Path "/Users/zhivko.simeonov/Library/CloudStorage/OneDrive-iO/OneDrive Documents/Scripts/Powershell Scripts/CSVs/usersJobs.csv" -NoTypeInformation

# Disconnect from Exchange Online
Disconnect-ExchangeOnline -Confirm:$false