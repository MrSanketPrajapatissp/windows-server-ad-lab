# STEP 2 - installs Active Directory Domain Services + DNS and creates the forest lab.local.
# You will be asked for a DSRM (recovery) password: at least 8 chars, upper, lower, digit, symbol.
# The server restarts by itself. Afterwards log in as LAB\Administrator (same password as before).
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\00-lab-settings.ps1"

if ($env:COMPUTERNAME -ne $ServerName) { throw "Run step 1 first (computer name is $env:COMPUTERNAME)." }
if ((Get-CimInstance Win32_ComputerSystem).PartOfDomain) { Write-Host "Already a domain member. Go to step 3."; return }

Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools
Install-ADDSForest -DomainName $LabDomain -DomainNetbiosName $LabNetbios -InstallDns `
  -SafeModeAdministratorPassword (Read-Host "DSRM password" -AsSecureString) -Force
