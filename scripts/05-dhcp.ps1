# STEP 5 - installs DHCP, authorizes it in AD, creates the scope and its options. Safe to run again.
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\00-lab-settings.ps1"

Install-WindowsFeature DHCP -IncludeManagementTools
netsh dhcp add securitygroups | Out-Null          # creates DHCP Administrators / DHCP Users groups
Restart-Service DHCPServer

if (-not (Get-DhcpServerInDC | Where-Object IPAddress -eq $ServerIP)) {
  Add-DhcpServerInDC -DnsName "$ServerName.$LabDomain" -IPAddress $ServerIP
}
# Tells Server Manager the post-install wizard is done (removes the yellow warning flag)
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12" -Name ConfigurationState -Value 2

if (-not (Get-DhcpServerv4Scope -ScopeId $NetworkId -ErrorAction SilentlyContinue)) {
  Add-DhcpServerv4Scope -Name "Lab-LAN" -StartRange $ScopeStart -EndRange $ScopeEnd `
    -SubnetMask 255.255.255.0 -LeaseDuration 8.00:00:00 -State Active
}
Set-DhcpServerv4OptionValue -ScopeId $NetworkId -Router $Gateway -DnsServer $ServerIP -DnsDomain $LabDomain
# Register client names in DNS automatically
Set-DhcpServerv4DnsSetting -ScopeId $NetworkId -DynamicUpdates Always -DeleteDnsRRonLeaseExpiry $true

Get-DhcpServerv4Scope | Format-Table ScopeId, Name, StartRange, EndRange, State
Get-DhcpServerv4OptionValue -ScopeId $NetworkId | Format-Table OptionId, Name, Value
Write-Host "Now start the client VM (see README step 9)."
