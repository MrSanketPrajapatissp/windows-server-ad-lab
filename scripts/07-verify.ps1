# STEP 12 - health check of the whole lab. Every line should say Running / passed.
. "$PSScriptRoot\00-lab-settings.ps1"
Write-Host "--- Services ---"
Get-Service NTDS, DNS, DHCPServer, Netlogon, KDC | Format-Table Name, Status
Write-Host "--- Domain ---"
Get-ADDomain | Format-List DNSRoot, NetBIOSName, PDCEmulator
Write-Host "--- DNS tests (dcdiag) ---"
dcdiag /test:dns /s:$ServerName | Select-String "passed test|failed test"
Write-Host "--- DHCP ---"
Get-DhcpServerInDC
Get-DhcpServerv4Lease -ScopeId $NetworkId | Format-Table IPAddress, HostName, ClientId, AddressState
Write-Host "--- Computers in the domain ---"
Get-ADComputer -Filter * | Format-Table Name, DistinguishedName
