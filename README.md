# Helpdesk

Simple PowerShell and Python scripts that make helpdesk work easier.

## Domain joiner

File: `Domain joiner.ps1`

Joins a Windows computer to an Active Directory domain and sets its name.

**Requirements:** Windows Pro, Enterprise or Education, a connection to the company network (or VPN), and an account allowed to join computers to the domain.

**Usage:**

1. At the top of the script, replace `[domain name]` and `[computer name]` with your values.
2. Open Windows PowerShell as administrator in the folder with the script.
3. Run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\Domain joiner.ps1"
   ```

4. Confirm the details, sign in with a domain account and restart the computer.

You can also pass the values without editing the file:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Domain joiner.ps1" -Domain "company.local" -ComputerName "PC-001"
```

Do not store passwords in the scripts.
