# Windows Server AD Lab - Quick Reference Commands

## 🚀 Script Execution Order

```powershell
# 1. Install AD DS and promote to DC (requires reboot)
.\01-Install-ADDS-DomainController.ps1

# 2. After reboot - Configure DNS
.\02-Configure-DNS.ps1

# 3. Configure DHCP
.\03-Configure-DHCP.ps1

# 4. Create OU structure
.\04-Create-OUStructure.ps1

# 5. Create users
.\05-Create-Users.ps1

# 6. Create groups
.\06-Create-Groups.ps1

# 7. Configure Group Policies
.\07-Configure-GroupPolicies.ps1

# 8. Run administrative tasks (menu-driven)
.\08-Admin-AutomationTasks.ps1
```

## 📋 Essential PowerShell Commands

### Active Directory Commands
```powershell
# View domain info
Get-ADDomain
Get-ADForest

# List all users
Get-ADUser -Filter * | Select Name, Enabled, Department

# List all groups
Get-ADGroup -Filter * | Select Name, GroupScope

# Find user
Get-ADUser -Identity "jsmith"

# Reset password
Set-ADAccountPassword -Identity "jsmith" -Reset

# Unlock account
Unlock-ADAccount -Identity "jsmith"

# Enable/Disable user
Enable-ADAccount -Identity "jsmith"
Disable-ADAccount -Identity "jsmith"

# Add user to group
Add-ADGroupMember -Identity "IT-Admins" -Members "jsmith"

# View group members
Get-ADGroupMember -Identity "IT-Admins"

# Find inactive users (90 days)
Search-ADAccount -AccountInactive -TimeSpan 90.00:00:00 -UsersOnly

# Find locked accounts
Search-ADAccount -LockedOut
```

### DNS Commands
```powershell
# View all zones
Get-DnsServerZone

# View DNS records
Get-DnsServerResourceRecord -ZoneName "lab.local"

# Add A record
Add-DnsServerResourceRecordA -Name "server01" -ZoneName "lab.local" -IPv4Address "10.0.0.50"

# Test DNS
Test-DnsServer -IPAddress 10.0.0.10
Resolve-DnsName "lab.local"
```

### DHCP Commands
```powershell
# View scopes
Get-DhcpServerv4Scope

# View leases
Get-DhcpServerv4Lease -ScopeId 10.0.0.0

# View scope options
Get-DhcpServerv4OptionValue -ScopeId 10.0.0.0

# Add reservation
Add-DhcpServerv4Reservation -ScopeId 10.0.0.0 -IPAddress 10.0.0.50 -ClientId "00-11-22-33-44-55" -Name "Printer"

# View statistics
Get-DhcpServerv4Statistics
```

### Group Policy Commands
```powershell
# List all GPOs
Get-GPO -All

# View GPO details
Get-GPOReport -Name "Desktop Lockdown Policy" -ReportType HTML -Path "C:\GPO-Report.html"

# Create GPO
New-GPO -Name "New Policy"

# Link GPO
New-GPLink -Name "New Policy" -Target "OU=IT,OU=Departments,OU=LAB-CORP,DC=lab,DC=local"

# Force GPO update on client
gpupdate /force

# View applied GPOs
gpresult /r
gpresult /h C:\GPResult.html

# Backup all GPOs
Backup-GPO -All -Path "C:\GPOBackup"
```

### Replication Commands
```powershell
# Check replication status
Get-ADReplicationPartnerMetadata -Target $env:COMPUTERNAME

# Force replication
repadmin /syncall /AdeP

# View replication partners
Get-ADReplicationConnection -Filter *
```

## 🔧 Network Configuration

### Set Static IP
```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 10.0.0.10 -PrefixLength 24 -DefaultGateway 10.0.0.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1
```

### View Network Config
```powershell
Get-NetIPAddress
Get-NetIPConfiguration
Get-DnsClientServerAddress
```

### Test Network Connectivity
```powershell
Test-Connection 8.8.8.8
Test-NetConnection -ComputerName "google.com" -Port 443
```

## 📊 Monitoring & Reports

### System Information
```powershell
# System info
Get-ComputerInfo

# Check services
Get-Service -Name "NTDS","DNS","DHCPServer"

# Event logs
Get-EventLog -LogName "Directory Service" -Newest 20
Get-EventLog -LogName "Security" -Newest 20
```

