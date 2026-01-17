# Exchange Online - Outlook and Calendar Scripts

PowerShell scripts for managing Exchange Online mailboxes, calendars, and room resources.

## Requirements

- ExchangeOnlineManagement PowerShell module
- Exchange Administrator or appropriate delegated permissions

## Scripts

### EXO-AddRoomsToRoomFinder.ps1

Configure room mailboxes and add them to room finder distribution groups.

- **Use:** Set up conference room booking, permissions, and working hours
- **Examples:** Calendar permissions, AutoAccept settings, access restrictions

### EXO-ChangeWorkingHours.ps1

Configure working hours for user mailboxes.

- **Use:** Set calendar working hours, days, and timezone
- **Impact:** Affects free/busy visibility to other users

### EXO-HideAll365GroupsEmailFromGAL.ps1

Hide Microsoft 365 Groups from the Global Address List.

- **Use:** Reduce GAL clutter or hide internal groups
- **Options:** Bulk hide all groups or import from CSV

### EXO-ListFolders.ps1

List all calendar folders for a mailbox.

- **Use:** Troubleshooting calendar issues or reviewing folder structure

### EXO-SendOnBehalfCopy.ps1

Control whether "Send on Behalf" messages save to user's Sent Items.

- **Use:** Configure shared mailbox send behavior

## Usage Notes

- Update `$adminUPN` variable with your admin account
- Use generic values like `contoso.com` for testing
- Most scripts include disconnect commands for clean session management
