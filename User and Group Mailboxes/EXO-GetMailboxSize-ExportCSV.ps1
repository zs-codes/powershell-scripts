<#
.SYNOPSIS
    Export mailbox size statistics to CSV.

.DESCRIPTION
    This script retrieves mailbox size, item count, and last logon time
    for all user mailboxes and exports the data to a CSV file.

.NOTES
    Requires: ExchangeOnlineManagement module
    Permissions: Exchange Administrator or View-Only Recipients
#>

# Configuration variables - update before running
$adminUPN = "admin@contoso.com"
$exportPath = "$HOME\Mailbox-Statistics.csv"

Connect-ExchangeOnline -UserPrincipalName $adminUPN

$Result = @()
$mailboxes = Get-Mailbox -RecipientTypeDetails UserMailbox -ResultSize Unlimited
$totalmbx = $mailboxes.Count
$i = 1

$mailboxes | ForEach-Object {
    $mbx = $_
    $mbs = Get-MailboxStatistics -Identity $mbx.UserPrincipalName

    if ($mbs.LastLogonTime -eq $null) {
        $lt = "Never Logged In"
    }
    else {
        $lt = $mbs.LastLogonTime 
    }

    Write-Progress -Activity "Processing $($mbx.UserPrincipalName)" -Status "$i out of $totalmbx completed" -PercentComplete (($i / $totalmbx) * 100)
    $i++

    $Result += New-Object PSObject -Property @{
        UserPrincipalName = $mbx.UserPrincipalName
        TotalSize_GB      = [math]::Round(($mbs.TotalItemSize.ToString().Split('(')[1].Split(' ')[0].Replace(',', '') / 1GB), 2)
        TotalMessages     = $mbs.ItemCount
        LastLogonTime     = $lt 
    }
}

$Result | Select-Object UserPrincipalName, TotalSize_GB, TotalMessages, LastLogonTime |
Export-CSV $exportPath -NoTypeInformation -Encoding UTF8

Write-Host "Export completed: $exportPath" -ForegroundColor Green

Disconnect-ExchangeOnline -Confirm:$false
