# Windows Server Active Directory Infrastructure Lab
## Complete PowerShell Automation Scripts

---

## 📋 Project Overview

This collection of PowerShell scripts automates the deployment and configuration of a complete Windows Server 2019 Active Directory infrastructure, including:

- **Active Directory Domain Services (AD DS)**
- **DNS Server Configuration**
- **DHCP Server Configuration**
- **Organizational Units (OUs)**
- **User Account Management**
- **Security Groups and Distribution Lists**
- **Group Policy Objects (GPOs)**
- **Administrative Automation Tasks**

---

## 🖥️ Lab Environment Requirements

### Hardware/Virtual Machine
- **CPU**: 2+ cores
- **RAM**: 4GB minimum (8GB recommended)
- **Disk**: 60GB minimum
- **Network**: Static IP configuration

### Software
- **OS**: Windows Server 2019 (Standard or Datacenter)
- **PowerShell**: 5.1 or later (included with Windows Server 2019)
- **Administrator Access**: Required for all scripts

### Network Configuration (Example)
```
IP Address: 10.0.0.10
Subnet Mask: 255.255.255.0
Default Gateway: 10.0.0.1
DNS: 127.0.0.1 (after DC promotion)
```

---

## 📂 Script Files

| Script | Purpose | Execution Order |
|--------|---------|----------------|
| `01-Install-ADDS-DomainController.ps1` | Install AD DS and promote to DC | 1st |
| `02-Configure-DNS.ps1` | Configure DNS zones and records | 2nd (after reboot) |
| `03-Configure-DHCP.ps1` | Install and configure DHCP server | 3rd |
| `04-Create-OUStructure.ps1` | Create organizational unit structure | 4th |
| `05-Create-Users.ps1` | Create user accounts | 5th |
| `06-Create-Groups.ps1` | Create security/distribution groups | 6th |
| `07-Configure-GroupPolicies.ps1` | Create and configure GPOs | 7th |
| `08-Admin-AutomationTasks.ps1` | Automated maintenance tasks | Ongoing |

---

## 🚀 Quick Start Guide

### Step 1: Initial Preparation

1. **Install Windows Server 2019** on your physical or virtual machine
2. **Configure static IP address**:
   ```powershell
   New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 10.0.0.10 -PrefixLength 24 -DefaultGateway 10.0.0.1
   Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 8.8.8.8,8.8.4.4
   ```
3. **Set computer name** (optional):
   ```powershell
   Rename-Computer -NewName "DC01" -Restart
   ```

### Step 2: Execute Scripts in Order

#### Script 1: Install AD DS and Domain Controller
```powershell
# Run as Administrator
Set-ExecutionPolicy Bypass -Scope Process -Force
.\01-Install-ADDS-DomainController.ps1
```

**What it does:**
- Installs Active Directory Domain Services role
- Installs DNS Server role
- Promotes server to domain controller
- Creates new forest: `lab.local`
- **Server will automatically reboot**

**After reboot, wait 5-10 minutes for AD DS services to fully start**

---

#### Script 2: Configure DNS
```powershell
# After DC01 has rebooted and AD DS is running
.\02-Configure-DNS.ps1
```

**What it does:**
- Configures DNS forwarders (Google DNS)
- Creates reverse lookup zones
- Creates DNS A and CNAME records
- Enables DNS scavenging

**Customization needed:**
- Edit IP addresses to match your network
- Update zone names if using different subnet

---

#### Script 3: Configure DHCP
```powershell
.\03-Configure-DHCP.ps1
```

**What it does:**
- Installs DHCP Server role
- Authorizes DHCP in Active Directory
- Creates DHCP scope (10.0.0.100 - 10.0.0.200)
- Configures DHCP options (gateway, DNS, domain)
- Creates sample reservations

**Customization needed:**
- Update scope ranges for your network
- Modify gateway and DNS server IPs
- Adjust reservation MAC addresses

---

#### Script 4: Create OU Structure
```powershell
.\04-Create-OUStructure.ps1
```

**What it does:**
- Creates organizational hierarchy:
  ```
  LAB-CORP
  ├── Departments
  │   ├── IT
  │   ├── HR
  │   ├── Finance
  │   ├── Sales
  │   ├── Marketing
  │   └── Operations
  ├── Resources
  │   ├── Computers
  │   ├── Servers
  │   ├── Groups
  │   └── Service Accounts
  ├── Disabled Accounts
  └── Quarantine
  ```

---

#### Script 5: Create Users
```powershell
.\05-Create-Users.ps1
```

**What it does:**
- Creates 17 sample user accounts across all departments
- Sets default password: `P@ssw0rd123!`
- Forces password change at first logon
- Configures user properties (department, title, email)

