# Windows Server Lab: Active Directory, DNS and DHCP on One Server

A beginner guide. Follow the steps in order; each one says what you should see. Total time: about 3-4 hours, most of it installs. Cost: Rs 0.

**Status: not done yet.** Tick each box only after you have done it yourself.

---

## What you will build

```
            VirtualBox "Internal Network" named labnet  (192.168.50.0/24, no internet)
 +-----------------------------------+            +------------------------------+
 | DC01  Windows Server 2025         |            | CLIENT01  Windows 11 Ent.    |
 | 192.168.50.10 (fixed)             |  <------>  | gets IP from DC01's DHCP     |
 | Active Directory  lab.local       |            | joins domain lab.local       |
 | DNS   (resolves lab.local names)  |            | users log in as LAB\asha.it  |
 | DHCP  (hands out .100 - .200)     |            |                              |
 +-----------------------------------+            +------------------------------+
```

| Term | Plain meaning |
|---|---|
| Active Directory (AD) | Central list of users, computers and groups; one password works on every domain PC |
| Domain controller (DC) | The server that runs AD and checks logins |
| DNS | Turns names (web01.lab.local) into IP addresses. AD cannot work without it |
| DHCP | Gives computers an IP address, gateway and DNS server automatically |
| OU | A folder inside AD for organizing users/computers and applying policies |
| GPO | Group Policy: settings pushed from the DC to users/computers in an OU |

---

## Step 0. What you need (download first, about 12 GB)

| Item | Where | Notes |
|---|---|---|
| PC with 16 GB RAM, 80 GB free disk, virtualization on in BIOS | your laptop | 8 GB RAM works if you run the client with 2 GB |
| Oracle VirtualBox 7.x | virtualbox.org/wiki/Downloads | Use this on Windows 11 Home (Home has no Hyper-V) |
| Windows Server 2025 Evaluation ISO (180 days free) | Microsoft Evaluation Center: search "Windows Server 2025 evaluation" | 2022 also works; every command below is the same |
| Windows 11 Enterprise Evaluation ISO (90 days free) | Microsoft Evaluation Center: search "Windows 11 Enterprise evaluation" | **Home edition cannot join a domain.** Enterprise or Pro only |

If VirtualBox says "VT-x is not available": turn on Intel VT-x / AMD-V (SVM) in the BIOS. If it still fails, turn off "Memory integrity" in Windows Security > Device security > Core isolation, then reboot.

---

## Step 1. Create the server VM
- [ ] VirtualBox > **New**
  - Name `DC01`, ISO image: the Server ISO, tick **Skip Unattended Installation**
  - Memory 4096 MB, CPUs 2, Disk 60 GB
- [ ] **Settings > Network > Adapter 1**: Attached to **Internal Network**, Name `labnet`
- [ ] **Start**. Press a key when asked "Press any key to boot from CD".
- [ ] Choose **Windows Server 2025 Standard Evaluation (Desktop Experience)**. *Without "Desktop Experience" you get no GUI.*
- [ ] Custom install > the empty disk > Next. Wait 10-15 min.
- [ ] Set the Administrator password (example `Lab@Admin2026`; write it down).
- [ ] Log in (VirtualBox menu **Input > Keyboard > Insert Ctrl-Alt-Del**).
- [ ] VirtualBox menu **Devices > Insert Guest Additions CD**, run `VBoxWindowsAdditions.exe` from the CD drive, reboot. This makes the mouse and screen resizing work.

**Expected:** Windows desktop with Server Manager open.

## Step 2. Copy the scripts into the server
The VM has no internet by design. Use a shared folder:
- [ ] VM **Settings > Shared Folders > +**: Folder path = this `scripts` folder on your PC, tick **Auto-mount** and **Read-only**.
- [ ] Inside the VM it appears as a network drive (e.g. `E:` or `\\VBoxSvr\scripts`). Copy the whole folder to `C:\lab\scripts`.

