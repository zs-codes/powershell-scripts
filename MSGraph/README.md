# Microsoft Graph Scripts

PowerShell scripts for managing Microsoft Entra ID resources using Microsoft Graph API.

## Requirements

- Microsoft.Graph PowerShell SDK
- Appropriate permissions in Microsoft Entra ID

## Scripts

### MSGraph-BulkDeleteEntraAppRegistrations.ps1

Bulk delete all application registrations in Entra ID. Use with extreme caution.

- **Permissions:** Application.ReadWrite.All
- **Purpose:** Clean up test/development environments

### MSGraph-BulkDeleteEntraEnterpriseApps.ps1

Bulk delete enterprise applications (service principals) excluding Microsoft first-party apps.

- **Permissions:** Application.ReadWrite.All
- **Purpose:** Remove third-party application consents

### MSGraph-DeleteAllGroups.ps1

Delete all groups in Microsoft Entra ID.

- **Permissions:** Group.ReadWrite.All
- **Purpose:** Clean up test environments

### MSGraph-RestorePermanentlyDeletedUser.ps1

Restore soft-deleted users from the Entra ID recycle bin (30-day window).

- **Requirements:** Azure CLI
- **Permissions:** User.ReadWrite.All or Directory.ReadWrite.All

## Usage Notes

- All deletion scripts create log files in your home directory
- Scripts include confirmation prompts before performing destructive operations
- Update configuration variables before running
