# PowerShell Scripts Collection

A collection of PowerShell scripts for managing Microsoft 365, Exchange Online, and Windows Server infrastructure.

## Directory Structure

### MSGraph/

Scripts for managing Microsoft Entra ID using Microsoft Graph API.

- Application registrations
- Enterprise applications
- Group management
- User recovery

### Outlook and Calendar/

Exchange Online scripts for managing mailboxes, calendars, and room resources.

- Room mailbox configuration
- Calendar settings
- Working hours management
- Global Address List management

### User and Group Mailboxes/

Exchange Online scripts for mailbox and distribution group management.

- Distribution group operations
- Shared mailbox management
- Mailbox reporting and analysis
- Permission management
- CSV import/export operations

### Windows/

Windows Server administration and configuration scripts.

- Storage management (SMB, NFS, iSCSI)
- DFS configuration
- Data deduplication
- BitLocker encryption
- Hyper-V disk management

## Prerequisites

### PowerShell Modules

- **Microsoft.Graph** - For Microsoft Graph API scripts
- **ExchangeOnlineManagement** - For Exchange Online scripts
- **Azure CLI** - For some Azure and Entra ID operations

### Installation

```powershell
# Install Microsoft Graph SDK
Install-Module Microsoft.Graph -Scope CurrentUser

# Install Exchange Online Management
Install-Module ExchangeOnlineManagement -Scope CurrentUser

# Update modules
Update-Module Microsoft.Graph
Update-Module ExchangeOnlineManagement
```

### Permissions

Scripts require appropriate administrative permissions:

- **Exchange Online:** Exchange Administrator or Global Administrator
- **Microsoft Graph:** Application.ReadWrite.All, Group.ReadWrite.All, etc.
- **Windows Server:** Local Administrator

## Usage Guidelines

### Before Running Scripts

1. **Review the script** - Understand what it does
2. **Update variables** - Replace placeholder values with your actual values
3. **Test safely** - Start with test environments
4. **Use generic values** - Scripts use `contoso.com` as example domain

### Common Variables to Update

- `$adminUPN` - Your admin account (e.g., admin@contoso.com)
- `$userMailbox` / `$targetMailbox` - Mailbox to manage
- `$csvPath` - Path to CSV files
- `$exportPath` - Where to save reports
- Domain names, server names, IP addresses

### Security Best Practices

- Never commit scripts with real credentials or domain names to version control
- Use variables for all environment-specific values
- Review permissions before running destructive operations
- Keep logs of all operations
- Test in non-production environments first

## Naming Convention

### File Naming

- `EXO-` prefix: Exchange Online scripts
- `MSGraph-` prefix: Microsoft Graph scripts
- Action verbs: Create, Get, Export, Add, Delete, Configure
- Descriptive names indicating resource type
- PascalCase for multi-word names

### Examples

- `EXO-CreateSharedMailbox.ps1`
- `MSGraph-BulkDeleteEntraAppRegistrations.ps1`
- `Configure-RoomMailbox.ps1`

## Script Headers

All scripts include structured headers with:

- **Synopsis:** One-line description
- **Description:** Detailed explanation
- **Notes:** Requirements and permissions
- **Configuration variables:** Clearly marked section at the top

## CSV File Formats

Scripts expecting CSV input will document the required format in their headers. Common formats:

```csv
# Distribution group members
UserEmail
user1@contoso.com
user2@contoso.com

# Shared mailbox aliases
sharedMailbox,smtpAlias
sales@contoso.com,smtp:sales.team@contoso.com
```

## Support and Contributing

- Each folder contains a README with script descriptions
- Scripts include inline comments explaining key operations
- Error handling and progress indicators included where applicable

## Version History

- **2.0** - Major refactor: Added proper headers, removed hardcoded values, standardized naming
- **1.0** - Initial collection of scripts

## License

Scripts provided as-is for administrative purposes. Test thoroughly before production use.
