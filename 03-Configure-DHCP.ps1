# ============================================================
# Script: Configure-DHCP.ps1
# Purpose: Install and configure DHCP Server
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Configuration Variables
$DomainName = "lab.local"
$DHCPServerIP = "10.0.0.10"  # Your DC IP
$ScopeName = "Lab Network Scope"
$ScopeID = "10.0.0.0"
$StartRange = "10.0.0.100"
$EndRange = "10.0.0.200"
$SubnetMask = "255.255.255.0"
$RouterIP = "10.0.0.1"
$DNSServerIP = "10.0.0.10"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DHCP Server Configuration Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Install DHCP Server Role
Write-Host "`n[1/6] Installing DHCP Server Role..." -ForegroundColor Yellow
try {
    Install-WindowsFeature -Name DHCP -IncludeManagementTools
    Write-Host "DHCP Server Role installed successfully!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to install DHCP Role - $_" -ForegroundColor Red
    exit 1
}

# Import DHCP Module
Import-Module DHCPServer

# Authorize DHCP Server in Active Directory
Write-Host "`n[2/6] Authorizing DHCP Server in AD..." -ForegroundColor Yellow
try {
    Add-DhcpServerInDC -DnsName "$env:COMPUTERNAME.$DomainName" -IPAddress $DHCPServerIP
    Write-Host "DHCP Server authorized in Active Directory!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: DHCP authorization issue - $_" -ForegroundColor Yellow
}

# Configure DHCP Security Groups
Write-Host "`n[3/6] Configuring DHCP Security Groups..." -ForegroundColor Yellow
try {
    netsh dhcp add securitygroups
    Restart-Service DHCPServer -Force
    Write-Host "DHCP Security Groups configured!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Security group configuration issue - $_" -ForegroundColor Yellow
}

# Create DHCP Scope
Write-Host "`n[4/6] Creating DHCP Scope..." -ForegroundColor Yellow
try {
    Add-DhcpServerv4Scope `
        -Name $ScopeName `
        -StartRange $StartRange `
        -EndRange $EndRange `
        -SubnetMask $SubnetMask `
        -Description "Primary Lab Network Scope" `
        -State Active
    
    Write-Host "DHCP Scope created: $ScopeName" -ForegroundColor Green
    Write-Host "  Range: $StartRange - $EndRange" -ForegroundColor Cyan
} catch {
    Write-Host "ERROR: Failed to create DHCP scope - $_" -ForegroundColor Red
}

# Configure DHCP Scope Options
Write-Host "`n[5/6] Configuring DHCP Scope Options..." -ForegroundColor Yellow
try {
    # Set Default Gateway (Router)
    Set-DhcpServerv4OptionValue -ScopeId $ScopeID -OptionId 3 -Value $RouterIP
    
    # Set DNS Server
    Set-DhcpServerv4OptionValue -ScopeId $ScopeID -OptionId 6 -Value $DNSServerIP
    
    # Set DNS Domain Name
    Set-DhcpServerv4OptionValue -ScopeId $ScopeID -OptionId 15 -Value $DomainName
    
    # Set Lease Duration (8 days)
    Set-DhcpServerv4Scope -ScopeId $ScopeID -LeaseDuration 8.00:00:00
    
    Write-Host "DHCP Scope Options configured successfully!" -ForegroundColor Green
    Write-Host "  Gateway: $RouterIP" -ForegroundColor Cyan
    Write-Host "  DNS Server: $DNSServerIP" -ForegroundColor Cyan
    Write-Host "  Domain: $DomainName" -ForegroundColor Cyan
} catch {
    Write-Host "ERROR: Failed to configure DHCP options - $_" -ForegroundColor Red
}

# Create DHCP Reservations (Examples)
Write-Host "`n[6/6] Creating DHCP Reservations (Optional)..." -ForegroundColor Yellow
try {
    # Example: Reserve IP for a printer
    Add-DhcpServerv4Reservation `
        -ScopeId $ScopeID `
        -IPAddress "10.0.0.50" `
        -ClientId "00-11-22-33-44-55" `
        -Name "Network Printer" `
        -Description "HP LaserJet Printer"
    
    # Example: Reserve IP for a server
    Add-DhcpServerv4Reservation `
        -ScopeId $ScopeID `
        -IPAddress "10.0.0.51" `
        -ClientId "AA-BB-CC-DD-EE-FF" `
        -Name "Application Server" `
        -Description "Web Application Server"
    
    Write-Host "DHCP Reservations created!" -ForegroundColor Green
} catch {
    Write-Host "INFO: Reservation creation skipped or failed - $_" -ForegroundColor Yellow
}

# Configure DHCP Server Settings
Write-Host "`n[Extra] Configuring DHCP Server Settings..." -ForegroundColor Yellow
try {
    Set-DhcpServerv4DnsSetting -ScopeId $ScopeID -DynamicUpdates "Always" -DeleteDnsRROnLeaseExpiry $True
    Set-DhcpServerv4OptionDefinition -OptionId 252 -Type Byte -MultiValued -VendorClass "Microsoft Windows 2000 Options"
    Write-Host "DHCP Server settings configured!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Some server settings may not have applied - $_" -ForegroundColor Yellow
}

# Display DHCP Configuration
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "DHCP Configuration Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Get-DhcpServerv4Scope | Format-Table ScopeId, Name, State, StartRange, EndRange
Get-DhcpServerv4OptionValue -ScopeId $ScopeID | Format-Table OptionId, Name, Value

Write-Host "`nDHCP Configuration Complete!" -ForegroundColor Green
Write-Host "DHCP Server is now ready to serve IP addresses!" -ForegroundColor Green
