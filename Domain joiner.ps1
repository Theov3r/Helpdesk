# Domain joiner
# Dołącza komputer do domeny i nadaje mu nazwę.
# Uruchom w Windows PowerShell jako administrator.

param(
    # ===== ZMIEŃ TE DWIE WARTOŚCI =====
    [string]$Domena         = "[nazwa domeny]",      # pełna nazwa, np. firma.local
    [string]$NazwaKomputera = "[nazwa komputera]"    # np. PC-001, maks. 15 znaków
    # ==================================
)

function Zakoncz-Bledem($Tresc) {
    Write-Host "BŁĄD: $Tresc" -ForegroundColor Red
    Read-Host "Naciśnij Enter, aby zamknąć"
    exit 1
}

# --- Sprawdzenie danych ---
if ($Domena -match '[\[\]]' -or $NazwaKomputera -match '[\[\]]') {
    Zakoncz-Bledem "Najpierw wpisz nazwę domeny i komputera na początku skryptu."
}
if ($NazwaKomputera -notmatch '^[A-Za-z0-9]([A-Za-z0-9-]{0,13}[A-Za-z0-9])?$' -or $NazwaKomputera -match '^\d+$') {
    Zakoncz-Bledem "Nazwa komputera może mieć maks. 15 znaków: litery bez polskich znaków, cyfry i myślnik w środku. Nie może składać się z samych cyfr."
}

# --- Sprawdzenie środowiska ---
if ($PSVersionTable.PSEdition -eq 'Core') {
    Zakoncz-Bledem "Uruchom skrypt w Windows PowerShell 5.1 (powershell.exe), nie w PowerShell 7 (pwsh)."
}
$uzytkownik = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $uzytkownik.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Zakoncz-Bledem "Uruchom PowerShell jako administrator."
}
$komputer = Get-CimInstance Win32_ComputerSystem
if ($komputer.PartOfDomain) {
    Zakoncz-Bledem "Ten komputer jest już w domenie $($komputer.Domain)."
}
if (-not (Resolve-DnsName "_ldap._tcp.dc._msdcs.$Domena" -Type SRV -ErrorAction SilentlyContinue)) {
    Zakoncz-Bledem "Nie znaleziono domeny $Domena. Sprawdź nazwę, sieć lub VPN i ustawienia DNS."
}

# --- Potwierdzenie ---
Write-Host "Obecna nazwa: $env:COMPUTERNAME"
Write-Host "Nowa nazwa:   $NazwaKomputera"
Write-Host "Domena:       $Domena"
if ((Read-Host "Kontynuować? (T/N)") -ne 'T') {
    Write-Host "Anulowano. Nic nie zmieniono."
    exit 0
}

# --- Dołączenie do domeny ---
# Hasło podajesz w oknie logowania, nie jest nigdzie zapisywane.
$konto = Get-Credential -Message "Konto z prawem dołączania do domeny, np. login@$Domena"
if (-not $konto) {
    Zakoncz-Bledem "Nie podano konta. Nic nie zmieniono."
}

$parametry = @{
    DomainName  = $Domena
    Credential  = $konto
    ErrorAction = 'Stop'
}
# Add-Computer zgłasza błąd, gdy nowa nazwa jest taka sama jak obecna
if ($NazwaKomputera -ne $env:COMPUTERNAME) {
    $parametry.NewName = $NazwaKomputera
}

try {
    Add-Computer @parametry
}
catch {
    Zakoncz-Bledem $_.Exception.Message
}

Write-Host "Gotowe. Zmiany zadziałają po restarcie." -ForegroundColor Green
if ((Read-Host "Uruchomić komputer ponownie teraz? (T/N)") -eq 'T') {
    Restart-Computer -Force
}
