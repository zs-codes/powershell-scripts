# Connect to Exchange Online
Connect-ExchangeOnline -UserPrincipalName simeonov.la@iodigital.com

# Define the list of distribution groups
$distributionLists = @(
    "leadership.belgium@iodigital.com",
    "directors.belgium@iodigital.com",
    "management.belgium@iodigital.com",
    "teamleads.belgium@iodigital.com",
    "agency.belgium@iodigital.com",
    "services.belgium@iodigital.com",
    "dedicatedclients.belgium@iodigital.com",
    "dedicated.antwerp@iodigital.com",
    "dedicated.ghent@iodigital.com",
    "clientpartnerships.tech.belgium@iodigital.com",
    "experiencedesign.belgium@iodigital.com",
    "businessenablement.belgium@iodigital.com",
    "destechclientservices.belgium@iodigital.com",
    "clientpartnerships.marcom.belgium@iodigital.com",
    "clientservices.marcom.be@iodigital.com",
    "marketing.belgium@iodigital.com",
    "studio.belgium@iodigital.com",
    "billingofficers.belgium@iodigital.com"
)

# Define output directory for Mac
$outputDir = "/Users/zhivko.simeonov/Library/CloudStorage/OneDrive-iO/OneDrive Documents/Scripts/Powershell Scripts/CSVs"

# Create the directory if it doesn't exist
if (!(Test-Path -Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force
}

# Create an array to store results
$results = @()

# Process each distribution list
foreach ($dl in $distributionLists) {
    Write-Host "Processing $dl..." -ForegroundColor Cyan
    
    # Get distribution group info
    $group = Get-DistributionGroup -Identity $dl -ErrorAction SilentlyContinue
    
    if ($group) {
        # Get members
        $members = Get-DistributionGroupMember -Identity $dl -ErrorAction SilentlyContinue | 
        Select-Object -ExpandProperty PrimarySmtpAddress
        
        # Format members as a semicolon-separated string
        $membersString = if ($members) { $members -join "; " } else { "" }
        
        # Get owners (ManagedBy property)
        $owners = $group.ManagedBy | ForEach-Object {
            Get-Recipient -Identity $_ -ErrorAction SilentlyContinue | 
            Select-Object -ExpandProperty PrimarySmtpAddress
        }
        
        # Format owners as a semicolon-separated string
        $ownersString = if ($owners) { $owners -join "; " } else { "" }
        
        # Get SMTP aliases
        $aliases = $group.EmailAddresses | Where-Object { $_ -like "smtp:*" -or $_ -like "SMTP:*" } | ForEach-Object {
            $_.ToString().Replace("smtp:", "").Replace("SMTP:", "")
        }
        
        # Format aliases as a semicolon-separated string
        $aliasesString = if ($aliases) { $aliases -join "; " } else { "" }
        
        # Add to results array
        $results += [PSCustomObject]@{
            DistributionList   = $dl
            DisplayName        = $group.DisplayName
            PrimarySmtpAddress = $group.PrimarySmtpAddress
            Members            = $membersString
            Owners             = $ownersString
            Aliases            = $aliasesString
        }
    }
    else {
        Write-Host "Distribution list not found: $dl" -ForegroundColor Red
        $results += [PSCustomObject]@{
            DistributionList   = $dl
            DisplayName        = "NOT FOUND"
            PrimarySmtpAddress = "NOT FOUND"
            Members            = ""
            Owners             = ""
            Aliases            = ""
        }
    }
}

# Export results to a single CSV
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path -Path $outputDir -ChildPath "DL_Export_All_$timestamp.csv"

# Export to CSV
$results | Export-Csv -Path $csvPath -NoTypeInformation

Write-Host "Export complete!" -ForegroundColor Green
Write-Host "All distribution lists have been exported to: $csvPath" -ForegroundColor Yellow

# Disconnect from Exchange Online
Disconnect-ExchangeOnline -Confirm:$false