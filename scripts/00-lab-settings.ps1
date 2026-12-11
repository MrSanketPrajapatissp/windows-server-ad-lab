# Shared settings, loaded by every other script. Change values here only.
$LabDomain     = "lab.local"
$LabNetbios    = "LAB"
$DomainDN      = "DC=lab,DC=local"
$ServerName    = "DC01"
$ServerIP      = "192.168.50.10"
$PrefixLength  = 24
$Gateway       = "192.168.50.1"       # no real router on an internal lab network; harmless
$NetworkId     = "192.168.50.0"
$ScopeStart    = "192.168.50.100"
$ScopeEnd      = "192.168.50.200"
$WebIP         = "192.168.50.20"
