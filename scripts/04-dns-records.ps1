# STEP 4 - reverse lookup zone, an A record with PTR, and a CNAME. Then tests them. Safe to run again.
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\00-lab-settings.ps1"

$rev = "50.168.192.in-addr.arpa"
if (-not (Get-DnsServerZone -Name $rev -ErrorAction SilentlyContinue)) {
  Add-DnsServerPrimaryZone -NetworkId "$NetworkId/$PrefixLength" -ReplicationScope Domain
}
# PTR for the DC itself (the forest install does not create one)
if (-not (Get-DnsServerResourceRecord -ZoneName $rev -Name "10" -ErrorAction SilentlyContinue)) {
  Add-DnsServerResourceRecordPtr -ZoneName $rev -Name "10" -PtrDomainName "$ServerName.$LabDomain"
}
if (-not (Get-DnsServerResourceRecord -ZoneName $LabDomain -Name "web01" -ErrorAction SilentlyContinue)) {
  Add-DnsServerResourceRecordA -ZoneName $LabDomain -Name "web01" -IPv4Address $WebIP -CreatePtr
}
if (-not (Get-DnsServerResourceRecord -ZoneName $LabDomain -Name "intranet" -ErrorAction SilentlyContinue)) {
  Add-DnsServerResourceRecordCName -ZoneName $LabDomain -Name "intranet" -HostNameAlias "web01.$LabDomain"
}

Write-Host "`n--- Tests (each should return an answer) ---"
Resolve-DnsName "web01.$LabDomain" -Server 127.0.0.1 | Format-Table Name, Type, IPAddress
Resolve-DnsName "intranet.$LabDomain" -Server 127.0.0.1 | Format-Table Name, Type, NameHost, IPAddress
Resolve-DnsName $WebIP -Server 127.0.0.1 | Format-Table Name, Type, NameHost
Resolve-DnsName "_ldap._tcp.dc._msdcs.$LabDomain" -Type SRV -Server 127.0.0.1 | Format-Table Name, Type, NameTarget
