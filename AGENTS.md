# Agent notes

- This repo contains one Windows clock app. `RelojMinimalista.ps1` is the minimal Windows Forms host; `index.html`, `styles.css` and `app.js` implement the UI and clock. The host uses the built-in WebBrowser control, sets the window always on top and loads the local HTML. Keep the web code compatible with that control's legacy Internet Explorer engine.
- The app targets Windows PowerShell 5.1 and PowerShell 7 on Windows. Run it with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RelojMinimalista.ps1`; validate UI changes in a running Windows session.
- The window is fixed-size and settings are not persisted. Clock options reset on restart. There is no automated UI test, lint, or formatter configuration.
