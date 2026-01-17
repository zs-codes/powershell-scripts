<#
.SYNOPSIS
    Configure iSCSI Target and Initiator connection.

.DESCRIPTION
    This script creates an iSCSI virtual disk on a target server and
    establishes a connection from an initiator server.
    
.NOTES
    Requires: Windows Server with iSCSI Target Server feature (target)
    Requires: iSCSI Initiator service running (initiator)
#>

# Configuration variables - update before running
$targetServer = "192.168.1.10"      # iSCSI Target server IP
$initiatorServer = "192.168.1.20"   # iSCSI Initiator server IP
$iscsiDiskPath = "E:\iSCSI\Disk1.vhdx"
$iscsiDiskSize = 5GB
$targetName = "RemoteDisk"
$initiatorIQN = "IQN:iqn.1991-05.com.microsoft:initiator-hostname"  # Update with actual IQN

# On Target Server: Create iSCSI virtual disk and target
New-IscsiVirtualDisk -Path $iscsiDiskPath -SizeBytes $iscsiDiskSize
New-IscsiServerTarget -TargetName $targetName -InitiatorId $initiatorIQN

# On Initiator Server: Connect to iSCSI target
Connect-IscsiTarget -TargetPortalAddress $targetServer -TargetPortalPortNumber 3260 -InitiatorPortalAddress $initiatorServer
