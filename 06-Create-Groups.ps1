# ============================================================
# Script: Create-Groups.ps1
# Purpose: Create Security and Distribution Groups
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Import Active Directory Module
Import-Module ActiveDirectory

# Get Domain Information
$DomainDN = (Get-ADDomain).DistinguishedName
$GroupsOU = "OU=Groups,OU=Resources,OU=LAB-CORP,$DomainDN"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Group Creation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Group definitions
$SecurityGroups = @(
    # Department Groups
    @{Name="IT-Department"; Description="IT Department Members"; Scope="Global"},
    @{Name="HR-Department"; Description="HR Department Members"; Scope="Global"},
    @{Name="Finance-Department"; Description="Finance Department Members"; Scope="Global"},
    @{Name="Sales-Department"; Description="Sales Department Members"; Scope="Global"},
    @{Name="Marketing-Department"; Description="Marketing Department Members"; Scope="Global"},
    @{Name="Operations-Department"; Description="Operations Department Members"; Scope="Global"},
    
    # IT Role-Based Groups
    @{Name="IT-Admins"; Description="IT Administrators with elevated privileges"; Scope="Global"},
    @{Name="IT-HelpDesk"; Description="IT Help Desk Team"; Scope="Global"},
    @{Name="IT-NetworkAdmins"; Description="Network Administration Team"; Scope="Global"},
    
    # Resource Access Groups
    @{Name="FileServer-ReadOnly"; Description="Read-only access to file server"; Scope="DomainLocal"},
    @{Name="FileServer-ReadWrite"; Description="Read-Write access to file server"; Scope="DomainLocal"},
    @{Name="FileServer-FullControl"; Description="Full control of file server"; Scope="DomainLocal"},
    
    # Application Access Groups
    @{Name="AppServer-Users"; Description="Application Server Users"; Scope="DomainLocal"},
    @{Name="Database-Admins"; Description="Database Administrators"; Scope="Global"},
    @{Name="VPN-Users"; Description="VPN Access Users"; Scope="Global"},
    @{Name="Remote-Desktop-Users"; Description="Remote Desktop Access"; Scope="DomainLocal"},
    
    # Management Groups
    @{Name="Managers"; Description="All Department Managers"; Scope="Global"},
    @{Name="Executives"; Description="Executive Leadership Team"; Scope="Global"},
    
    # Security Groups
    @{Name="Password-Never-Expires"; Description="Users with non-expiring passwords"; Scope="Global"},
    @{Name="Workstation-Admins"; Description="Local admin rights on workstations"; Scope="Global"}
)

$DistributionGroups = @(
    @{Name="All-Employees"; Description="All Company Employees"; Scope="Universal"},
    @{Name="IT-Team"; Description="IT Department Distribution List"; Scope="Universal"},
    @{Name="HR-Team"; Description="HR Department Distribution List"; Scope="Universal"},
    @{Name="Finance-Team"; Description="Finance Department Distribution List"; Scope="Universal"},
    @{Name="Sales-Team"; Description="Sales Department Distribution List"; Scope="Universal"},
    @{Name="Marketing-Team"; Description="Marketing Department Distribution List"; Scope="Universal"},
    @{Name="Company-Announcements"; Description="Company-Wide Announcements"; Scope="Universal"}
)

# Function to create security group
function Create-SecurityGroup {
    param($GroupData)
    
    try {
        if (Get-ADGroup -Filter "Name -eq '$($GroupData.Name)'" -ErrorAction SilentlyContinue) {
            Write-Host "  [!] Security group already exists: $($GroupData.Name)" -ForegroundColor Yellow
            return
        }
        
        New-ADGroup `
            -Name $GroupData.Name `
            -GroupScope $GroupData.Scope `
            -GroupCategory Security `
            -Description $GroupData.Description `
            -Path $GroupsOU
        
        Write-Host "  [✓] Created Security Group: $($GroupData.Name)" -ForegroundColor Green
    } catch {
        Write-Host "  [✗] Failed to create: $($GroupData.Name) - $_" -ForegroundColor Red
    }
}

# Function to create distribution group
function Create-DistributionGroup {
    param($GroupData)
    
    try {
        if (Get-ADGroup -Filter "Name -eq '$($GroupData.Name)'" -ErrorAction SilentlyContinue) {
            Write-Host "  [!] Distribution group already exists: $($GroupData.Name)" -ForegroundColor Yellow
            return
        }
        
        New-ADGroup `
            -Name $GroupData.Name `
            -GroupScope $GroupData.Scope `
            -GroupCategory Distribution `
            -Description $GroupData.Description `
            -Path $GroupsOU
        
        Write-Host "  [✓] Created Distribution Group: $($GroupData.Name)" -ForegroundColor Green
    } catch {
        Write-Host "  [✗] Failed to create: $($GroupData.Name) - $_" -ForegroundColor Red
    }
}

