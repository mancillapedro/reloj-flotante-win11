# Reloj flotante para Windows 10/11

Reloj de escritorio minimalista hecho con PowerShell y Windows Forms. No requiere instalar .NET por separado. Es compatible con Windows PowerShell 5.1 y PowerShell 7 en Windows.

## Ejecutar

Abre PowerShell en esta carpeta y ejecuta:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RelojMinimalista.ps1
```

## Uso

- Arrastra el reloj desde cualquier parte para moverlo.
- Arrastra la esquina inferior derecha para cambiar su tamaño.
- Haz doble clic en la hora para alternar entre formato de 12 y 24 horas.
- Haz clic derecho para mostrar las opciones: segundos, fecha, formato, mantener encima, centrar y salir.
- La posición, el tamaño y las opciones se guardan en `%LOCALAPPDATA%\RelojFlotanteWin\settings.json`.
- Pulsa `Esc` para cerrar.
