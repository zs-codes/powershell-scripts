Connect-ExchangeOnline -UserPrincipalName ivaylo.valkov@iodigital.com

Import-Csv "c:\temp\utrecht-dl-alias.csv" | ForEach { Set-DistributionGroup -Identity $_.DL -EmailAddresses @{Add = $_.SMTP } }