# Create Security Groups
Write-Host "`n[1/3] Creating Security Groups..." -ForegroundColor Yellow
foreach ($Group in $SecurityGroups) {
    Create-SecurityGroup -GroupData $Group
}

# Create Distribution Groups
Write-Host "`n[2/3] Creating Distribution Groups..." -ForegroundColor Yellow
foreach ($Group in $DistributionGroups) {
    Create-DistributionGroup -GroupData $Group
}

# Add users to groups based on department
Write-Host "`n[3/3] Adding Users to Groups..." -ForegroundColor Yellow

try {
    # Get all users from Departments OU
    $DepartmentsOU = "OU=Departments,OU=LAB-CORP,$DomainDN"
    $AllUsers = Get-ADUser -Filter * -SearchBase $DepartmentsOU -Properties Department
    
    foreach ($User in $AllUsers) {
        if ($User.Department) {
            $DeptGroup = "$($User.Department)-Department"
            $DistGroup = "$($User.Department)-Team"
            
            # Add to security group
            try {
                Add-ADGroupMember -Identity $DeptGroup -Members $User -ErrorAction Stop
                Write-Host "  [✓] Added $($User.Name) to $DeptGroup" -ForegroundColor Green
            } catch {
                Write-Host "  [!] Could not add to $DeptGroup" -ForegroundColor Yellow
            }
            
            # Add to distribution group
            try {
                Add-ADGroupMember -Identity $DistGroup -Members $User -ErrorAction Stop
                Write-Host "  [✓] Added $($User.Name) to $DistGroup" -ForegroundColor Green
            } catch {
                Write-Host "  [!] Could not add to $DistGroup" -ForegroundColor Yellow
            }
        }
    }
    
    # Add all employees to All-Employees distribution group
    Add-ADGroupMember -Identity "All-Employees" -Members $AllUsers
    Write-Host "  [✓] Added all users to All-Employees group" -ForegroundColor Green
    
} catch {
    Write-Host "  [!] Error adding users to groups: $_" -ForegroundColor Yellow
}

# Add specific users to IT-Admins group
try {
    $ITManager = Get-ADUser -Filter "Title -eq 'IT Manager'"
    $NetworkAdmin = Get-ADUser -Filter "Title -eq 'Network Administrator'"
    
    if ($ITManager) {
        Add-ADGroupMember -Identity "IT-Admins" -Members $ITManager
        Write-Host "  [✓] Added IT Manager to IT-Admins" -ForegroundColor Green
    }
    
    if ($NetworkAdmin) {
        Add-ADGroupMember -Identity "IT-Admins" -Members $NetworkAdmin
        Write-Host "  [✓] Added Network Administrator to IT-Admins" -ForegroundColor Green
    }
} catch {
    Write-Host "  [!] Error adding IT admins: $_" -ForegroundColor Yellow
}

# Display groups summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Group Creation Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nSecurity Groups:" -ForegroundColor Yellow
Get-ADGroup -Filter "GroupCategory -eq 'Security'" -SearchBase $GroupsOU |
    Select-Object Name, GroupScope, Description |
    Format-Table -AutoSize

Write-Host "`nDistribution Groups:" -ForegroundColor Yellow
Get-ADGroup -Filter "GroupCategory -eq 'Distribution'" -SearchBase $GroupsOU |
    Select-Object Name, GroupScope, Description |
    Format-Table -AutoSize

Write-Host "`nGroup Creation Complete!" -ForegroundColor Green
