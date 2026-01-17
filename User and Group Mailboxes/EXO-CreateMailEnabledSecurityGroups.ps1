# Connect to Exchange Online
$adminAccount = "admin@example.com"

# Define the owners
$owners = @(
    "owner1@example.com",
    "owner2@example.com",
    "owner3@example.com",
    "owner4@example.com",
    "owner5@example.com"
)

# Define the groups to create
$groups = @(
    "leadership.team@example.com",
    "directors.team@example.com",
    "management.team@example.com",
    "teamleads.region@example.com",
    "services.region@example.com"
)

Connect-ExchangeOnline -UserPrincipalName $adminAccount

# Create each group and set owners
foreach ($emailAddress in $groups) {
    # Extract name from email address
    $groupName = ($emailAddress -split '@')[0]
    
    # Create display name - split by dots, capitalize each word, join with spaces
    $displayNameParts = $groupName -split '\.'
    $capitalizedParts = $displayNameParts | ForEach-Object { 
        (Get-Culture).TextInfo.ToTitleCase($_) 
    }
    $displayName = $capitalizedParts -join ' '
    
    Write-Host "Creating group: $displayName ($emailAddress)"
    
    # Create the mail-enabled security group
    New-DistributionGroup -Name $groupName -DisplayName $displayName -PrimarySmtpAddress $emailAddress -Type Security -ManagedBy $owners
    
    # Add each owner as a member
    foreach ($owner in $owners) {
        Add-DistributionGroupMember -Identity $groupName -Member $owner
    }
    
    Write-Host "✓ Group created successfully`n" -ForegroundColor Green
}

Disconnect-ExchangeOnline -Confirm:$false

Write-Host "`nAll groups created successfully!" -ForegroundColor Cyan