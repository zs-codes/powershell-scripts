<#
.SYNOPSIS
    Delete all groups in Microsoft Entra ID.

.DESCRIPTION
    This script connects to Microsoft Graph and deletes all groups in your tenant.
    Use with extreme caution - this operation is destructive and requires confirmation.
    A log file is created in your home directory with deletion results.

.NOTES
    Requires: Microsoft.Graph PowerShell SDK
    Permissions: Group.ReadWrite.All
#>

# First, try to install the Microsoft.Graph SDK if not already installed
if (-not (Get-Module -ListAvailable -Name Microsoft.Graph.Authentication)) {
    Write-Host "Microsoft Graph modules not found. Installing..." -ForegroundColor Yellow
    Install-Module Microsoft.Graph -Scope CurrentUser -Force
}

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Green
try {
    # Use interactive login to ensure proper authentication
    Connect-MgGraph -Scopes "Group.ReadWrite.All" -NoWelcome
    
    # Check if connected
    $context = Get-MgContext
    if ($null -eq $context) {
        Write-Host "Failed to connect to Microsoft Graph." -ForegroundColor Red
        exit
    }
    
    Write-Host "Connected as: $($context.Account)" -ForegroundColor Green
}
catch {
    Write-Host "Error connecting to Microsoft Graph: $_" -ForegroundColor Red
    exit
}

# Get all groups
Write-Host "Retrieving all groups..." -ForegroundColor Green
try {
    $groups = Get-MgGroup -All
    
    # Count groups
    $totalGroups = $groups.Count
    Write-Host "Found $totalGroups groups." -ForegroundColor Cyan
    
    # List the first few groups
    if ($totalGroups -gt 0) {
        Write-Host "First 10 groups:" -ForegroundColor Cyan
        $groups | Select-Object -First 10 | ForEach-Object {
            Write-Host "  - $($_.DisplayName) (ID: $($_.Id))" -ForegroundColor Cyan
        }
    }
}
catch {
    Write-Host "Error retrieving groups: $_" -ForegroundColor Red
    Disconnect-MgGraph
    exit
}

# Confirm before proceeding with deletion
$confirmation = Read-Host "Are you sure you want to delete ALL $totalGroups groups? (Y/N)"
if ($confirmation -ne "Y") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    Disconnect-MgGraph
    exit
}

# Create a log file
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logPath = "$HOME/GroupDeletion_$timestamp.log"
"Group Deletion Log - $timestamp" | Out-File -FilePath $logPath
"Connected as: $($context.Account)" | Out-File -FilePath $logPath -Append
"Total Groups: $totalGroups" | Out-File -FilePath $logPath -Append

# Delete each group
$counter = 0
$successCount = 0
$failureCount = 0

foreach ($group in $groups) {
    $counter++
    $percentComplete = [math]::Round(($counter / $totalGroups) * 100, 2)
    
    Write-Host "[$counter of $totalGroups - $percentComplete%] Deleting group: $($group.DisplayName) (ID: $($group.Id))" -ForegroundColor Yellow
    
    try {
        # Delete the group
        Remove-MgGroup -GroupId $group.Id -ErrorAction Stop
        
        # Log successful deletion
        "SUCCESS: Deleted group: $($group.DisplayName) (ID: $($group.Id))" | Out-File -FilePath $logPath -Append
        Write-Host "  SUCCESS: Group deleted." -ForegroundColor Green
        $successCount++
    }
    catch {
        # Log failed deletion
        "ERROR: Failed to delete group: $($group.DisplayName) (ID: $($group.Id)) - Error: $_" | Out-File -FilePath $logPath -Append
        Write-Host "  ERROR: Failed to delete group. Error: $_" -ForegroundColor Red
        $failureCount++
    }
}

# Disconnect from Microsoft Graph
Disconnect-MgGraph
Write-Host "Disconnected from Microsoft Graph." -ForegroundColor Green

Write-Host "Operation complete." -ForegroundColor Green
Write-Host "Successfully deleted: $successCount groups" -ForegroundColor Green
Write-Host "Failed to delete: $failureCount groups" -ForegroundColor Yellow
Write-Host "Deletion log saved to: $logPath" -ForegroundColor Cyan