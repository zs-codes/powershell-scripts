<#
.SYNOPSIS
    Install and configure Data Deduplication on Windows Server.

.DESCRIPTION
    This script installs the Data Deduplication role, enables it on a volume,
    starts an optimization job, and displays deduplication statistics.
    
.NOTES
    Requires: Windows Server with Administrator privileges
    Requires: NTFS formatted volume
#>

# Configuration variables - update before running
$targetVolume = "D:"

# Install Data Deduplication role
Install-WindowsFeature -Name FS-Deduplication

# Enable deduplication on the target volume
Enable-DedupVolume -Volume $targetVolume -UsageType Default

# Force a deduplication job (optimization)
Start-DedupJob -Volume $targetVolume -Type Optimization -Priority High

# Check deduplication status and savings
Get-DedupStatus
Get-DedupVolume -Volume $targetVolume | Format-List