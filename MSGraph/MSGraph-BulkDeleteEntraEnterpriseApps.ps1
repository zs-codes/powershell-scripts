<#
.SYNOPSIS
    Bulk delete all enterprise applications in Entra ID.

.DESCRIPTION
    This script connects to Microsoft Graph and deletes all enterprise applications (service principals).
    Excludes Microsoft first-party applications and managed identities for safety.
    Use with caution - this operation is destructive and requires confirmation.
    A log file is created in your home directory with deletion results.

.NOTES
    Requires: Microsoft.Graph PowerShell SDK
    Permissions: Application.ReadWrite.All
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
    Connect-MgGraph -Scopes "Application.ReadWrite.All" -NoWelcome
    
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

# Get all service principals (enterprise applications)
Write-Host "Retrieving all enterprise applications..." -ForegroundColor Green
try {
    # Get service principals, excluding Microsoft first-party applications
    $servicePrincipals = Get-MgServicePrincipal -All | Where-Object { 
        # Filter out Microsoft first-party applications and managed identities
        -not ($_.ServicePrincipalType -eq "ManagedIdentity") -and
        -not ($_.AppOwnerOrganizationId -eq "f8cdef31-a31e-4b4a-93e4-5f571e91255a") # Microsoft Corp
    }
    
    Write-Host "Found $($servicePrincipals.Count) enterprise applications (excluding Microsoft first-party apps and managed identities)." -ForegroundColor Cyan
}
catch {
    Write-Host "Error retrieving enterprise applications: $_" -ForegroundColor Red
    Disconnect-MgGraph
    exit
}

# Confirm before proceeding with deletion
$confirmation = Read-Host "Are you sure you want to delete ALL $($servicePrincipals.Count) enterprise applications? (Y/N)"
if ($confirmation -ne "Y") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    Disconnect-MgGraph
    exit
}

# Create a log file
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logPath = "$HOME/EnterpriseAppDeletion_$timestamp.log"
"Deletion log - $timestamp" | Out-File -FilePath $logPath
"Connected as: $($context.Account)" | Out-File -FilePath $logPath -Append

# Delete each enterprise application
$counter = 0
$totalApps = $servicePrincipals.Count
$successCount = 0
$failureCount = 0

foreach ($sp in $servicePrincipals) {
    $counter++
    $percentComplete = [math]::Round(($counter / $totalApps) * 100, 2)
    
    Write-Host "[$counter of $totalApps - $percentComplete%] Deleting enterprise app: $($sp.DisplayName) (ID: $($sp.Id))" -ForegroundColor Yellow
    
    try {
        # Delete the service principal
        Remove-MgServicePrincipal -ServicePrincipalId $sp.Id -ErrorAction Stop
        
        # Log successful deletion
        "SUCCESS: Deleted enterprise app: $($sp.DisplayName) (ID: $($sp.Id))" | Out-File -FilePath $logPath -Append
        Write-Host "  SUCCESS: Enterprise app deleted." -ForegroundColor Green
        $successCount++
    }
    catch {
        # Log failed deletion
        "ERROR: Failed to delete enterprise app: $($sp.DisplayName) (ID: $($sp.Id)) - Error: $_" | Out-File -FilePath $logPath -Append
        Write-Host "  ERROR: Failed to delete enterprise app. Error: $_" -ForegroundColor Red
        $failureCount++
    }
}

# Disconnect from Microsoft Graph
Disconnect-MgGraph
Write-Host "Disconnected from Microsoft Graph." -ForegroundColor Green

Write-Host "Operation complete." -ForegroundColor Green
Write-Host "Successfully deleted: $successCount enterprise applications" -ForegroundColor Green
Write-Host "Failed to delete: $failureCount enterprise applications" -ForegroundColor Yellow
Write-Host "Deletion log saved to: $logPath" -ForegroundColor Cyan