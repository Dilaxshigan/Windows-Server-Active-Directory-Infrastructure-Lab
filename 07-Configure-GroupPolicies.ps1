# ============================================================
# Script: Configure-GroupPolicies.ps1
# Purpose: Create and configure Group Policy Objects (GPOs)
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Import Group Policy Module
Import-Module GroupPolicy

# Get Domain Information
$DomainDN = (Get-ADDomain).DistinguishedName
$DomainName = (Get-ADDomain).DNSRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Group Policy Configuration Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Function to create GPO
function Create-CustomGPO {
    param(
        [string]$Name,
        [string]$Comment
    )
    
    try {
        if (Get-GPO -Name $Name -ErrorAction SilentlyContinue) {
            Write-Host "  [!] GPO already exists: $Name" -ForegroundColor Yellow
            return $null
        }
        
        $GPO = New-GPO -Name $Name -Comment $Comment
        Write-Host "  [✓] Created GPO: $Name" -ForegroundColor Green
        return $GPO
    } catch {
        Write-Host "  [✗] Failed to create GPO: $Name - $_" -ForegroundColor Red
        return $null
    }
}

# ============================================================
# 1. Default Domain Password Policy GPO
# ============================================================
Write-Host "`n[1/7] Creating Default Domain Password Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Default Domain Password Policy" -Comment "Enforce strong password requirements"

