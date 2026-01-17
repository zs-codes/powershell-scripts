<#
.SYNOPSIS
    Configure room mailboxes and add them to room finder distribution groups.

.DESCRIPTION
    This script provides various operations for managing room mailboxes:
    - Configure calendar permissions and processing settings
    - Add rooms to room finder distribution groups
    - Set working hours for rooms
    - Restrict booking to specific users
    - Remove rooms from room lists

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update these before running
$adminUPN = "admin@contoso.com"
$roomMailbox = "room.building1@contoso.com"
$roomListName = "Rooms - Building 1"
$authorizedUsers = @(
    "user1@contoso.com",
    "user2@contoso.com"
)

# Connect to Exchange Online
# Connect-ExchangeOnline -UserPrincipalName $adminUPN

# --- EXAMPLE OPERATIONS (uncomment as needed) ---

# Get all rooms matching a pattern
# $rooms = Get-Mailbox -RecipientTypeDetails RoomMailbox -Filter \"DisplayName -like '*Building 1*'\"

# Configure calendar permissions for rooms (set default view to limited details)
# $rooms | ForEach-Object { Set-MailboxFolderPermission \"$_:\\Calendar\" -User Default -AccessRights LimitedDetails }

# Configure calendar processing settings for rooms
# $rooms | ForEach-Object { Set-CalendarProcessing $_.Alias -AddOrganizerToSubject $true -DeleteComments $false -DeleteSubject $false }
# $rooms | ForEach-Object { Set-CalendarProcessing $_.Alias -RemovePrivateProperty $false }

# Set conflict percentage for recurring events
# Set-CalendarProcessing -Identity $roomMailbox -ConflictPercentageAllowed 20 -MaximumConflictInstances 2

# Add room to room finder distribution group
# Add-DistributionGroupMember -Identity $roomListName -Member $roomMailbox

# Set working hours for a meeting room (24/7 availability)
# Set-MailboxCalendarConfiguration -Identity $roomMailbox -WorkingHoursStartTime 00:00:00 -WorkingHoursEndTime 23:59:59

# Restrict booking to authorized users only
# Set-CalendarProcessing -Identity $roomMailbox -AutomateProcessing AutoAccept -BookInPolicy $authorizedUsers -AllBookInPolicy $false

# Hide room calendar from everyone by default
# Set-MailboxFolderPermission \"$roomMailbox:\\Calendar\" -User Default -AccessRights None

# Grant calendar visibility to authorized users
# foreach ($user in $authorizedUsers) {
#     $existingPerm = Get-MailboxFolderPermission \"$roomMailbox:\\Calendar\" -User $user -ErrorAction SilentlyContinue
#     
#     if ($existingPerm) {
#         Set-MailboxFolderPermission \"$roomMailbox:\\Calendar\" -User $user -AccessRights Reviewer
#     }
#     else {
#         Add-MailboxFolderPermission \"$roomMailbox:\\Calendar\" -User $user -AccessRights Reviewer
#     }
# }

# Remove room from room finder
# Remove-DistributionGroupMember -Identity $roomListName -Member $roomMailbox -Confirm:$false

# Change primary SMTP address of room list
# Set-DistributionGroup -Identity $roomListName -PrimarySmtpAddress \"roomlist@contoso.com\"

# Remove old email address from room list
# Set-DistributionGroup -Identity $roomListName -EmailAddresses @{Remove=\"smtp:oldaddress@contoso.com\"}


Disconnect-ExchangeOnline -Confirm:$true 
