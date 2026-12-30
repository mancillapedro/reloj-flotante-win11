# Reloj flotante para Windows 10/11

Reloj minimalista de escritorio. PowerShell crea una ventana sin bordes, carga la página local y la mantiene siempre encima. La interfaz y el reloj están hechos con HTML, CSS y JavaScript. El anfitrión usa el control WebBrowser incluido en Windows, sin dependencias adicionales. Compatible con Windows PowerShell 5.1 y PowerShell 7 en Windows.

> **Compatibilidad:** WebBrowser utiliza el motor heredado de Internet Explorer. El código de la página evita APIs y estilos web modernos; no se recomienda abrirla como una app web independiente en navegadores actuales.

## Archivos

Mantén estos cuatro archivos juntos en la misma carpeta:

- `RelojMinimalista.ps1`: crea la ventana fija y siempre visible, y carga la página local.
- `index.html`: estructura de la interfaz.
- `styles.css`: presentación del reloj y su menú.
- `app.js`: actualización de hora/fecha y opciones del menú.

## Ejecutar

Abre PowerShell en la carpeta y ejecuta:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RelojMinimalista.ps1
```

## Uso

- La ventana aparece centrada, mide 270 × 88 píxeles y permanece siempre encima.
- Haz clic derecho para mostrar u ocultar los segundos o la fecha, o cambiar entre formato de 12 y 24 horas.
- Haz doble clic en la hora para alternar entre formato de 12 y 24 horas.
- Pulsa `Alt+F4` para cerrar.
- La ventana no se puede mover ni redimensionar. Las opciones no se guardan y vuelven a sus valores predeterminados al reiniciar.
