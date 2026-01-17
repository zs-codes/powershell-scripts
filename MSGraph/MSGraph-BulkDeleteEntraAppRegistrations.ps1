<#
.SYNOPSIS
    Bulk delete all application registrations in Entra ID.

.DESCRIPTION
    This script connects to Microsoft Graph and deletes all application registrations.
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

# Get all application registrations
Write-Host "Retrieving all application registrations..." -ForegroundColor Green
try {
    $apps = Get-MgApplication -All
    Write-Host "Found $($apps.Count) application registrations." -ForegroundColor Cyan
}
catch {
    Write-Host "Error retrieving applications: $_" -ForegroundColor Red
    Disconnect-MgGraph
    exit
}

# Confirm before proceeding with deletion
$confirmation = Read-Host "Are you sure you want to delete ALL $($apps.Count) app registrations? (Y/N)"
if ($confirmation -ne "Y") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    Disconnect-MgGraph
    exit
}

# Create a log file
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logPath = "$HOME/AppRegistrationDeletion_$timestamp.log"
"Deletion log - $timestamp" | Out-File -FilePath $logPath
"Connected as: $($context.Account)" | Out-File -FilePath $logPath -Append

# Delete each application registration
$counter = 0
$totalApps = $apps.Count

foreach ($app in $apps) {
    $counter++
    $percentComplete = [math]::Round(($counter / $totalApps) * 100, 2)
    
    Write-Host "[$counter of $totalApps - $percentComplete%] Deleting app: $($app.DisplayName) (ID: $($app.Id))" -ForegroundColor Yellow
    
    try {
        # Delete the application
        Remove-MgApplication -ApplicationId $app.Id -ErrorAction Stop
        
        # Log successful deletion
        "SUCCESS: Deleted app: $($app.DisplayName) (ID: $($app.Id))" | Out-File -FilePath $logPath -Append
        Write-Host "  SUCCESS: App deleted." -ForegroundColor Green
    }
    catch {
        # Log failed deletion
        "ERROR: Failed to delete app: $($app.DisplayName) (ID: $($app.Id)) - Error: $_" | Out-File -FilePath $logPath -Append
        Write-Host "  ERROR: Failed to delete app. Error: $_" -ForegroundColor Red
    }
}

# Disconnect from Microsoft Graph
Disconnect-MgGraph
Write-Host "Disconnected from Microsoft Graph." -ForegroundColor Green

Write-Host "Operation complete. Deleted $counter app registrations." -ForegroundColor Green
Write-Host "Deletion log saved to: $logPath" -ForegroundColor Cyan