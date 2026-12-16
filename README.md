# Helpdesk

Proste skrypty PowerShell i Python ułatwiające pracę na helpdesku.

## Domain joiner

Plik: `Domain joiner.ps1`

Dołącza komputer z Windows do domeny Active Directory i nadaje mu nazwę.

**Wymagania:** Windows w wersji Pro, Enterprise lub Education, połączenie z siecią firmową (lub VPN) i konto z prawem dołączania komputerów do domeny.

**Użycie:**

1. Na początku skryptu zamień `[nazwa domeny]` i `[nazwa komputera]` na swoje wartości.
2. Otwórz Windows PowerShell jako administrator w folderze ze skryptem.
3. Uruchom:

   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\Domain joiner.ps1"
   ```

4. Potwierdź dane, zaloguj się kontem domenowym i uruchom komputer ponownie.

Wartości można też podać bez edycji pliku:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Domain joiner.ps1" -Domena "firma.local" -NazwaKomputera "PC-001"
```

Nie zapisuj w skryptach haseł.