if ($GPO) {
    try {
        # Configure Password Policy
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "PasswordComplexity" -Type DWord -Value 1
        
        # Link to Domain
        New-GPLink -Name $GPO.DisplayName -Target $DomainDN -LinkEnabled Yes
        Write-Host "  [✓] Configured and linked Password Policy GPO" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error configuring Password Policy: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# 2. Desktop Lockdown Policy
# ============================================================
Write-Host "`n[2/7] Creating Desktop Lockdown Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Desktop Lockdown Policy" -Comment "Restrict desktop features for security"

if ($GPO) {
    try {
        # Disable Control Panel
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -ValueName "NoControlPanel" -Type DWord -Value 1
        
        # Disable Command Prompt
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKCU\Software\Policies\Microsoft\Windows\System" -ValueName "DisableCMD" -Type DWord -Value 2
        
        # Disable Registry Editor
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "DisableRegistryTools" -Type DWord -Value 1
        
        # Link to Workstations OU
        $WorkstationsOU = "OU=Workstations,OU=Computers,OU=Resources,OU=LAB-CORP,$DomainDN"
        New-GPLink -Name $GPO.DisplayName -Target $WorkstationsOU -LinkEnabled Yes
        
        Write-Host "  [✓] Configured and linked Desktop Lockdown Policy" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error configuring Desktop Lockdown: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# 3. Screen Saver and Lock Policy
# ============================================================
Write-Host "`n[3/7] Creating Screen Saver Lock Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Screen Saver Lock Policy" -Comment "Auto-lock workstations after inactivity"

if ($GPO) {
    try {
        # Enable Screen Saver
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" -ValueName "ScreenSaveActive" -Type String -Value "1"
        
        # Set timeout to 10 minutes (600 seconds)
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" -ValueName "ScreenSaveTimeOut" -Type String -Value "600"
        
        # Password protect screen saver
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" -ValueName "ScreenSaverIsSecure" -Type String -Value "1"
        
        # Link to all workstations
        $WorkstationsOU = "OU=Workstations,OU=Computers,OU=Resources,OU=LAB-CORP,$DomainDN"
        New-GPLink -Name $GPO.DisplayName -Target $WorkstationsOU -LinkEnabled Yes
        
        Write-Host "  [✓] Configured Screen Saver Lock Policy" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error configuring Screen Saver Policy: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# 4. Windows Update Policy
# ============================================================
Write-Host "`n[4/7] Creating Windows Update Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Windows Update Policy" -Comment "Configure automatic Windows updates"

if ($GPO) {
    try {
        # Enable automatic updates
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" -ValueName "NoAutoUpdate" -Type DWord -Value 0
        
        # Auto download and schedule install
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" -ValueName "AUOptions" -Type DWord -Value 4
        
        # Schedule install day (0 = Every day)
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" -ValueName "ScheduledInstallDay" -Type DWord -Value 0
        
        # Schedule install time (3 AM)
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate\AU" -ValueName "ScheduledInstallTime" -Type DWord -Value 3
        
        # Link to Domain
        New-GPLink -Name $GPO.DisplayName -Target $DomainDN -LinkEnabled Yes
        
        Write-Host "  [✓] Configured Windows Update Policy" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error configuring Windows Update Policy: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# 5. Firewall Policy
# ============================================================
Write-Host "`n[5/7] Creating Windows Firewall Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Windows Firewall Policy" -Comment "Enable and configure Windows Firewall"

if ($GPO) {
    try {
        # Enable Domain Profile Firewall
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\WindowsFirewall\DomainProfile" -ValueName "EnableFirewall" -Type DWord -Value 1
        
        # Block inbound by default
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\WindowsFirewall\DomainProfile" -ValueName "DefaultInboundAction" -Type DWord -Value 1
        
        # Allow outbound by default
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\Software\Policies\Microsoft\WindowsFirewall\DomainProfile" -ValueName "DefaultOutboundAction" -Type DWord -Value 0
        
        # Link to Domain
        New-GPLink -Name $GPO.DisplayName -Target $DomainDN -LinkEnabled Yes
        
        Write-Host "  [✓] Configured Windows Firewall Policy" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error configuring Firewall Policy: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# 6. Drive Mapping Policy
# ============================================================
Write-Host "`n[6/7] Creating Network Drive Mapping Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Network Drive Mapping Policy" -Comment "Auto-map network drives for users"

if ($GPO) {
    try {
        # Note: Drive mappings are typically configured via GPO GUI
        # This creates the GPO structure
        
        Write-Host "  [i] GPO created. Configure drive mappings via GPMC GUI:" -ForegroundColor Cyan
        Write-Host "      User Configuration > Preferences > Windows Settings > Drive Maps" -ForegroundColor Cyan
        
        # Link to Users
        $DepartmentsOU = "OU=Departments,OU=LAB-CORP,$DomainDN"
        New-GPLink -Name $GPO.DisplayName -Target $DepartmentsOU -LinkEnabled Yes
        
        Write-Host "  [✓] Network Drive Mapping GPO created and linked" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error creating Drive Mapping Policy: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# 7. Audit Policy
# ============================================================
Write-Host "`n[7/7] Creating Audit Policy..." -ForegroundColor Yellow

$GPO = Create-CustomGPO -Name "Advanced Audit Policy" -Comment "Enable detailed security auditing"

if ($GPO) {
    try {
        # Enable logon/logoff auditing
        Set-GPRegistryValue -Name $GPO.DisplayName -Key "HKLM\System\CurrentControlSet\Services\EventLog\Security" -ValueName "MaxSize" -Type DWord -Value 20480000
        
        Write-Host "  [i] GPO created. Configure audit settings via GPMC GUI:" -ForegroundColor Cyan
        Write-Host "      Computer Configuration > Policies > Windows Settings > Security Settings > Advanced Audit Policy" -ForegroundColor Cyan
        
        # Link to Domain
        New-GPLink -Name $GPO.DisplayName -Target $DomainDN -LinkEnabled Yes
        
        Write-Host "  [✓] Audit Policy GPO created and linked" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Error creating Audit Policy: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# Display GPO Summary
# ============================================================
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Group Policy Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Get-GPO -All | Select-Object DisplayName, GpoStatus, CreationTime, ModificationTime | Format-Table -AutoSize

Write-Host "`nGPO Links:" -ForegroundColor Yellow
Get-GPO -All | ForEach-Object {
    $gpoLinks = Get-GPInheritance -Target $DomainDN | Where-Object { $_.GpoLinks.DisplayName -contains $_.DisplayName }
    if ($gpoLinks) {
        Write-Host "  $($_.DisplayName)" -ForegroundColor Cyan
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "IMPORTANT NOTES:" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "1. Force GPO update on clients: gpupdate /force" -ForegroundColor White
Write-Host "2. View applied GPOs: gpresult /r" -ForegroundColor White
Write-Host "3. Some settings require GPMC GUI configuration" -ForegroundColor White
Write-Host "4. Test GPOs on test computers before production" -ForegroundColor White
Write-Host "`nGroup Policy Configuration Complete!" -ForegroundColor Green
