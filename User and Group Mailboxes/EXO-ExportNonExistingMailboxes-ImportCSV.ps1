Connect-ExchangeOnline -UserPrincipalName zhivko.simeonov@iodigital.com

# Define the path to the CSV file
$csvPath = "C:\temp\ProphetsMailboxes.csv"

# Import the CSV file
$mailboxes = Import-CSV $csvPath

# Initialize arrays to hold existing and non-existing mailboxes
$existingMailboxes = @()
$nonExistingMailboxes = @()

# Iterate over each mailbox in the CSV
foreach ($mailbox in $mailboxes) {
    try {
        # Attempt to get the mailbox
        $mb = Get-Mailbox $mailbox.Mailbox -ErrorAction Stop
        # If successful, add to the existing mailboxes array
        $existingMailboxes += $mb | Select-Object Name, EmailAddresses
    }
    catch {
        # If there's an error, add the mailbox to the non-existing mailboxes array
        $nonExistingMailboxes += $mailbox.Mailbox
    }
}

# Output the existing mailboxes
Write-Output "Existing Mailboxes:"
$existingMailboxes | Format-Table -AutoSize

# Output the non-existing mailboxes
Write-Output "Non-Existing Mailboxes:"
$nonExistingMailboxes | ForEach-Object { Write-Output $_ }

# Optionally, you can export the results to files
$existingMailboxes | Export-Csv "C:\temp\ExistingMailboxes.csv" -NoTypeInformation
$nonExistingMailboxes | Out-File "C:\temp\NonExistingMailboxes.txt"