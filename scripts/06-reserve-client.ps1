# STEP 10 (optional) - give the client a fixed address through a DHCP reservation.
# Get the MAC from the client's "ipconfig /all" (Physical Address), e.g. 08-00-27-AB-CD-EF
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\00-lab-settings.ps1"
$mac = Read-Host "Client MAC address (format 08-00-27-AB-CD-EF)"
Add-DhcpServerv4Reservation -ScopeId $NetworkId -IPAddress "192.168.50.50" -ClientId $mac -Name "client01"
Get-DhcpServerv4Reservation -ScopeId $NetworkId
Write-Host "On the client run: ipconfig /release ; ipconfig /renew   -> it should get 192.168.50.50"
