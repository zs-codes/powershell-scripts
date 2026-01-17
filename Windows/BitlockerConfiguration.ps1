<#
.SYNOPSIS
    Enable BitLocker encryption on a drive with password protection.

.DESCRIPTION
    This script enables BitLocker on a specified drive using password protection.
    Update the drive letter and password variables before running.
    
.NOTES
    Requires: Administrator privileges
    Requires: BitLocker feature installed
#>

# Configuration variables - update before running
$driveLetter = "D:"
$password = "YourSecurePassword123!"  # Change this to a strong password

# Enable BitLocker on the specified volume
Enable-BitLocker -MountPoint $driveLetter -PasswordProtector -Password (ConvertTo-SecureString -String $password -AsPlainText -Force)

# Check the BitLocker status
Get-BitLockerVolume