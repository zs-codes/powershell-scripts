<#
.SYNOPSIS
    Create and manage NFS file shares.

.DESCRIPTION
    This script creates a directory, shares it via NFS, displays share information,
    and demonstrates how to mount an NFS share on a client.
    
.NOTES
    Requires: Server for NFS feature installed with Administrator privileges
    Requires: Client for NFS feature on client machines
#>

# Configuration variables - update before running
$shareName = "NFSShare"
$sharePath = "D:\$shareName"
$nfsServer = "SERVER1"
$mountDrive = "Z:"

# Create and share a folder via NFS
New-Item -Name $shareName -Type Directory -Path (Split-Path $sharePath)
New-NfsShare -Name $shareName -Path $sharePath

# List detailed information for NFS shares
Write-Host "NFS Share Details:" -ForegroundColor Cyan
Get-NfsShare -Name $shareName | Select-Object *

# Retrieve permissions of the NFS shares
Write-Host "`nNFS Share Permissions:" -ForegroundColor Cyan
Get-NfsSharePermission -Name $shareName

# Mount an NFS share on client (requires Client for NFS feature)
# mount.exe $nfsServer`:/$shareName $mountDrive