### Performance Counters
```powershell
Get-Counter '\Processor(_Total)\% Processor Time'
Get-Counter '\Memory\Available MBytes'
Get-Counter '\LogicalDisk(C:)\% Free Space'
```

### Generate Reports
```powershell
# User report
Get-ADUser -Filter * -Properties * | Export-Csv "C:\UserReport.csv" -NoTypeInformation

# Group membership report
Get-ADGroup -Filter * | ForEach-Object {
    Get-ADGroupMember -Identity $_ | Select-Object @{n='Group';e={$_.Name}}, Name
} | Export-Csv "C:\GroupMembershipReport.csv" -NoTypeInformation

# Computer report
Get-ADComputer -Filter * -Properties * | Export-Csv "C:\ComputerReport.csv" -NoTypeInformation
```

## 🛠️ Troubleshooting Commands

### AD DS Issues
```powershell
# Verify AD installation
Get-WindowsFeature -Name "AD-Domain-Services"

# Check DC functionality
dcdiag /v
dcdiag /test:dns

# Test domain controller
Test-ComputerSecureChannel -Verbose
```

### Service Management
```powershell
# Restart AD DS
Restart-Service NTDS -Force

# Restart DNS
Restart-Service DNS

# Restart DHCP
Restart-Service DHCPServer

# View service dependencies
Get-Service NTDS -DependentServices
```

### Permission Issues
```powershell
# Check user permissions
Get-Acl "AD:\DC=lab,DC=local" | Format-List

# Delegate control (example)
dsacls "OU=IT,OU=Departments,OU=LAB-CORP,DC=lab,DC=local" /G "LAB\IT-Admins:GA"
```

## 🔐 Security Commands

### Password Policy
```powershell
Get-ADDefaultDomainPasswordPolicy

Set-ADDefaultDomainPasswordPolicy -Identity lab.local -MinPasswordLength 12 -PasswordHistoryCount 24
```

### Account Lockout Policy
```powershell
Get-ADDefaultDomainPasswordPolicy | Select *Lockout*

Set-ADDefaultDomainPasswordPolicy -Identity lab.local -LockoutDuration 00:30:00 -LockoutThreshold 5
```

### Audit Policy
```powershell
auditpol /get /category:*

# Enable logon auditing
auditpol /set /category:"Logon/Logoff" /success:enable /failure:enable
```

## 📦 Backup & Recovery

### Backup Active Directory
```powershell
# Create system state backup
wbadmin start systemstatebackup -backupTarget:E: -quiet

# Schedule daily backup
wbadmin enable backup -addtarget:E: -schedule:02:00 -systemState -quiet
```

### Export/Import Users
```powershell
# Export users
Get-ADUser -Filter * -Properties * | Export-Csv "C:\ADUsers_Backup.csv" -NoTypeInformation

# Import users (requires CSV with correct format)
Import-Csv "C:\Users.csv" | ForEach-Object {
    New-ADUser -Name $_.Name -GivenName $_.FirstName -Surname $_.LastName -SamAccountName $_.Username
}
```

## 🎯 Default Credentials

```
Domain: lab.local
Domain Admin: Administrator
User Password: P@ssw0rd123!
DSRM Password: P@ssw0rd123!

Sample Users:
- jsmith (IT Manager)
- sjohnson (Network Admin)
- jbrown (HR Director)
- rmartinez (CFO)
- wanderson (Sales Manager)
```

## 📁 Important Paths

```
AD Database: C:\Windows\NTDS\
GPO Storage: C:\Windows\SYSVOL\
Reports: C:\ADReports\
GPO Backups: C:\GPOBackups\
Event Logs: Event Viewer > Applications and Services Logs
```

## ⚡ Quick Fixes

### Fix Time Sync
```powershell
w32tm /config /manualpeerlist:"time.windows.com" /syncfromflags:manual /reliable:yes /update
w32tm /resync
```

### Clear DNS Cache
```powershell
Clear-DnsClientCache
Clear-DnsServerCache
```

### Reset Network
```powershell
netsh int ip reset
netsh winsock reset
```

### Force AD Replication
```powershell
repadmin /syncall /AdeP
```

---

**💡 Pro Tips:**
- Always test changes in a lab environment first
- Keep regular backups of AD database
- Document all changes
- Use descriptive naming conventions
- Implement least privilege access
- Monitor security logs regularly

**📞 Emergency Recovery:**
- Boot to DSRM for AD repairs
- DSRM Password: P@ssw0rd123!
- Press F8 during boot > Directory Services Restore Mode
