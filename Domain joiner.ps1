# Domain joiner
# Joins the computer to a domain and sets its name.
# Run in Windows PowerShell as administrator.

param(
    # ===== CHANGE THESE TWO VALUES =====
    [string]$Domain       = "[domain name]",     # full name, e.g. company.local
    [string]$ComputerName = "[computer name]"    # e.g. PC-001, max 15 characters
    # ===================================
)

function Exit-WithError($Message) {
    Write-Host "ERROR: $Message" -ForegroundColor Red
    Read-Host "Press Enter to close"
    exit 1
}

# --- Check the values ---
if ($Domain -match '[\[\]]' -or $ComputerName -match '[\[\]]') {
    Exit-WithError "First enter the domain name and computer name at the top of the script."
}
if ($ComputerName -notmatch '^[A-Za-z0-9]([A-Za-z0-9-]{0,13}[A-Za-z0-9])?$' -or $ComputerName -match '^\d+$') {
    Exit-WithError "The computer name can have up to 15 characters: letters A-Z, digits and hyphens (not at the start or end). It cannot be digits only."
}

# --- Check the environment ---
if ($PSVersionTable.PSEdition -eq 'Core') {
    Exit-WithError "Run this script in Windows PowerShell 5.1 (powershell.exe), not PowerShell 7 (pwsh)."
}
$currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Exit-WithError "Run PowerShell as administrator."
}
$computer = Get-CimInstance Win32_ComputerSystem
if ($computer.PartOfDomain) {
    Exit-WithError "This computer is already joined to the domain $($computer.Domain)."
}
if (-not (Resolve-DnsName "_ldap._tcp.dc._msdcs.$Domain" -Type SRV -ErrorAction SilentlyContinue)) {
    Exit-WithError "Domain $Domain was not found. Check the name, the network or VPN, and the DNS settings."
}

# --- Confirmation ---
Write-Host "Current name: $env:COMPUTERNAME"
Write-Host "New name:     $ComputerName"
Write-Host "Domain:       $Domain"
if ((Read-Host "Continue? (Y/N)") -ne 'Y') {
    Write-Host "Cancelled. Nothing was changed."
    exit 0
}

# --- Join the domain ---
# The password is entered in the sign-in window and is not saved anywhere.
$credential = Get-Credential -Message "Account allowed to join computers to the domain, e.g. user@$Domain"
if (-not $credential) {
    Exit-WithError "No account was provided. Nothing was changed."
}

$joinParams = @{
    DomainName  = $Domain
    Credential  = $credential
    ErrorAction = 'Stop'
}
# Add-Computer returns an error when the new name is the same as the current one
if ($ComputerName -ne $env:COMPUTERNAME) {
    $joinParams.NewName = $ComputerName
}

try {
    Add-Computer @joinParams
}
catch {
    Exit-WithError $_.Exception.Message
}

Write-Host "Done. The changes will take effect after a restart." -ForegroundColor Green
if ((Read-Host "Restart the computer now? (Y/N)") -eq 'Y') {
    Restart-Computer -Force
}
