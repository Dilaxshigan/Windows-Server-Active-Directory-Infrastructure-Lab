# ============================================================
# Script: Install-ADDS-DomainController.ps1
# Purpose: Install and configure Active Directory Domain Services
# Author: Windows Server Lab Project
# ============================================================

# Set error handling
$ErrorActionPreference = "Stop"

# Configuration Variables
$DomainName = "lab.local"
$DomainNetBIOSName = "LAB"
$SafeModePassword = ConvertTo-SecureString "P@ssw0rd123!" -AsPlainText -Force

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "AD DS Installation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Check if running as Administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    exit 1
}

# Install AD DS Role
Write-Host "`n[1/4] Installing AD DS Role..." -ForegroundColor Yellow
try {
    Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
    Write-Host "AD DS Role installed successfully!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to install AD DS Role - $_" -ForegroundColor Red
    exit 1
}

# Install DNS Server Role
Write-Host "`n[2/4] Installing DNS Server Role..." -ForegroundColor Yellow
try {
    Install-WindowsFeature -Name DNS -IncludeManagementTools
    Write-Host "DNS Server Role installed successfully!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to install DNS Role - $_" -ForegroundColor Red
    exit 1
}

# Promote server to Domain Controller
Write-Host "`n[3/4] Promoting server to Domain Controller..." -ForegroundColor Yellow
Write-Host "Domain: $DomainName" -ForegroundColor Cyan
try {
    Install-ADDSForest `
        -DomainName $DomainName `
        -DomainNetbiosName $DomainNetBIOSName `
        -ForestMode "WinThreshold" `
        -DomainMode "WinThreshold" `
        -InstallDns:$true `
        -SafeModeAdministratorPassword $SafeModePassword `
        -Force:$true `
        -NoRebootOnCompletion:$false
    
    Write-Host "Domain Controller promotion initiated successfully!" -ForegroundColor Green
    Write-Host "Server will reboot automatically..." -ForegroundColor Yellow
} catch {
    Write-Host "ERROR: Failed to promote to Domain Controller - $_" -ForegroundColor Red
    exit 1
}

Write-Host "`n[4/4] Installation Complete!" -ForegroundColor Green
Write-Host "The server will reboot in a few moments..." -ForegroundColor Yellow
