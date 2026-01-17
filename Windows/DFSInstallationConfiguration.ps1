<#
.SYNOPSIS
    Install and configure DFS Namespace and Replication.

.DESCRIPTION
    This script installs DFS Namespace and Replication features, creates a domain-based namespace,
    adds folders to the namespace, enables access-based enumeration, and configures replication.
    
.NOTES
    Requires: Windows Server with Administrator privileges
    Requires: Active Directory domain environment
#>

# Configuration variables - update before running
$domainName = "contoso.local"
$server1 = "SERVER1"
$server2 = "SERVER2"
$namespaceName = "Shares"
$replicationGroup = "ReplicationGroup1"

# Install DFS Namespace and Replication features
Install-WindowsFeature FS-DFS-Namespace, FS-DFS-Replication -IncludeManagementTools

# Create and configure a DFS Namespace
New-DfsnRoot -TargetPath "\\$server1\$namespaceName" -Type DomainV2 -Name $namespaceName -Description "DFS Namespace for shared folders"

# Add folders to the DFS Namespace
New-DfsnFolder -Path "\\$domainName\$namespaceName\Share01" -TargetPath "\\$server1\Share01"
New-DfsnFolder -Path "\\$domainName\$namespaceName\Share02" -TargetPath "\\$server1\Share02"
New-DfsnFolder -Path "\\$domainName\$namespaceName\Share03" -TargetPath "\\$server2\Share01"
New-DfsnFolder -Path "\\$domainName\$namespaceName\Share04" -TargetPath "\\$server2\Share02"

# Enable Access-Based Enumeration (ABE) for the namespace
Set-DfsnRoot -Path "\\$domainName\$namespaceName" -EnableAccessBasedEnumeration $true

# Create a DFS Replication Group
New-DfsReplicationGroup -GroupName $replicationGroup -Description "DFS Replication Group"
Add-DfsrMember -GroupName $replicationGroup -ComputerName $server1
Add-DfsrMember -GroupName $replicationGroup -ComputerName $server2
Add-DfsrConnection -GroupName $replicationGroup -SourceComputerName $server1 -DestinationComputerName $server2
New-DfsReplicatedFolder -GroupName $replicationGroup -FolderName "Share03" -PrimaryMember $server1 -ContentPath "D:\Share03"
