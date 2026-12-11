# STEP 3 - creates OUs, a security group and two test users. Safe to run again.
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\00-lab-settings.ps1"
Import-Module ActiveDirectory

foreach ($ou in "IT", "Finance", "Lab-Computers") {
  if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ou'" -SearchBase $DomainDN -SearchScope OneLevel)) {
    New-ADOrganizationalUnit -Name $ou -Path $DomainDN; Write-Host "Created OU $ou"
  }
}
if (-not (Get-ADGroup -Filter "Name -eq 'IT-Admins'")) {
  New-ADGroup -Name "IT-Admins" -GroupScope Global -GroupCategory Security -Path "OU=IT,$DomainDN"
}

Write-Host "Password for the test users: 8+ chars with upper, lower, digit and symbol, e.g. Welcome@2026"
$pw = Read-Host "Initial user password" -AsSecureString
$users = @(
  @{ Sam = "asha.it";  Given = "Asha"; Sur = "IT";      OU = "IT" },
  @{ Sam = "ravi.fin"; Given = "Ravi"; Sur = "Finance"; OU = "Finance" }
)
foreach ($u in $users) {
  if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.Sam)'")) {
    New-ADUser -Name "$($u.Given) $($u.Sur)" -GivenName $u.Given -Surname $u.Sur `
      -SamAccountName $u.Sam -UserPrincipalName "$($u.Sam)@$LabDomain" `
      -Path "OU=$($u.OU),$DomainDN" -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true
    Write-Host "Created user $($u.Sam)"
  }
}
Add-ADGroupMember -Identity "IT-Admins" -Members "asha.it"

# New computers that join the domain land in Lab-Computers instead of the default Computers container
redircmp "OU=Lab-Computers,$DomainDN"

Get-ADUser -Filter * -SearchBase $DomainDN | Where-Object DistinguishedName -like "*OU=*" | Format-Table Name, SamAccountName, DistinguishedName -AutoSize
