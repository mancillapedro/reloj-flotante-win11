# Reloj flotante: PowerShell solo aloja la página y mantiene la ventana encima.
# Compatible con Windows PowerShell 5.1 y PowerShell 7 en Windows.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$form = [System.Windows.Forms.Form]::new()
$form.Text = 'Reloj flotante'
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.ClientSize = [System.Drawing.Size]::new(270, 88)
$form.BackColor = [System.Drawing.Color]::FromArgb(24, 30, 42)
$form.TopMost = $true
$form.ShowInTaskbar = $false

$browser = [System.Windows.Forms.WebBrowser]::new()
$browser.Dock = [System.Windows.Forms.DockStyle]::Fill
$browser.ScriptErrorsSuppressed = $true
$browser.IsWebBrowserContextMenuEnabled = $false
$browser.WebBrowserShortcutsEnabled = $false
$form.Controls.Add($browser)

$htmlPath = Join-Path $PSScriptRoot 'index.html'
if (-not (Test-Path -LiteralPath $htmlPath)) {
    [System.Windows.Forms.MessageBox]::Show(
        "No se encontró el archivo de la interfaz:`n$htmlPath",
        'Reloj flotante',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    $form.Dispose()
    return
}

$htmlUri = [System.Uri]::new((Resolve-Path -LiteralPath $htmlPath).Path).AbsoluteUri
$browser.Navigate($htmlUri)

try {
    [void]$form.ShowDialog()
} finally {
    $browser.Dispose()
    $form.Dispose()
}
