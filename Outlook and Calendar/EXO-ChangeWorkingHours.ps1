<#
.SYNOPSIS
    Configure working hours for a user's mailbox.

.DESCRIPTION
    This script sets the working hours, days, and timezone for a user's calendar.
    These settings affect how the user's availability appears to others.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or Global Administrator
#>

# Configuration variables - update these before running
$adminUPN = "admin@contoso.com"
$userMailbox = "user@contoso.com"
$startTime = "08:30:00"
$endTime = "17:30:00"
$workDays = "Monday, Tuesday, Wednesday, Thursday, Friday"
$timeZone = "W. Europe Standard Time"

Connect-ExchangeOnline -UserPrincipalName $adminUPN

# Set the working hours for the user
Set-MailboxCalendarConfiguration -Identity $userMailbox `
    -WorkingHoursStartTime $startTime `
    -WorkingHoursEndTime $endTime `
    -WorkDays $workDays `
    -WorkingHoursTimeZone $timeZone

# Verify the settings
Get-MailboxCalendarConfiguration -Identity $userMailbox | Select-Object WorkingHoursStartTime, WorkingHoursEndTime, WorkDays, WorkingHoursTimeZone

Disconnect-ExchangeOnline -Confirm:$true