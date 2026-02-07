# ============================================================
# Script: Create-Users.ps1
# Purpose: Create user accounts in Active Directory
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Import Active Directory Module
Import-Module ActiveDirectory

# Get Domain Information
$DomainDN = (Get-ADDomain).DistinguishedName
$DomainName = (Get-ADDomain).DNSRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "User Account Creation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Default Password for all users
$DefaultPassword = ConvertTo-SecureString "P@ssw0rd123!" -AsPlainText -Force

# User data array - Add your users here
$Users = @(
    # IT Department
    @{FirstName="John"; LastName="Smith"; Department="IT"; Title="IT Manager"; OU="OU=IT,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Sarah"; LastName="Johnson"; Department="IT"; Title="Network Administrator"; OU="OU=IT,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Michael"; LastName="Williams"; Department="IT"; Title="Systems Engineer"; OU="OU=IT,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Emily"; LastName="Davis"; Department="IT"; Title="Help Desk Technician"; OU="OU=IT,OU=Departments,OU=LAB-CORP,$DomainDN"},
    
    # HR Department
    @{FirstName="Jennifer"; LastName="Brown"; Department="HR"; Title="HR Director"; OU="OU=HR,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="David"; LastName="Miller"; Department="HR"; Title="HR Specialist"; OU="OU=HR,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Lisa"; LastName="Wilson"; Department="HR"; Title="Recruiter"; OU="OU=HR,OU=Departments,OU=LAB-CORP,$DomainDN"},
    
    # Finance Department
    @{FirstName="Robert"; LastName="Martinez"; Department="Finance"; Title="CFO"; OU="OU=Finance,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Amanda"; LastName="Garcia"; Department="Finance"; Title="Accountant"; OU="OU=Finance,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="James"; LastName="Rodriguez"; Department="Finance"; Title="Financial Analyst"; OU="OU=Finance,OU=Departments,OU=LAB-CORP,$DomainDN"},
    
    # Sales Department
    @{FirstName="William"; LastName="Anderson"; Department="Sales"; Title="Sales Manager"; OU="OU=Sales,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Jessica"; LastName="Taylor"; Department="Sales"; Title="Sales Representative"; OU="OU=Sales,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Christopher"; LastName="Thomas"; Department="Sales"; Title="Account Executive"; OU="OU=Sales,OU=Departments,OU=LAB-CORP,$DomainDN"},
    
    # Marketing Department
    @{FirstName="Ashley"; LastName="Moore"; Department="Marketing"; Title="Marketing Director"; OU="OU=Marketing,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Matthew"; LastName="Jackson"; Department="Marketing"; Title="Content Specialist"; OU="OU=Marketing,OU=Departments,OU=LAB-CORP,$DomainDN"},
    
    # Operations Department
    @{FirstName="Daniel"; LastName="White"; Department="Operations"; Title="Operations Manager"; OU="OU=Operations,OU=Departments,OU=LAB-CORP,$DomainDN"},
    @{FirstName="Nicole"; LastName="Harris"; Department="Operations"; Title="Operations Coordinator"; OU="OU=Operations,OU=Departments,OU=LAB-CORP,$DomainDN"}
)

# Function to create user account
function Create-UserAccount {
    param($UserData)
    
    $Username = ($UserData.FirstName.Substring(0,1) + $UserData.LastName).ToLower()
    $DisplayName = "$($UserData.FirstName) $($UserData.LastName)"
    $Email = "$Username@$DomainName"
    $UPN = $Email
    
    try {
        # Check if user already exists
        if (Get-ADUser -Filter "SamAccountName -eq '$Username'" -ErrorAction SilentlyContinue) {
            Write-Host "  [!] User already exists: $Username" -ForegroundColor Yellow
            return
        }
        
        # Create the user
        New-ADUser `
            -SamAccountName $Username `
            -UserPrincipalName $UPN `
            -Name $DisplayName `
            -GivenName $UserData.FirstName `
            -Surname $UserData.LastName `
            -DisplayName $DisplayName `
            -EmailAddress $Email `
            -Department $UserData.Department `
            -Title $UserData.Title `
            -Path $UserData.OU `
            -AccountPassword $DefaultPassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true `
            -PasswordNeverExpires $false `
            -CannotChangePassword $false
        
        Write-Host "  [✓] Created: $DisplayName ($Username)" -ForegroundColor Green
        
    } catch {
        Write-Host "  [✗] Failed to create: $DisplayName - $_" -ForegroundColor Red
    }
}

# Create all users
Write-Host "`nCreating User Accounts..." -ForegroundColor Yellow
Write-Host "Default Password: P@ssw0rd123!" -ForegroundColor Cyan
Write-Host "Users must change password at first logon`n" -ForegroundColor Cyan

$UserCount = 0
foreach ($User in $Users) {
    Create-UserAccount -UserData $User
    $UserCount++
}

# Display created users summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "User Creation Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Total Users Processed: $UserCount" -ForegroundColor Green

# Show users by department
Write-Host "`nUsers by Department:" -ForegroundColor Cyan
Get-ADUser -Filter * -SearchBase "OU=Departments,OU=LAB-CORP,$DomainDN" -Properties Department, Title |
    Select-Object Name, SamAccountName, Department, Title, Enabled |
    Sort-Object Department, Name |
    Format-Table -AutoSize

Write-Host "`nUser Account Creation Complete!" -ForegroundColor Green
Write-Host "Default Password: P@ssw0rd123!" -ForegroundColor Yellow
Write-Host "All users must change password at first logon." -ForegroundColor Yellow
