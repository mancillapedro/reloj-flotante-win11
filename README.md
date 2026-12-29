# Reloj flotante para Windows 11

Incluye dos versiones:

- **Minimalista en PowerShell** (`RelojMinimalista.ps1`): no requiere instalar .NET por separado.
- **WPF en .NET 8** (`RelojFlotanteWin.csproj`): tarjeta oscura con un poco más de información visual.

## Ejecutar la versión minimalista

En Windows, abre PowerShell en esta carpeta y ejecuta:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RelojMinimalista.ps1
```

Arrastra el reloj para moverlo, haz doble clic en la hora para cambiar el formato y clic derecho para abrir las opciones.

## Ejecutar la versión WPF

Necesitas Windows 10/11 y el SDK de .NET 8 instalado. Abre una terminal en esta carpeta y ejecuta:

```powershell
dotnet run --project .\RelojFlotanteWin.csproj
```

## Crear un ejecutable

Para generar una carpeta de publicación para Windows x64:

```powershell
dotnet publish .\RelojFlotanteWin.csproj -c Release -r win-x64 --self-contained true /p:PublishSingleFile=true
```

El ejecutable se genera en `bin\Release\net8.0-windows\win-x64\publish\RelojFlotanteWin.exe`.

## Uso

- Arrastra la tarjeta para moverla.
- Haz doble clic en el reloj para alternar entre formato de 12 y 24 horas.
- Haz clic derecho para mostrar las opciones: segundos, fecha, formato, mantener encima, centrar y salir.
- La posición y las opciones se guardan en `%LOCALAPPDATA%\RelojFlotanteWin\settings.json`.
- Pulsa `Esc` o usa el botón `×` para cerrar.
