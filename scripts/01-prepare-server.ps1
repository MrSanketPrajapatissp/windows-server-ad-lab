# STEP 1 - run on the server VM, in PowerShell as Administrator. The server restarts at the end.
# Sets a fixed IP, points DNS at itself, renames the computer to DC01.
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\00-lab-settings.ps1"

$nic = Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1
if (-not $nic) { throw "No connected network adapter. Check the VM network settings." }
Write-Host "Using adapter: $($nic.Name)"

# Remove any address DHCP gave the adapter, then set the fixed one
Set-NetIPInterface -InterfaceIndex $nic.ifIndex -Dhcp Disabled
Get-NetIPAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Remove-NetIPAddress -Confirm:$false
Get-NetRoute -InterfaceIndex $nic.ifIndex -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue | Remove-NetRoute -Confirm:$false
New-NetIPAddress -InterfaceIndex $nic.ifIndex -IPAddress $ServerIP -PrefixLength $PrefixLength -DefaultGateway $Gateway | Out-Null
Set-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -ServerAddresses 127.0.0.1

Get-NetIPConfiguration -InterfaceIndex $nic.ifIndex
if ($env:COMPUTERNAME -ne $ServerName) {
  Write-Host "Renaming to $ServerName and restarting in 10 seconds..."
  Rename-Computer -NewName $ServerName -Force
  Start-Sleep 10; Restart-Computer -Force
} else { Write-Host "Name already $ServerName. Go to step 2." }
