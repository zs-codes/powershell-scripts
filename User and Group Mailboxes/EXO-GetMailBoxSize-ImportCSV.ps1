#EXO get mailbox size
connect-exchangeonline -userprincipalname zhivko.simeonov@iodigital.com

Import-CSV "C:\temp\LVB-users.csv" | foreach {Get-MailboxStatistics -Identity $_.UPN |Select-Object DisplayName,TotalItemSize } | Export-CSV "c:\temp\lvb-size.csv"

Disconnect-ExchangeOnline -Confirm