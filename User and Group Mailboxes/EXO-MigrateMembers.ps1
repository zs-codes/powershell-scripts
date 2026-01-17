# PowerShell Script to migrate DL members to Mail-Enabled Security Groups
# Admin: simeonov.la@iodigital.com

# Array of DLs and corresponding Security Groups
$groupMapping = @(
    @{DL = "leadership.belgium@iodigital.com"; SG = "leadership.belgium.new@iodigital.com" },
    @{DL = "directors.belgium@iodigital.com"; SG = "directors.belgium.new@iodigital.com" },
    @{DL = "management.belgium@iodigital.com"; SG = "management.belgium.new@iodigital.com" },
    @{DL = "teamleads.belgium@iodigital.com"; SG = "teamleads.belgium.new@iodigital.com" },
    @{DL = "services.belgium@iodigital.com"; SG = "services.belgium.new@iodigital.com" },
    @{DL = "dedicatedclients.belgium@iodigital.com"; SG = "dedicatedclients.belgium.new@iodigital.com" },
    @{DL = "dedicated.antwerp@iodigital.com"; SG = "dedicated.antwerp.new@iodigital.com" },
    @{DL = "dedicated.ghent@iodigital.com"; SG = "dedicated.ghent.new@iodigital.com" },
    @{DL = "clientpartnerships.tech.belgium@iodigital.com"; SG = "clientpartnerships.tech.belgium.new@iodigital.com" },
    @{DL = "experiencedesign.belgium@iodigital.com"; SG = "experiencedesign.belgium.new@iodigital.com" },
    @{DL = "businessenablement.belgium@iodigital.com"; SG = "businessenablement.belgium.new@iodigital.com" },
    @{DL = "destechclientservices.belgium@iodigital.com"; SG = "destechclientservices.belgium.new@iodigital.com" },
    @{DL = "clientpartnerships.marcom.belgium@iodigital.com"; SG = "clientpartnerships.marcom.belgium.new@iodigital.com" },
    @{DL = "clientservices.marcom.be@iodigital.com"; SG = "clientservices.marcom.be.new@iodigital.com" },
    @{DL = "marketing.belgium@iodigital.com"; SG = "marketing.belgium.new@iodigital.com" },
    @{DL = "studio.belgium@iodigital.com"; SG = "studio.belgium.new@iodigital.com" }
)

# Log file path
$logFile = "DL-to-SecurityGroup-Migration-$(Get-Date -Format 'yyyyMMdd-HHmmss').log"

# Function to write to log file
function Write-Log {
    param (
        [string]$Message
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $logFile -Append
    Write-Host "$timestamp - $Message"
}

# Connect to Exchange Online
try {
    Write-Log "Connecting to Exchange Online..."
    Connect-ExchangeOnline -UserPrincipalName "simeonov.la@iodigital.com" -ShowProgress $true
    Write-Log "Connected to Exchange Online successfully."
}
catch {
    $errorMessage = $_.Exception.Message
    Write-Log "Error connecting to Exchange Online: $errorMessage"
    exit
}

# Migrate members for each group
foreach ($mapping in $groupMapping) {
    $dlName = $mapping.DL
    $sgName = $mapping.SG
    
    Write-Log "Processing: $dlName -> $sgName"
    
    try {
        # Get members of the distribution list
        Write-Log "Getting members of $dlName"
        $dlMembers = Get-DistributionGroupMember -Identity "$dlName" -ErrorAction Stop
        
        if ($dlMembers.Count -eq 0) {
            Write-Log "No members found in distribution list: $dlName"
            continue
        }
        
        Write-Log "Found $($dlMembers.Count) members in $dlName"
        
        # Process each member
        foreach ($member in $dlMembers) {
            try {
                # Check if member already exists in security group
                $isMember = Get-DistributionGroupMember -Identity "$sgName" -ErrorAction SilentlyContinue | 
                Where-Object { $_.PrimarySmtpAddress -eq $member.PrimarySmtpAddress }
                
                if ($isMember) {
                    Write-Log "Member $($member.PrimarySmtpAddress) already exists in $sgName. Skipping."
                }
                else {
                    # Add member to security group
                    Add-DistributionGroupMember -Identity "$sgName" -Member $member.PrimarySmtpAddress -ErrorAction Stop
                    Write-Log "Added $($member.PrimarySmtpAddress) to $sgName successfully."
                }
            }
            catch {
                $errorMessage = $_.Exception.Message
                Write-Log "Error adding $($member.PrimarySmtpAddress) to $sgName. Error: $errorMessage"
            }
        }
        
        # Verify membership counts
        $newMemberCount = (Get-DistributionGroupMember -Identity "$sgName" -ErrorAction SilentlyContinue).Count
        Write-Log "Migration completed for $dlName -> $sgName. Security group now has $newMemberCount members."
    }
    catch {
        $errorMessage = $_.Exception.Message
        Write-Log "Error processing group $dlName. Error: $errorMessage"
    }
}

# Disconnect from Exchange Online
try {
    Disconnect-ExchangeOnline -Confirm:$false
    Write-Log "Disconnected from Exchange Online."
}
catch {
    $errorMessage = $_.Exception.Message
    Write-Log "Error disconnecting from Exchange Online. Error: $errorMessage"
}

Write-Log "Migration process completed. See $logFile for details."
