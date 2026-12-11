# SOP: Reset an Active Directory User Password / Unlock Account

| | |
|---|---|
| Purpose | Restore a user's access safely after a forgotten password or lockout |
| Scope | Domain user accounts in lab.local (not service or admin accounts) |
| Who | Service desk / ops with "Reset password" rights on the user's OU |
| Time | 5 minutes |

## 1. Verify the request
1. Ticket must exist (user, time, reason).
2. Verify identity by the approved method (callback to registered number, or manager approval). **Never reset on an unverified call or email.**
3. Privileged accounts (Domain Admins, IT-Admins) go to a senior admin.

## 2. Check the account
```powershell
Get-ADUser ravi.fin -Properties LockedOut, Enabled, PasswordExpired, PasswordLastSet, BadLogonCount, LastBadPasswordAttempt
```
- Disabled: stop. Ask the manager/HR why before re-enabling.
- Locked with many bad attempts in a short time: possible attack. Check Security log Event ID **4740** (lockout) and **4625** (failed logon) on the DC for the source computer before unlocking.

## 3. Unlock only (user knows the password)
```powershell
Unlock-ADAccount -Identity ravi.fin
```
GUI: Active Directory Users and Computers > user > Account tab > tick "Unlock account".

## 4. Reset the password
```powershell
Set-ADAccountPassword -Identity ravi.fin -Reset -NewPassword (Read-Host "Temp password" -AsSecureString)
Set-ADUser -Identity ravi.fin -ChangePasswordAtLogon $true
Unlock-ADAccount -Identity ravi.fin
```
GUI: right-click user > Reset Password > tick "User must change password at next logon" and "Unlock the user's account".
- Temporary password meets policy, is unique, and is given over a separate channel (phone/SMS), never in the ticket.

## 5. Verify
- User logs in and is forced to set a new password.
- `Get-ADUser ravi.fin -Properties LockedOut, PasswordLastSet` shows LockedOut False and a new PasswordLastSet.
- If it locks again within minutes: an old password is cached somewhere (mapped drive, phone mail, saved credential, scheduled task). Use the 4740 event's caller computer to find it.

## 6. Close
Record in the ticket: verification method, action (unlock / reset), time, and result. Do not record the password.
