# ============================================================
# Script: Admin-AutomationTasks.ps1
# Purpose: Automated administrative tasks and maintenance
# Author: Windows Server Lab Project
# ============================================================

$ErrorActionPreference = "Stop"

# Import Modules
Import-Module ActiveDirectory

# Get Domain Information
$DomainDN = (Get-ADDomain).DistinguishedName
$DomainName = (Get-ADDomain).DNSRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Administrative Automation Tasks" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# ============================================================
# Task 1: Generate User Account Report
# ============================================================
function Generate-UserReport {
    Write-Host "`n[Task 1] Generating User Account Report..." -ForegroundColor Yellow
    
    try {
        $ReportPath = "C:\ADReports"
        if (!(Test-Path $ReportPath)) {
            New-Item -ItemType Directory -Path $ReportPath | Out-Null
        }
        
        $ReportFile = "$ReportPath\UserAccountReport_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
        
        Get-ADUser -Filter * -Properties * |
            Select-Object Name, SamAccountName, EmailAddress, Department, Title, 
                         Enabled, LastLogonDate, PasswordLastSet, PasswordNeverExpires,
                         PasswordExpired, LockedOut, Created, Modified |
            Export-Csv -Path $ReportFile -NoTypeInformation
        
        Write-Host "  [✓] User report generated: $ReportFile" -ForegroundColor Green
        return $ReportFile
    } catch {
        Write-Host "  [✗] Failed to generate user report: $_" -ForegroundColor Red
    }
}

# ============================================================
# Task 2: Find and Disable Inactive User Accounts
# ============================================================
function Disable-InactiveUsers {
    param(
        [int]$DaysInactive = 90
    )
    
    Write-Host "`n[Task 2] Finding Inactive User Accounts..." -ForegroundColor Yellow
    Write-Host "  Threshold: $DaysInactive days" -ForegroundColor Cyan
    
    try {
        $InactiveDate = (Get-Date).AddDays(-$DaysInactive)
        $DisabledOU = "OU=Disabled Accounts,OU=LAB-CORP,$DomainDN"
        
        $InactiveUsers = Get-ADUser -Filter {
            Enabled -eq $true -and LastLogonDate -lt $InactiveDate
        } -Properties LastLogonDate, Department
        
        Write-Host "  Found $($InactiveUsers.Count) inactive users" -ForegroundColor Cyan
        
        foreach ($User in $InactiveUsers) {
            try {
                # Disable account
                Disable-ADAccount -Identity $User
                
                # Move to Disabled OU
                Move-ADObject -Identity $User.DistinguishedName -TargetPath $DisabledOU
                
                # Add description with disable date
                Set-ADUser -Identity $User -Description "Disabled due to inactivity on $(Get-Date -Format 'yyyy-MM-dd')"
                
                Write-Host "  [✓] Disabled and moved: $($User.Name)" -ForegroundColor Green
            } catch {
                Write-Host "  [!] Error processing: $($User.Name)" -ForegroundColor Yellow
            }
        }
        
    } catch {
        Write-Host "  [✗] Error finding inactive users: $_" -ForegroundColor Red
    }
}

# ============================================================
# Task 3: Reset User Password
# ============================================================
function Reset-UserPasswordBulk {
    param(
        [string]$Username
    )
    
    Write-Host "`n[Task 3] Resetting User Password..." -ForegroundColor Yellow
    
    try {
        $NewPassword = ConvertTo-SecureString "TempP@ss123!" -AsPlainText -Force
        
        Set-ADAccountPassword -Identity $Username -NewPassword $NewPassword -Reset
        Set-ADUser -Identity $Username -ChangePasswordAtLogon $true
        
        Write-Host "  [✓] Password reset for: $Username" -ForegroundColor Green
        Write-Host "  Temporary Password: TempP@ss123!" -ForegroundColor Cyan
        Write-Host "  User must change password at next logon" -ForegroundColor Cyan
    } catch {
        Write-Host "  [✗] Failed to reset password: $_" -ForegroundColor Red
    }
}

