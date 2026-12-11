# Run on the CLIENT VM (Windows 11 Enterprise/Pro), PowerShell as Administrator.
# Joins lab.local. You will be asked for LAB\Administrator's password. The client restarts.
$ErrorActionPreference = "Stop"
ipconfig /renew | Out-Null
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -like "192.168.50.*").IPAddress
if (-not $ip) { throw "No 192.168.50.x address from DHCP. Check: client on the same internal network as DC01, DHCP step 5 done." }
Write-Host "Client IP: $ip"
Resolve-DnsName lab.local | Out-Null   # fails here = client DNS is not 192.168.50.10
Add-Computer -DomainName "lab.local" -Credential "LAB\Administrator" -Restart
