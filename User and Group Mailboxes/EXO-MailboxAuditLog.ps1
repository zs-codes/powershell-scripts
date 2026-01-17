Connect-ExchangeOnline -UserPrincipalName zhivko.simeonov@iodigital.com

$AuditLogAgeLimit = 365

Get-Mailbox -ResultSize Unlimited | Set-Mailbox -AuditEnabled $true -AuditLogAgeLimit $AuditLogAgeLimit