# ============================================================
# Task 4: Unlock User Account
# ============================================================
function Unlock-UserAccountBulk {
    Write-Host "`n[Task 4] Finding and Unlocking Locked Accounts..." -ForegroundColor Yellow
    
    try {
        $LockedUsers = Search-ADAccount -LockedOut
        
        if ($LockedUsers.Count -eq 0) {
            Write-Host "  [i] No locked accounts found" -ForegroundColor Cyan
            return
        }
        
        Write-Host "  Found $($LockedUsers.Count) locked accounts" -ForegroundColor Cyan
        
        foreach ($User in $LockedUsers) {
            Unlock-ADAccount -Identity $User
            Write-Host "  [✓] Unlocked: $($User.Name)" -ForegroundColor Green
        }
    } catch {
        Write-Host "  [✗] Error unlocking accounts: $_" -ForegroundColor Red
    }
}

# ============================================================
# Task 5: Check Expiring Passwords
# ============================================================
function Check-ExpiringPasswords {
    param(
        [int]$DaysUntilExpiry = 7
    )
    
    Write-Host "`n[Task 5] Checking for Expiring Passwords..." -ForegroundColor Yellow
    Write-Host "  Notification threshold: $DaysUntilExpiry days" -ForegroundColor Cyan
    
    try {
        $MaxPasswordAge = (Get-ADDefaultDomainPasswordPolicy).MaxPasswordAge.Days
        $ExpiryDate = (Get-Date).AddDays($DaysUntilExpiry)
        
        $Users = Get-ADUser -Filter {
            Enabled -eq $true -and PasswordNeverExpires -eq $false
        } -Properties PasswordLastSet, EmailAddress, Name
        
        $ExpiringUsers = @()
        
        foreach ($User in $Users) {
            if ($User.PasswordLastSet) {
                $PasswordExpiryDate = $User.PasswordLastSet.AddDays($MaxPasswordAge)
                
                if ($PasswordExpiryDate -le $ExpiryDate -and $PasswordExpiryDate -gt (Get-Date)) {
                    $DaysLeft = ($PasswordExpiryDate - (Get-Date)).Days
                    
                    $ExpiringUsers += [PSCustomObject]@{
                        Name = $User.Name
                        Email = $User.EmailAddress
                        ExpiryDate = $PasswordExpiryDate
                        DaysLeft = $DaysLeft
                    }
                    
                    Write-Host "  [!] $($User.Name) - Password expires in $DaysLeft days" -ForegroundColor Yellow
                }
            }
        }
        
        if ($ExpiringUsers.Count -eq 0) {
            Write-Host "  [✓] No passwords expiring soon" -ForegroundColor Green
        }
        
        return $ExpiringUsers
        
    } catch {
        Write-Host "  [✗] Error checking password expiry: $_" -ForegroundColor Red
    }
}

# ============================================================
# Task 6: Generate Group Membership Report
# ============================================================
function Generate-GroupMembershipReport {
    Write-Host "`n[Task 6] Generating Group Membership Report..." -ForegroundColor Yellow
    
    try {
        $ReportPath = "C:\ADReports"
        $ReportFile = "$ReportPath\GroupMembershipReport_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
        
        $Groups = Get-ADGroup -Filter * -Properties Members
        $Report = @()
        
        foreach ($Group in $Groups) {
            $Members = Get-ADGroupMember -Identity $Group -ErrorAction SilentlyContinue
            
            foreach ($Member in $Members) {
                $Report += [PSCustomObject]@{
                    GroupName = $Group.Name
                    GroupScope = $Group.GroupScope
                    GroupCategory = $Group.GroupCategory
                    MemberName = $Member.Name
                    MemberType = $Member.ObjectClass
                }
            }
        }
        
        $Report | Export-Csv -Path $ReportFile -NoTypeInformation
        Write-Host "  [✓] Group membership report generated: $ReportFile" -ForegroundColor Green
        
    } catch {
        Write-Host "  [✗] Error generating group report: $_" -ForegroundColor Red
    }
}