**Sample Users:**
- IT: John Smith (jsmith), Sarah Johnson (sjohnson), etc.
- HR: Jennifer Brown (jbrown), David Miller (dmiller), etc.
- Finance: Robert Martinez (rmartinez), Amanda Garcia (agarcia), etc.
- Sales, Marketing, Operations teams

**Customization:**
- Edit the `$Users` array to add/modify users
- Change default password if needed

---

#### Script 6: Create Groups
```powershell
.\06-Create-Groups.ps1
```

**What it does:**
- Creates security groups (department, role-based, resource access)
- Creates distribution groups (email lists)
- Automatically adds users to department groups
- Configures IT admin groups

**Groups created:**
- Department groups (IT-Department, HR-Department, etc.)
- Role-based groups (IT-Admins, IT-HelpDesk, Managers, etc.)
- Resource access groups (FileServer-ReadOnly, VPN-Users, etc.)
- Distribution lists (All-Employees, department teams)

---

#### Script 7: Configure Group Policies
```powershell
.\07-Configure-GroupPolicies.ps1
```

**What it does:**
- Creates 7 Group Policy Objects:
  1. **Default Domain Password Policy** - Enforces strong passwords
  2. **Desktop Lockdown Policy** - Restricts control panel, command prompt, registry
  3. **Screen Saver Lock Policy** - Auto-lock after 10 minutes
  4. **Windows Update Policy** - Automatic updates at 3 AM
  5. **Windows Firewall Policy** - Enables firewall with secure defaults
  6. **Network Drive Mapping Policy** - Framework for drive mappings
  7. **Advanced Audit Policy** - Security event logging

**Important:** Some GPO settings require additional configuration via Group Policy Management Console (GPMC) GUI.

---

#### Script 8: Administrative Automation
```powershell
.\08-Admin-AutomationTasks.ps1
```

**What it does:**
- Interactive menu for common admin tasks:
  1. Generate user account reports
  2. Disable inactive users (90+ days)
  3. Reset user passwords
  4. Unlock locked accounts
  5. Check expiring passwords
  6. Generate group membership reports
  7. Check AD replication status
  8. Backup Group Policy Objects

**Usage:**
- Run with no parameters for interactive menu
- Generates reports in `C:\ADReports\`
- Creates GPO backups in `C:\GPOBackups\`

---

## 🔧 Configuration Variables

### Update These Before Running Scripts:

#### Network Settings
```powershell
# In DNS and DHCP scripts
$ServerIP = "10.0.0.10"          # Your DC IP
$RouterIP = "10.0.0.1"           # Your gateway
$SubnetMask = "255.255.255.0"
$ScopeID = "10.0.0.0"
$StartRange = "10.0.0.100"
$EndRange = "10.0.0.200"
```

#### Domain Settings
```powershell
# In AD DS installation script
$DomainName = "lab.local"
$DomainNetBIOSName = "LAB"
$SafeModePassword = "P@ssw0rd123!"  # DSRM password
```

#### User Settings
```powershell
# In user creation script
$DefaultPassword = "P@ssw0rd123!"   # Initial password for all users
```

---

## 📊 Verification Commands

After running all scripts, verify your configuration:

```powershell
# Check AD DS installation
Get-ADDomain
Get-ADForest

# View all users
Get-ADUser -Filter * | Select-Object Name, SamAccountName, Enabled

# View all groups
Get-ADGroup -Filter * | Select-Object Name, GroupScope, GroupCategory

# View OUs
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName

# Check DNS zones
Get-DnsServerZone

# Check DHCP scopes
Get-DhcpServerv4Scope

# View GPOs
Get-GPO -All | Select-Object DisplayName, GpoStatus

# Check replication
Get-ADReplicationPartnerMetadata -Target $env:COMPUTERNAME

# Force GPO update on clients
gpupdate /force

# View applied GPOs on a computer
gpresult /r
```

---

## 🛡️ Security Best Practices

### Implemented in Scripts:
✅ Strong password policy requirements
✅ Firewall enabled by default
✅ Audit logging configured
✅ Screen lock after inactivity
✅ Automatic Windows updates
✅ Protected OUs from accidental deletion
✅ Password change required at first logon

### Additional Recommendations:
- [ ] Change all default passwords immediately
- [ ] Implement multi-factor authentication (MFA)
- [ ] Regular backup schedule for AD database
- [ ] Monitor security event logs daily
- [ ] Keep Windows Server updated with latest patches
- [ ] Use BitLocker for disk encryption
- [ ] Implement least privilege access model
- [ ] Regular security audits

---

## 🔐 Default Credentials

**Domain Administrator:**
- Username: `Administrator`
- Password: Set during Windows Server installation

**All Created Users:**
- Password: `P@ssw0rd123!`
- Must change at first logon

**DSRM (Directory Services Restore Mode):**
- Password: `P@ssw0rd123!` (set in Script 01)

⚠️ **CHANGE ALL DEFAULT PASSWORDS IN PRODUCTION!**

---

## 📝 Troubleshooting

### Common Issues:

**1. Scripts won't run - Execution Policy Error**
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
```

