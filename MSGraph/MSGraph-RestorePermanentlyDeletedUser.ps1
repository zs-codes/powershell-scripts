<#
.SYNOPSIS
    Restore a permanently deleted user from Entra ID recycle bin.

.DESCRIPTION
    This script uses Azure CLI to restore a user that has been soft-deleted.
    Users remain in the deleted items container for 30 days before permanent deletion.
    Update the $userToRestore variable with the user's UPN before running.

.NOTES
    Requires: Azure CLI
    Permissions: User.ReadWrite.All or Directory.ReadWrite.All
#>

# Define the user to restore (update this value)
$userToRestore = "user@contoso.com"

# Check if Azure CLI is installed
$azCliInstalled = $null -ne (Get-Command az -ErrorAction SilentlyContinue)
if (-not $azCliInstalled) {
    Write-Host "Azure CLI is not installed. Please install it first." -ForegroundColor Red
    Write-Host "You can install it from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli-macos" -ForegroundColor Yellow
    exit
}

# Login to Azure CLI
Write-Host "Logging in to Azure CLI..." -ForegroundColor Green
az login --allow-no-subscriptions

# Get deleted users using the correct command
Write-Host "Searching for permanently deleted user: $userToRestore" -ForegroundColor Green
$deletedUsersJson = $(az rest --method GET --url "https://graph.microsoft.com/v1.0/directory/deletedItems/microsoft.graph.user" 2>&1)

# Check if there was an error
if ($deletedUsersJson -like "*ERROR*") {
    Write-Host "Error retrieving deleted users: $deletedUsersJson" -ForegroundColor Red
    
    # Try with beta endpoint as a fallback
    Write-Host "Trying with beta endpoint..." -ForegroundColor Yellow
    $deletedUsersJson = $(az rest --method GET --url "https://graph.microsoft.com/beta/directory/deletedItems/microsoft.graph.user" 2>&1)
    
    if ($deletedUsersJson -like "*ERROR*") {
        Write-Host "Error retrieving deleted users from beta endpoint: $deletedUsersJson" -ForegroundColor Red
        exit
    }
}

# Convert to PowerShell object
$deletedUsersResponse = $deletedUsersJson | ConvertFrom-Json
$deletedUsers = $deletedUsersResponse.value

if ($null -eq $deletedUsers -or $deletedUsers.Count -eq 0) {
    Write-Host "No deleted users found." -ForegroundColor Yellow
    exit
}

# Find the specific user
$deletedUser = $deletedUsers | Where-Object { 
    $_.userPrincipalName -eq $userToRestore -or
    $_.mail -eq $userToRestore -or
    ($_.otherMails -and $_.otherMails -contains $userToRestore)
}

if ($null -eq $deletedUser) {
    Write-Host "User $userToRestore not found in permanently deleted items." -ForegroundColor Red
    
    # List available deleted users to help identify the correct one
    Write-Host "Available deleted users:" -ForegroundColor Yellow
    $deletedUsers | ForEach-Object {
        Write-Host "  - $($_.userPrincipalName) (Deleted: $($_.deletedDateTime))" -ForegroundColor Cyan
    }
    
    exit
}

Write-Host "Found deleted user: $($deletedUser.userPrincipalName) (ID: $($deletedUser.id))" -ForegroundColor Green

# Confirm restoration
$confirmation = Read-Host "Are you sure you want to restore user $($deletedUser.userPrincipalName)? (Y/N)"
if ($confirmation -ne "Y") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    exit
}

# Restore the user using the REST API
Write-Host "Attempting to restore user $($deletedUser.userPrincipalName)..." -ForegroundColor Green
$restoreResult = $(az rest --method POST --url "https://graph.microsoft.com/v1.0/directory/deletedItems/$($deletedUser.id)/restore" 2>&1)

# Check if there was an error
if ($restoreResult -like "*ERROR*") {
    Write-Host "Error restoring user: $restoreResult" -ForegroundColor Red
    
    # Try with beta endpoint as a fallback
    Write-Host "Trying with beta endpoint..." -ForegroundColor Yellow
    $restoreResult = $(az rest --method POST --url "https://graph.microsoft.com/beta/directory/deletedItems/$($deletedUser.id)/restore" 2>&1)
    
    if ($restoreResult -like "*ERROR*") {
        Write-Host "Error restoring user from beta endpoint: $restoreResult" -ForegroundColor Red
        exit
    }
}

Write-Host "User $($deletedUser.userPrincipalName) has been successfully restored!" -ForegroundColor Green

Write-Host "Operation complete." -ForegroundColor Green