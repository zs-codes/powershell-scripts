Connect-ExchangeOnline -UserPrincipalName zhivko.simeonov@iodigital.com

Import-Csv “C:\temp\dxxxxx.csv” | foreach{Add-DistributionGroupMember -Identity $_.DL -Member $_.UPN}

#Get-DistributionGroupMember -Identity "Rooms Eindhoven" | Select DisplayName, PrimarySMTPAddress
#Add-DistributionGroupMember -Identity "Rooms Eindhoven" -Member workshopcorner.eindhoven
#$Members = Get-UnifiedGroupLinks -Identity "Finance Updates BE" -LinkType Members | Select Displayname, PrimarySMTPAddress

#Get all distribution lists + members


$CSVFilePath = "C:\Temp\LVB-DL-Members.csv"
 Try
    {
    $Result=@()
    $DistributionGroups = Get-DistributionGroup -ResultSize Unlimited
    $GroupsCount = $DistributionGroups.Count
    $Counter = 1
    $DistributionGroups | ForEach-Object {
        Write-Progress -Activity "Processing Distribution List: $($_.DisplayName)" -Status "$Counter out of $GroupsCount completed" -PercentComplete (($Counter/$GroupsCount)*100)
        $Group = $_
        Get-DistributionGroupMember -Identity $Group.Name -ResultSize Unlimited | ForEach-Object {
            $member = $_
            $Result += New-Object PSObject -property @{
            GroupName = $Group.Name
            GroupEmail = $Group.PrimarySmtpAddress
            Member = $Member.Name
            EmailAddress = $Member.PrimarySMTPAddress
            RecipientType= $Member.RecipientType
            }
        }
    $Counter++
    }
    $Result | Export-CSV $CSVFilePath -NoTypeInformation -Encoding UTF8
}
Catch {
    write-host -f Red "Error:" $_.Exception.Message
}