# ============================================================
# Script: Configure-DNS.ps1
# Purpose: Configure DNS zones and records
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Configuration Variables
$DomainName = "lab.local"
$ReverseLookupZone = "10.0.0.0/24"  # Adjust to match your subnet
$ServerIP = "10.0.0.10"  # Adjust to your server IP

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DNS Configuration Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Import DNS Module
Import-Module DNSServer

# Configure DNS Forwarders
Write-Host "`n[1/5] Configuring DNS Forwarders..." -ForegroundColor Yellow
try {
    Set-DnsServerForwarder -IPAddress "8.8.8.8","8.8.4.4" -PassThru
    Write-Host "DNS Forwarders configured (Google DNS)" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Failed to configure DNS forwarders - $_" -ForegroundColor Yellow
}

# Create Reverse Lookup Zone
Write-Host "`n[2/5] Creating Reverse Lookup Zone..." -ForegroundColor Yellow
try {
    $ReverseLookupName = "0.0.10.in-addr.arpa"  # Adjust based on your network
    Add-DnsServerPrimaryZone -NetworkID "10.0.0.0/24" -ReplicationScope "Forest"
    Write-Host "Reverse Lookup Zone created: $ReverseLookupName" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Reverse zone may already exist - $_" -ForegroundColor Yellow
}

# Create DNS Records for common services
Write-Host "`n[3/5] Creating DNS A Records..." -ForegroundColor Yellow
try {
    # Domain Controller Record
    Add-DnsServerResourceRecordA -Name "DC01" -ZoneName $DomainName -IPv4Address $ServerIP -CreatePtr
    
    # File Server Record (example)
    Add-DnsServerResourceRecordA -Name "FileServer" -ZoneName $DomainName -IPv4Address "10.0.0.20" -CreatePtr
    
    # Web Server Record (example)
    Add-DnsServerResourceRecordA -Name "WebServer" -ZoneName $DomainName -IPv4Address "10.0.0.30" -CreatePtr
    
    Write-Host "DNS A Records created successfully!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Some DNS records may already exist - $_" -ForegroundColor Yellow
}

# Create DNS CNAME Records
Write-Host "`n[4/5] Creating DNS CNAME Records..." -ForegroundColor Yellow
try {
    Add-DnsServerResourceRecordCName -Name "www" -HostNameAlias "WebServer.$DomainName" -ZoneName $DomainName
    Add-DnsServerResourceRecordCName -Name "intranet" -HostNameAlias "WebServer.$DomainName" -ZoneName $DomainName
    Write-Host "DNS CNAME Records created successfully!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Some CNAME records may already exist - $_" -ForegroundColor Yellow
}

# Configure DNS Scavenging
Write-Host "`n[5/5] Configuring DNS Scavenging..." -ForegroundColor Yellow
try {
    Set-DnsServerScavenging -ScavengingState $true -ScavengingInterval 7.00:00:00 -ApplyOnAllZones
    Set-DnsServerZoneAging $DomainName -Aging $true -RefreshInterval 7.00:00:00 -NoRefreshInterval 7.00:00:00
    Write-Host "DNS Scavenging configured successfully!" -ForegroundColor Green
} catch {
    Write-Host "WARNING: Failed to configure DNS scavenging - $_" -ForegroundColor Yellow
}

# Display DNS Configuration
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "DNS Configuration Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Get-DnsServerZone | Format-Table ZoneName, ZoneType, IsAutoCreated, IsDsIntegrated
Get-DnsServerForwarder

Write-Host "`nDNS Configuration Complete!" -ForegroundColor Green