**2. AD DS services not starting after reboot**
- Wait 5-10 minutes for services to initialize
- Check Event Viewer: Applications and Services Logs > Directory Service

**3. DHCP authorization fails**
```powershell
# Re-authorize manually
Add-DhcpServerInDC -DnsName "DC01.lab.local" -IPAddress 10.0.0.10
```

**4. GPO not applying to computers**
```powershell
# On client computer
gpupdate /force
gpresult /r
```

**5. DNS resolution issues**
```powershell
# Check DNS server
Get-DnsServerZone
Test-DnsServer -IPAddress 10.0.0.10
```

**6. Users can't log in**
- Verify user account is enabled: `Get-ADUser -Identity username`
- Check password: `Unlock-ADAccount -Identity username`
- Verify client DNS points to DC

---

## 📈 Performance Monitoring

```powershell
# Monitor AD DS performance
Get-ADDomainController | Select-Object Name, IPv4Address, OperatingSystem

# Check system resources
Get-Counter '\Processor(_Total)\% Processor Time'
Get-Counter '\Memory\Available MBytes'

# Monitor DNS
Get-DnsServerStatistics

# Check DHCP statistics
Get-DhcpServerv4Statistics
```

---

## 🔄 Maintenance Schedule

### Daily:
- Review security event logs
- Check AD replication status
- Monitor disk space

### Weekly:
- Generate user account reports
- Check for locked/disabled accounts
- Review expiring passwords
- Verify backup success

### Monthly:
- Audit group memberships
- Review and clean up inactive accounts
- Update Group Policies
- Test disaster recovery procedures
- Apply Windows Updates

---

## 📚 Additional Resources

### Microsoft Documentation:
- [Active Directory Domain Services](https://docs.microsoft.com/en-us/windows-server/identity/ad-ds/)
- [Group Policy Overview](https://docs.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/)
- [DNS on Windows Server](https://docs.microsoft.com/en-us/windows-server/networking/dns/)
- [DHCP on Windows Server](https://docs.microsoft.com/en-us/windows-server/networking/technologies/dhcp/)

### PowerShell Modules:
- ActiveDirectory Module
- DnsServer Module
- DhcpServer Module
- GroupPolicy Module

---

## 🎓 Learning Objectives Achieved

By completing this lab, you will have hands-on experience with:

✅ Installing and configuring Windows Server 2019
✅ Deploying Active Directory Domain Services
✅ Creating and managing domain controllers
✅ Designing and implementing OU structures
✅ Creating and managing user accounts and groups
✅ Configuring DNS for Active Directory
✅ Deploying and managing DHCP services
✅ Creating and linking Group Policy Objects
✅ Automating administrative tasks with PowerShell
✅ Implementing security best practices
✅ Troubleshooting common Active Directory issues

---

## 🤝 Contributing

Feel free to modify these scripts for your specific environment. Common customizations:

- Different domain names
- Custom OU structures
- Additional user attributes
- More complex GPO configurations
- Integration with other services (Exchange, SharePoint, etc.)

---

## ⚠️ Disclaimer

These scripts are designed for **lab and testing environments**. Always:
- Test thoroughly before using in production
- Backup your system before running scripts
- Review and understand each script before execution
- Customize security settings for your organization
- Follow your organization's change management procedures

---

## 📧 Support

For issues or questions:
1. Check the troubleshooting section
2. Review PowerShell error messages
3. Consult Windows Server event logs
4. Review Microsoft documentation

---

## 📄 License

These scripts are provided for educational purposes. Use at your own risk.

---

**Version:** 1.0
**Last Updated:** 2024
**Compatible with:** Windows Server 2019, Windows Server 2022

---

## ✅ Project Completion Checklist

- [ ] Windows Server 2019 installed
- [ ] Static IP configured
- [ ] Script 01: AD DS installed and DC promoted
- [ ] Server rebooted successfully
- [ ] Script 02: DNS configured
- [ ] Script 03: DHCP configured and authorized
- [ ] Script 04: OU structure created
- [ ] Script 05: User accounts created
- [ ] Script 06: Groups created and populated
- [ ] Script 07: Group Policies created and linked
- [ ] Script 08: Administrative tasks tested
- [ ] All default passwords changed
- [ ] Verification commands run successfully
- [ ] Documentation completed