# ============================================================
# Task 7: Check Replication Status
# ============================================================
function Check-ADReplication {
    Write-Host "`n[Task 7] Checking AD Replication Status..." -ForegroundColor Yellow
    
    try {
        $ReplStatus = Get-ADReplicationPartnerMetadata -Target $env:COMPUTERNAME -Scope Domain
        
        foreach ($Partner in $ReplStatus) {
            $LastSync = $Partner.LastReplicationSuccess
            $TimeSinceSync = (Get-Date) - $LastSync
            
            if ($TimeSinceSync.TotalHours -gt 24) {
                Write-Host "  [!] WARNING: Replication issue detected" -ForegroundColor Red
                Write-Host "      Partner: $($Partner.Partner)" -ForegroundColor Yellow
                Write-Host "      Last Sync: $LastSync" -ForegroundColor Yellow
            } else {
                Write-Host "  [✓] Replication healthy with: $($Partner.Partner)" -ForegroundColor Green
                Write-Host "      Last Sync: $LastSync" -ForegroundColor Cyan
            }
        }
    } catch {
        Write-Host "  [!] Error checking replication: $_" -ForegroundColor Yellow
    }
}

# ============================================================
# Task 8: Backup Group Policy Objects
# ============================================================
function Backup-GroupPolicies {
    Write-Host "`n[Task 8] Backing up Group Policy Objects..." -ForegroundColor Yellow
    
    try {
        Import-Module GroupPolicy
        
        $BackupPath = "C:\GPOBackups\Backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null
        
        $GPOs = Get-GPO -All
        
        foreach ($GPO in $GPOs) {
            Backup-GPO -Name $GPO.DisplayName -Path $BackupPath | Out-Null
            Write-Host "  [✓] Backed up: $($GPO.DisplayName)" -ForegroundColor Green
        }
        
        Write-Host "  [✓] All GPOs backed up to: $BackupPath" -ForegroundColor Green
        
    } catch {
        Write-Host "  [✗] Error backing up GPOs: $_" -ForegroundColor Red
    }
}

# ============================================================
# Main Menu
# ============================================================
function Show-Menu {
    Clear-Host
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "AD Administrative Automation Menu" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "1. Generate User Account Report" -ForegroundColor White
    Write-Host "2. Disable Inactive Users (90+ days)" -ForegroundColor White
    Write-Host "3. Reset User Password" -ForegroundColor White
    Write-Host "4. Unlock All Locked Accounts" -ForegroundColor White
    Write-Host "5. Check Expiring Passwords (7 days)" -ForegroundColor White
    Write-Host "6. Generate Group Membership Report" -ForegroundColor White
    Write-Host "7. Check AD Replication Status" -ForegroundColor White
    Write-Host "8. Backup All Group Policies" -ForegroundColor White
    Write-Host "9. Run All Reports" -ForegroundColor White
    Write-Host "0. Exit" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
}

# ============================================================
# Run All Reports
# ============================================================
function Run-AllTasks {
    Generate-UserReport
    Check-ExpiringPasswords
    Generate-GroupMembershipReport
    Check-ADReplication
    Unlock-UserAccountBulk
    Write-Host "`n[✓] All automated tasks completed!" -ForegroundColor Green
}

# ============================================================
# Script Execution
# ============================================================

# If run without parameters, show menu
if ($args.Count -eq 0) {
    do {
        Show-Menu
        $choice = Read-Host "`nSelect an option"
        
        switch ($choice) {
            '1' { Generate-UserReport; Pause }
            '2' { Disable-InactiveUsers; Pause }
            '3' { 
                $user = Read-Host "Enter username"
                Reset-UserPasswordBulk -Username $user
                Pause
            }
            '4' { Unlock-UserAccountBulk; Pause }
            '5' { Check-ExpiringPasswords; Pause }
            '6' { Generate-GroupMembershipReport; Pause }
            '7' { Check-ADReplication; Pause }
            '8' { Backup-GroupPolicies; Pause }
            '9' { Run-AllTasks; Pause }
            '0' { return }
        }
    } while ($choice -ne '0')
} else {
    # Run all tasks if executed with parameter
    Run-AllTasks
}

Write-Host "`nScript execution completed!" -ForegroundColor Green
