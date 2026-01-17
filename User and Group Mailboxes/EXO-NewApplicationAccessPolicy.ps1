Connect-ExchangeOnline -userprincipalname zhivko@iodigital.com

#Create a policy to limit the Azure app to specific mail enabled security group members

New-ApplicationAccessPolicy -AppId {3dbc2ae1-7198-45ed-9f9f-d86ba3ec35b5} -PolicyScopeGroupId it@iodigital.com -AccessRight RestrictAccess -Description "Restrict this app to members of distribution group {Group Name}."

# Test access right of an application to a specific user/mailbox.

Test-ApplicationAccessPolicy -Identity it@iodigital.com -appid {3dbc2ae1-7198-45ed-9f9f-d86ba3ec35b5}

Disconnect-ExchangeOnline -Confirm