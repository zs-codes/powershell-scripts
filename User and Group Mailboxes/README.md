# Exchange Online - User and Group Mailboxes

PowerShell scripts for managing mailboxes, distribution groups, and permissions in Exchange Online.

## Requirements

- ExchangeOnlineManagement PowerShell module
- Microsoft.Graph PowerShell SDK (for MSGraph scripts)
- Exchange Administrator or appropriate delegated permissions

## Script Categories

### Distribution Group Management

- **EXO-AddDistributionGroupMembers.ps1** - Add members from CSV
- **EXO-CreateDL.ps1** - Create distribution list with initial members
- **EXO-NewDistributionGroup.ps1** - Create distribution group with closed membership
- **EXO-ExportDLMembers.ps1** - Export members to CSV
- **EXO-ExportDLMembersAndOwners.ps1** - Export members and owners
- **EXO-GetDLMembers.ps1** - Export multiple DL memberships to single CSV
- **EXO-GetDLMembers-ImportCSV.ps1** - Get members from CSV list of DLs
- **EXO-GetEmptyDistributionLists.ps1** - Find DLs with no members
- **EXO-DeleteDLwithOneMember.ps1** - Remove single-member DLs
- **EXO-DistributionListAliases-ImportCSV.ps1** - Manage DL aliases from CSV
- **EXO-MigrateMembers.ps1** - Migrate members between groups

### Shared Mailbox Management

- **EXO-CreateSharedMailbox.ps1** - Create shared mailbox with aliases and permissions
- **EXO-GetSharedMailboxReport.ps1** - Generate shared mailbox report
- **EXO-AddAliasToSMB-ImportCSV.ps1** - Add aliases to shared mailboxes from CSV

### Mailbox Reporting and Analysis

- **EXO-GetMailboxSize-ExportCSV.ps1** - Export all mailbox sizes to CSV
- **EXO-GetMailBoxSize-ImportCSV.ps1** - Get sizes for specific mailboxes from CSV
- **EXO-MailboxSizeReport.ps1** - Comprehensive mailbox size report with quotas
- **EXO-GetAliases.ps1** - Export all email aliases for a domain
- **EXO-ExportUserJobTitle.ps1** - Export user job titles

### Permissions and Security

- **EXO-MailboxPermissions.ps1** - Manage Full Access and Send As permissions
- **EXO-MailboxAuditLog.ps1** - Review mailbox audit logs
- **EXO-NewApplicationAccessPolicy.ps1** - Create application access policies

### Other Tools

- **EXO-CreateMailEnabledSecurityGroups.ps1** - Create mail-enabled security groups
- **EXO-ExportNonExistingMailboxes-ImportCSV.ps1** - Validate mailbox existence
- **MSGraph-ExportGroupsMembership.ps1** - Export user's group memberships

## Naming Convention

- `EXO-` prefix for Exchange Online scripts
- `MSGraph-` prefix for Microsoft Graph scripts
- Action verbs: Create, Get, Export, Add, Delete, New
- Use descriptive names indicating the resource type

## CSV File Formats

Scripts expecting CSV files will include the required format in their headers. Common formats:

- Distribution groups: `UserEmail`
- Aliases: `sharedMailbox,smtpAlias`
- Members: `UserEmail` or `DisplayName`

## Usage Notes

- Update configuration variables at the top of each script
- Scripts create output files in `$HOME` directory by default
- Most scripts include error handling and progress indicators
