<#
.SYNOPSIS
    Create and manage virtual hard disks for Hyper-V VMs.

.DESCRIPTION
    This script creates virtual hard disks (VHDX), attaches them to a VM,
    initializes the disks, creates partitions, and formats volumes.
    
.NOTES
    Requires: Hyper-V installed with Administrator privileges
    Requires: PowerShell remoting enabled on target VM
#>

# Configuration variables - update before running
$vmName = "VM-Server"
$vhdPath = "C:\Hyper-V\VHDs"
$remoteServer = "RemoteVM"

# Create virtual hard disks
New-VHD -Path "$vhdPath\$vmName-D1.vhdx" -SizeBytes 20GB -Dynamic
New-VHD -Path "$vhdPath\$vmName-D2.vhdx" -SizeBytes 20GB -Dynamic
New-VHD -Path "$vhdPath\$vmName-D3.vhdx" -SizeBytes 10GB -Dynamic
New-VHD -Path "$vhdPath\$vmName-D4.vhdx" -SizeBytes 10GB -Dynamic

# Attach the VHDX files to the VM
Add-VMHardDiskDrive -VMName $vmName -Path "$vhdPath\$vmName-D1.vhdx"
Add-VMHardDiskDrive -VMName $vmName -Path "$vhdPath\$vmName-D2.vhdx"
Add-VMHardDiskDrive -VMName $vmName -Path "$vhdPath\$vmName-D3.vhdx"
Add-VMHardDiskDrive -VMName $vmName -Path "$vhdPath\$vmName-D4.vhdx"

# Retrieve information about disks on the remote server
Invoke-Command -VMName $remoteServer -ScriptBlock { Get-Disk | Select-Object DiskNumber, PartitionStyle, IsOffline }

# Get credentials for remote operations
$credential = Get-Credential

# Initialize the disks with different partition styles
Invoke-Command -VMName $remoteServer -ScriptBlock { Initialize-Disk -Number 1 -PartitionStyle MBR } -Credential $credential
Invoke-Command -VMName $remoteServer -ScriptBlock { Initialize-Disk -Number 2 -PartitionStyle GPT } -Credential $credential

# Create partitions using maximum available space
Invoke-Command -VMName $remoteServer -ScriptBlock { New-Partition -DiskNumber 1 -AssignDriveLetter -UseMaximumSize } -Credential $credential
Invoke-Command -VMName $remoteServer -ScriptBlock { New-Partition -DiskNumber 2 -AssignDriveLetter -UseMaximumSize } -Credential $credential

# Format the volumes with NTFS file system
Invoke-Command -VMName $remoteServer -ScriptBlock { Format-Volume -DriveLetter D -FileSystem NTFS -NewFileSystemLabel DISK1 } -Credential $credential
Invoke-Command -VMName $remoteServer -ScriptBlock { Format-Volume -DriveLetter E -FileSystem NTFS -NewFileSystemLabel DISK2 } -Credential $credential
