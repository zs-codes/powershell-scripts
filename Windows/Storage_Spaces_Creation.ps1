<#
.SYNOPSIS
    Create and configure Windows Storage Spaces with tiered storage.

.DESCRIPTION
    This script identifies available physical disks, sets media types,
    creates a storage pool, creates a virtual disk with resiliency,
    and formats a volume.
    
.NOTES
    Requires: Windows Server or Windows 10/11 Pro with Administrator privileges
    Requires: Multiple physical disks attached to the system
#>

# Configuration variables - update before running
$poolName = "StoragePool1"
$virtualDiskName = "VirtualDisk1"
$volumeName = "DataVolume"
$driveLetter = "D"

# Identify available disks for pooling
Write-Host "Available disks for pooling:" -ForegroundColor Cyan
Get-PhysicalDisk | Where-Object CanPool -eq $True | Select-Object UniqueId, MediaType, Size

# Set media type for disks (update UniqueId values with your actual disk IDs)
# Get disk IDs from the command above
# Set-PhysicalDisk -UniqueId "<disk-unique-id-1>" -MediaType SSD
# Set-PhysicalDisk -UniqueId "<disk-unique-id-2>" -MediaType SSD
# Set-PhysicalDisk -UniqueId "<disk-unique-id-3>" -MediaType HDD
# Set-PhysicalDisk -UniqueId "<disk-unique-id-4>" -MediaType HDD

# Create a new storage pool
New-StoragePool -FriendlyName $poolName -StorageSubsystemFriendlyName "Storage Spaces*" -PhysicalDisks (Get-PhysicalDisk -CanPool $True)

# Create a virtual disk with mirror resiliency
New-VirtualDisk -StoragePoolFriendlyName $poolName -FriendlyName $virtualDiskName -ResiliencySettingName Mirror -UseMaximumSize

# Create a new volume on the virtual disk
New-Volume -StoragePoolFriendlyName $poolName -FriendlyName $volumeName -DriveLetter $driveLetter -FileSystem NTFS

Write-Host "Storage Space created successfully!" -ForegroundColor Green