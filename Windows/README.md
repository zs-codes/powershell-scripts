# Windows Server Administration Scripts

PowerShell scripts for Windows Server configuration and management.

## Requirements

- Windows Server (2016 or later recommended)
- Administrator privileges
- Appropriate Windows features installed (varies by script)

## Scripts

### BitlockerConfiguration.ps1

Enable BitLocker drive encryption with password protection.

- **Requirements:** BitLocker feature installed
- **Use:** Encrypt data volumes for security compliance

### DeduplicationSetup.ps1

Install and configure Data Deduplication on NTFS volumes.

- **Requirements:** Windows Server with FS-Deduplication feature
- **Use:** Reduce storage space usage for file servers
- **Features:** Install, enable, optimize, and report on deduplication

### DFSInstallationConfiguration.ps1

Install and configure DFS Namespace and Replication.

- **Requirements:** Active Directory domain environment
- **Use:** Create unified namespace and replicate data between servers
- **Features:** Namespace creation, folder mapping, access-based enumeration, replication groups

### DiskCreationAndManagement.ps1

Create and manage virtual hard disks for Hyper-V VMs.

- **Requirements:** Hyper-V role installed, PowerShell remoting enabled
- **Use:** Automate VM disk provisioning and initialization
- **Operations:** Create VHDX, attach to VM, initialize, partition, format

### iSCSI_Setup.ps1

Configure iSCSI Target and Initiator connections.

- **Requirements:** iSCSI Target Server feature (target), iSCSI Initiator service (initiator)
- **Use:** Provide block-level storage over network

### NFSShareCreation.ps1

Create and manage Network File System (NFS) shares.

- **Requirements:** Server for NFS feature, Client for NFS (on clients)
- **Use:** Share files with Linux/Unix systems

### SMBShareCreation.ps1

Create and manage Server Message Block (SMB) file shares.

- **Requirements:** File and Storage Services
- **Use:** Standard Windows file sharing
- **Features:** Create shares, set permissions, view ACLs

### Storage_Spaces_Creation.ps1

Create Windows Storage Spaces with tiered storage.

- **Requirements:** Multiple physical disks
- **Use:** Create resilient storage pools with SSD/HDD tiering
- **Features:** Pool creation, virtual disk with mirror resiliency, volume formatting

## Configuration Notes

- Update variables at the top of each script for your environment
- Replace generic values like `SERVER1`, `contoso.local` with your actual server names and domain
- Test in non-production environments first
- Some scripts require multiple servers or specific network configurations

## Storage Features Comparison

- **SMB:** Windows native file sharing
- **NFS:** Linux/Unix compatible file sharing
- **iSCSI:** Block-level storage over network
- **Storage Spaces:** Software-defined storage with resiliency
- **DFS:** Unified namespace and replication across servers
- **Deduplication:** Reduce storage footprint
- **BitLocker:** Drive-level encryption
