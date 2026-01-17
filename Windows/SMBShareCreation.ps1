<#
.SYNOPSIS
    Create and manage SMB file shares.

.DESCRIPTION
    This script creates a directory, shares it via SMB with specified permissions,
    and displays share information and access rights.
    
.NOTES
    Requires: File and Storage Services with Administrator privileges
    Requires: Active Directory (for domain security groups)
#>

# Configuration variables - update before running
$shareName = "TeamShare"
$sharePath = "D:\$shareName"
$domainGroup = "DOMAIN\Domain Users"  # Update with your domain and group

# Create a folder for sharing
New-Item -Name $shareName -Type Directory -Path (Split-Path $sharePath)

# Share the folder with full access
New-SmbShare -Name $shareName -Path $sharePath -FullAccess $domainGroup

# List all existing shares
Write-Host "`nAll SMB Shares:" -ForegroundColor Cyan
Get-SmbShare

# Retrieve share permissions
Write-Host "`nShare Permissions for $shareName`:" -ForegroundColor Cyan
Get-SmbShareAccess -Name $shareName

# Get NTFS permissions
Write-Host "`nNTFS Permissions for $sharePath`:" -ForegroundColor Cyan
Get-Acl $sharePath | Select-Object -ExpandProperty Access