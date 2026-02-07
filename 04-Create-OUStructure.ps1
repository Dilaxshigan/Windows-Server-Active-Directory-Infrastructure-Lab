# ============================================================
# Script: Create-OUStructure.ps1
# Purpose: Create Organizational Unit (OU) structure
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Get Domain DN
$DomainDN = (Get-ADDomain).DistinguishedName

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "OU Structure Creation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Domain DN: $DomainDN" -ForegroundColor Cyan

# Import Active Directory Module
Import-Module ActiveDirectory

# Function to create OU
function Create-OrganizationalUnit {
    param(
        [string]$Name,
        [string]$Path,
        [string]$Description
    )
    
    try {
        New-ADOrganizationalUnit -Name $Name -Path $Path -Description $Description -ProtectedFromAccidentalDeletion $true
        Write-Host "  [✓] Created: $Name" -ForegroundColor Green
    } catch {
        Write-Host "  [!] Already exists or error: $Name" -ForegroundColor Yellow
    }
}

# Create Top-Level OUs
Write-Host "`n[1/4] Creating Top-Level OUs..." -ForegroundColor Yellow

Create-OrganizationalUnit -Name "LAB-CORP" -Path $DomainDN -Description "Corporate Organization Root"

$LabCorpDN = "OU=LAB-CORP,$DomainDN"

# Create Department OUs
Write-Host "`n[2/4] Creating Department OUs..." -ForegroundColor Yellow

Create-OrganizationalUnit -Name "Departments" -Path $LabCorpDN -Description "All Department OUs"
$DepartmentsDN = "OU=Departments,$LabCorpDN"

Create-OrganizationalUnit -Name "IT" -Path $DepartmentsDN -Description "Information Technology Department"
Create-OrganizationalUnit -Name "HR" -Path $DepartmentsDN -Description "Human Resources Department"
Create-OrganizationalUnit -Name "Finance" -Path $DepartmentsDN -Description "Finance Department"
Create-OrganizationalUnit -Name "Sales" -Path $DepartmentsDN -Description "Sales Department"
Create-OrganizationalUnit -Name "Marketing" -Path $DepartmentsDN -Description "Marketing Department"
Create-OrganizationalUnit -Name "Operations" -Path $DepartmentsDN -Description "Operations Department"

# Create Resource OUs
Write-Host "`n[3/4] Creating Resource OUs..." -ForegroundColor Yellow

Create-OrganizationalUnit -Name "Resources" -Path $LabCorpDN -Description "All Resource OUs"
$ResourcesDN = "OU=Resources,$LabCorpDN"

Create-OrganizationalUnit -Name "Computers" -Path $ResourcesDN -Description "Computer Accounts"
Create-OrganizationalUnit -Name "Servers" -Path $ResourcesDN -Description "Server Accounts"
Create-OrganizationalUnit -Name "Groups" -Path $ResourcesDN -Description "Security and Distribution Groups"
Create-OrganizationalUnit -Name "Service Accounts" -Path $ResourcesDN -Description "Service Accounts"

# Create Workstation Sub-OUs
$ComputersDN = "OU=Computers,$ResourcesDN"
Create-OrganizationalUnit -Name "Workstations" -Path $ComputersDN -Description "User Workstations"
Create-OrganizationalUnit -Name "Laptops" -Path $ComputersDN -Description "Laptop Computers"
Create-OrganizationalUnit -Name "VDI" -Path $ComputersDN -Description "Virtual Desktop Infrastructure"

# Create Server Sub-OUs
$ServersDN = "OU=Servers,$ResourcesDN"
Create-OrganizationalUnit -Name "Domain Controllers" -Path $ServersDN -Description "Domain Controllers"
Create-OrganizationalUnit -Name "Application Servers" -Path $ServersDN -Description "Application Servers"
Create-OrganizationalUnit -Name "File Servers" -Path $ServersDN -Description "File Servers"
Create-OrganizationalUnit -Name "Database Servers" -Path $ServersDN -Description "Database Servers"

# Create Special Purpose OUs
Write-Host "`n[4/4] Creating Special Purpose OUs..." -ForegroundColor Yellow

Create-OrganizationalUnit -Name "Disabled Accounts" -Path $LabCorpDN -Description "Disabled User and Computer Accounts"
Create-OrganizationalUnit -Name "Quarantine" -Path $LabCorpDN -Description "Quarantined Accounts"

# Display OU Structure
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "OU Structure Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Get-ADOrganizationalUnit -Filter * -SearchBase $LabCorpDN | 
    Select-Object Name, DistinguishedName | 
    Sort-Object DistinguishedName | 
    Format-Table -AutoSize

Write-Host "`nOU Structure Creation Complete!" -ForegroundColor Green
Write-Host "Total OUs created under LAB-CORP:" -ForegroundColor Cyan
(Get-ADOrganizationalUnit -Filter * -SearchBase $LabCorpDN).Count
