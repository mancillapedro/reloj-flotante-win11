# Agent notes

- This repo contains one app: `RelojMinimalista.ps1`, a Windows Forms clock script compatible with Windows PowerShell 5.1 and PowerShell 7 on Windows. The UI requires Windows; this repository has no automated test, lint, or formatter configuration.
- Run it on Windows with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RelojMinimalista.ps1`; validate interaction changes in the running UI.
- Settings, including position and size, persist in `%LOCALAPPDATA%\RelojFlotanteWin\settings.json`. Keep its existing setting names compatible.