## Step 3. Open PowerShell the right way
- [ ] Start > type **PowerShell** > right-click **Run as administrator**.
- [ ] Run once in every new window:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
cd C:\lab\scripts
Get-ChildItem | Unblock-File
```
*Why:* Windows blocks unsigned scripts copied from another machine. `-Scope Process` allows them only for this window.

## Step 4. Fixed IP and server name
- [ ] `.\01-prepare-server.ps1`

**Expected:** IPv4Address 192.168.50.10, DNSServer 127.0.0.1, then an automatic restart. After it, `hostname` shows `DC01`.
*Why a fixed IP:* every computer finds the DC through its IP; if it changed, logins would break.

## Step 5. Install Active Directory + DNS (creates lab.local)
- [ ] Open admin PowerShell again (repeat Step 3's three lines).
- [ ] `.\02-install-adds-dns.ps1`
- [ ] Enter a DSRM password (8+ chars, upper/lower/digit/symbol). This is the emergency recovery password.

**Expected:** yellow warnings about "delegation for this DNS server cannot be created" and "cryptography algorithms" are **normal** in a lab. The server restarts (it may take 5-10 minutes at "Applying computer settings").
- [ ] Log in now as **LAB\Administrator** (same password as before).

## Step 6. OUs, users and a group
- [ ] `.\03-ous-users-groups.ps1`. Password asked: e.g. `Welcome@2026`.

**Expected:** "Created OU IT / Finance / Lab-Computers", "Created user asha.it / ravi.fin", and a table of the two users.
- [ ] Check in the GUI: Server Manager > **Tools > Active Directory Users and Computers** > expand lab.local. You see the OUs and users.

## Step 7. DNS records
- [ ] `.\04-dns-records.ps1`

**Expected:** four answers: web01 = 192.168.50.20 (A), intranet = CNAME to web01, 192.168.50.20 = web01 (PTR), and an SRV record pointing to DC01 (this SRV record is how PCs find the domain controller).
- [ ] GUI: **Tools > DNS** > DC01 > Forward Lookup Zones > lab.local, and Reverse Lookup Zones.

## Step 8. DHCP
- [ ] `.\05-dhcp.ps1`

**Expected:** a scope 192.168.50.0 "Lab-LAN" State **Active**, options 3 (Router), 6 (DNS) and 15 (domain name).
- [ ] GUI: **Tools > DHCP** > dc01 > IPv4: green tick (authorized), Scope [192.168.50.0].

## Step 9. Client VM: get an IP from DHCP
- [ ] Create VM `CLIENT01`: Windows 11 Enterprise ISO, 4 GB RAM (2 GB if your PC has 8 GB), 2 CPUs, 64 GB disk. VirtualBox handles TPM and Secure Boot when you pick type "Windows 11 (64-bit)".
- [ ] Network: **Internal Network**, name `labnet` (same as DC01).
- [ ] Install Windows. With no internet, Windows may insist on a Microsoft account: choose **"Domain join instead"** or **"I don't have internet"** to create a local user. If neither shows, press `Shift+F10` and run `start ms-cxh:localonly`, then create a local account.
- [ ] Install Guest Additions (as in Step 1). Copy `client-join-domain.ps1` the same way as Step 2.
- [ ] In the client: `ipconfig /all`

**Expected:** IPv4 192.168.50.100-200, DNS Servers 192.168.50.10, Connection-specific DNS suffix lab.local. On DC01, Tools > DHCP > Address Leases shows the client.

## Step 10. Join the client to the domain
- [ ] On CLIENT01, admin PowerShell (Step 3 lines, `cd` to wherever you copied the script): `.\client-join-domain.ps1`
- [ ] Enter LAB\Administrator's password. The client restarts.
- [ ] At the login screen: **Other user** > `LAB\asha.it` / `Welcome@2026`. It forces a new password: that proves AD is enforcing policy.
- [ ] On DC01, ADUC > Lab-Computers OU: CLIENT01 is there.

Optional: `.\06-reserve-client.ps1` on DC01 with the client's MAC (from `ipconfig /all`, Physical Address) to give it a fixed 192.168.50.50.

## Step 11. Try the SOP
Follow [SOP-AD-user-password-reset.md](SOP-AD-user-password-reset.md):
- [ ] On CLIENT01, log in as `LAB\ravi.fin` with a wrong password 10+ times. In Windows Server 2025 / Windows 11 the default lockout policy is 10 bad attempts. If it never locks, set a policy: Tools > Group Policy Management > Default Domain Policy > Edit > Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies > Account Lockout Policy > threshold 5; then on DC01 `gpupdate /force`.
- [ ] Do the SOP: check, unlock, reset, verify.

## Step 12. Optional GPO
- [ ] Group Policy Management > right-click **Lab-Computers** > Create a GPO and Link it here > name `Lab-Lockscreen` > Edit > Computer Configuration > Policies > Administrative Templates > Control Panel > Personalization > **Do not display the lock screen** = Enabled.
- [ ] On CLIENT01: `gpupdate /force`, then `gpresult /r`: "Lab-Lockscreen" is listed under Applied Group Policy Objects.

## Step 13. Verify everything
- [ ] On DC01: `.\07-verify.ps1`

**Expected:** NTDS, DNS, DHCPServer, Netlogon, KDC **Running**; dcdiag lines say **passed test**; one lease for CLIENT01; CLIENT01 in OU Lab-Computers.

## Step 14. Screenshots (save in screenshots/)
1. Server Manager dashboard showing AD DS, DNS, DHCP  2. ADUC with OUs and users  3. DNS Manager zones  4. DHCP scope with lease  5. Client `ipconfig /all` + `whoami` showing `lab\asha.it`  6. `07-verify.ps1` output

## Step 15. Shut down / clean up
- VM window > close > **Power off the machine** (or Save state). Nothing costs money.
- To delete: VirtualBox > right-click VM > Remove > Delete all files.

---

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| Client gets 169.254.x.x | No DHCP reply. Both VMs on Internal Network `labnet`? DHCP authorized (Step 8 green tick)? Scope Active? |
| "An Active Directory Domain Controller for the domain could not be contacted" | Client DNS is not 192.168.50.10. Check `ipconfig /all`; `nslookup lab.local` must answer from 192.168.50.10 |
| Script "cannot be loaded because running scripts is disabled" | Run Step 3's `Set-ExecutionPolicy` line in that window |
| "The term 'Get-ADUser' is not recognized" | Step 5 not finished, or you are on the client. Run AD scripts on DC01 |
| Step 5 fails "password does not meet requirements" | Local Administrator password must be complex; change it (`net user Administrator *`) and rerun |
| Login says "The trust relationship ... failed" | Client was restored from an old snapshot. Rejoin it to the domain |
| Clock warnings / Kerberos errors | Client time must be within 5 minutes of DC01. `w32tm /resync` on the client |

## Interview questions this lab prepares you for
- Why must a DC have a fixed IP and point DNS to itself?
- What are A, CNAME, PTR and SRV records? Which one lets a PC find the DC?
- What does DHCP "authorize in AD" mean and why does it exist? (stops rogue DHCP servers)
- What is DORA? (Discover, Offer, Request, Acknowledge)
- Difference between an OU and a group?
- A user is locked out every 10 minutes after a password change: why? (old password cached on a phone, mapped drive or service; find the source with Event ID 4740)
