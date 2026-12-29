# Reloj flotante minimalista para Windows 10/11
# Compatible con Windows PowerShell 5.1 y PowerShell 7 en Windows.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$script:settingsPath = Join-Path $env:LOCALAPPDATA 'RelojFlotanteWin\settings.json'
$script:settings = @{
    ShowSeconds = $false
    ShowDate = $true
    Use24HourFormat = $true
    AlwaysOnTop = $true
    Left = $null
    Top = $null
    Width = 220
    Height = 82
}

try {
    if (Test-Path -LiteralPath $script:settingsPath) {
        $saved = Get-Content -LiteralPath $script:settingsPath -Raw | ConvertFrom-Json
        foreach ($key in @('ShowSeconds', 'ShowDate', 'Use24HourFormat', 'AlwaysOnTop', 'Left', 'Top', 'Width', 'Height')) {
            if ($null -ne $saved.$key) { $script:settings[$key] = $saved.$key }
        }
    }
} catch { }

$form = [System.Windows.Forms.Form]::new()
$form.Text = 'Reloj flotante'
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
$form.ClientSize = [System.Drawing.Size]::new(220, 82)
$form.MinimumSize = [System.Drawing.Size]::new(150, 54)
$form.BackColor = [System.Drawing.Color]::FromArgb(24, 30, 42)
$form.ForeColor = [System.Drawing.Color]::White
$form.Opacity = 0.94
$form.TopMost = [bool]$script:settings.AlwaysOnTop
$form.ShowInTaskbar = $false
$form.KeyPreview = $true
$form.Padding = [System.Windows.Forms.Padding]::Empty

$timeLabel = [System.Windows.Forms.Label]::new()
$timeLabel.AutoSize = $false
$timeLabel.Padding = [System.Windows.Forms.Padding]::new(12, 0, 0, 0)
$timeLabel.Dock = [System.Windows.Forms.DockStyle]::Top
$timeLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$timeLabel.Font = [System.Drawing.Font]::new('Segoe UI Light', 31, [System.Drawing.FontStyle]::Regular)
$timeLabel.ForeColor = [System.Drawing.Color]::White
$timeLabel.BackColor = [System.Drawing.Color]::Transparent

$dateLabel = [System.Windows.Forms.Label]::new()
$dateLabel.AutoSize = $false
$dateLabel.Padding = [System.Windows.Forms.Padding]::new(12, 0, 20, 0)
$dateLabel.Dock = [System.Windows.Forms.DockStyle]::Bottom
$dateLabel.Height = 21
$dateLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
$dateLabel.Font = [System.Drawing.Font]::new('Segoe UI', 9, [System.Drawing.FontStyle]::Regular)
$dateLabel.ForeColor = [System.Drawing.Color]::FromArgb(170, 183, 199)
$dateLabel.BackColor = [System.Drawing.Color]::Transparent

$form.Controls.Add($dateLabel)
$form.Controls.Add($timeLabel)

$resizeGrip = [System.Windows.Forms.Label]::new()
$resizeGrip.Text = '◢'
$resizeGrip.AutoSize = $false
$resizeGrip.Size = [System.Drawing.Size]::new(18, 18)
$resizeGrip.Location = [System.Drawing.Point]::new($form.ClientSize.Width - 18, $form.ClientSize.Height - 18)
$resizeGrip.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Right
$resizeGrip.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$resizeGrip.Font = [System.Drawing.Font]::new('Segoe UI', 10)
$resizeGrip.ForeColor = [System.Drawing.Color]::FromArgb(145, 160, 180)
$resizeGrip.BackColor = [System.Drawing.Color]::Transparent
$resizeGrip.Cursor = [System.Windows.Forms.Cursors]::SizeNWSE
$form.Controls.Add($resizeGrip)
$resizeGrip.BringToFront()

$menu = [System.Windows.Forms.ContextMenuStrip]::new()
$menu.BackColor = [System.Drawing.Color]::FromArgb(34, 40, 52)
$menu.ForeColor = [System.Drawing.Color]::White

function Add-MenuToggle([string]$title, [string]$settingName, [bool]$isChecked) {
    $item = [System.Windows.Forms.ToolStripMenuItem]::new($title)
    $item.CheckOnClick = $true
    $item.Checked = $isChecked
    $item.Add_Click({
        $script:settings[$settingName] = $item.Checked
        if ($settingName -eq 'AlwaysOnTop') { $form.TopMost = $item.Checked }
        Update-Clock
        Save-Settings
    }.GetNewClosure())
    [void]$menu.Items.Add($item)
}

function Save-Settings {
    try {
        $script:settings.Left = $form.Left
        $script:settings.Top = $form.Top
        $script:settings.Width = $form.ClientSize.Width
        $script:settings.Height = $form.ClientSize.Height
        $folder = Split-Path -Parent $script:settingsPath
        if (-not (Test-Path -LiteralPath $folder)) {
            [void](New-Item -ItemType Directory -Path $folder -Force)
        }
        $script:settings | ConvertTo-Json | Set-Content -LiteralPath $script:settingsPath -Encoding UTF8
    } catch { }
}

function Update-TimeLayout {
    $dateHeight = if ($dateLabel.Visible) { $dateLabel.Height } else { 0 }
    $timeLabel.Height = [Math]::Max(30, $form.ClientSize.Height - $dateHeight)
}

function Update-Clock {
    $now = Get-Date
    $format = if ($script:settings.Use24HourFormat) { 'HH:mm' } else { 'hh:mm tt' }
    if ($script:settings.ShowSeconds) { $format = $format.Replace('mm', 'mm:ss') }
    $timeLabel.Text = $now.ToString($format, [System.Globalization.CultureInfo]::GetCultureInfo('es-ES'))
    $dateLabel.Text = $now.ToString("dddd, d 'de' MMMM", [System.Globalization.CultureInfo]::GetCultureInfo('es-ES'))
    $dateLabel.Visible = [bool]$script:settings.ShowDate
    Update-TimeLayout
    $fontSize = if ($script:settings.ShowSeconds) { 24 } else { 31 }
    if ($timeLabel.Font.Size -ne $fontSize) {
        $oldFont = $timeLabel.Font
        $timeLabel.Font = [System.Drawing.Font]::new('Segoe UI Light', $fontSize, [System.Drawing.FontStyle]::Regular)
        $oldFont.Dispose()
    }
}

$form.Add_Resize({ Update-TimeLayout }.GetNewClosure())

Add-MenuToggle 'Mostrar segundos' 'ShowSeconds' ([bool]$script:settings.ShowSeconds)
Add-MenuToggle 'Mostrar fecha' 'ShowDate' ([bool]$script:settings.ShowDate)
Add-MenuToggle 'Formato de 24 horas' 'Use24HourFormat' ([bool]$script:settings.Use24HourFormat)
Add-MenuToggle 'Siempre visible' 'AlwaysOnTop' ([bool]$script:settings.AlwaysOnTop)
[void]$menu.Items.Add([System.Windows.Forms.ToolStripSeparator]::new())
$centerItem = [System.Windows.Forms.ToolStripMenuItem]::new('Centrar reloj')
$centerItem.Add_Click({
    $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $form.Left = $bounds.Left + [int](($bounds.Width - $form.Width) / 2)
    $form.Top = $bounds.Top + [int](($bounds.Height - $form.Height) / 2)
    Save-Settings
})
[void]$menu.Items.Add($centerItem)
$exitItem = [System.Windows.Forms.ToolStripMenuItem]::new('Salir')
$exitItem.Add_Click({ $form.Close() })
[void]$menu.Items.Add($exitItem)
$form.ContextMenuStrip = $menu
$timeLabel.ContextMenuStrip = $menu
$dateLabel.ContextMenuStrip = $menu

# Capturar el ratón permite mover y redimensionar aunque el puntero salga del control.
$script:dragPoint = $null
$script:resizeStart = $null
$beginDrag = {
    if ($_.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
        $script:dragPoint = [System.Windows.Forms.Cursor]::Position
        $form.Capture = $true
    }
}.GetNewClosure()
$moveDrag = {
    if ([System.Windows.Forms.Control]::MouseButtons -eq [System.Windows.Forms.MouseButtons]::Left) {
        $current = [System.Windows.Forms.Cursor]::Position
        if ($null -ne $script:resizeStart) {
            $deltaX = $current.X - $script:resizeStart.Point.X
            $deltaY = $current.Y - $script:resizeStart.Point.Y
            $newWidth = [Math]::Max($form.MinimumSize.Width, $script:resizeStart.Width + $deltaX)
            $newHeight = [Math]::Max($form.MinimumSize.Height, $script:resizeStart.Height + $deltaY)
            $form.ClientSize = [System.Drawing.Size]::new($newWidth, $newHeight)
        } elseif ($null -ne $script:dragPoint) {
            $form.Left += $current.X - $script:dragPoint.X
            $form.Top += $current.Y - $script:dragPoint.Y
            $script:dragPoint = $current
        }
    }
}.GetNewClosure()
$endDrag = {
    $wasInteracting = $null -ne $script:dragPoint -or $null -ne $script:resizeStart
    $script:dragPoint = $null
    $script:resizeStart = $null
    $form.Capture = $false
    if ($wasInteracting) { Save-Settings }
}.GetNewClosure()
foreach ($control in @($form, $timeLabel, $dateLabel)) {
    $control.Add_MouseDown($beginDrag)
}
$form.Add_MouseMove($moveDrag)
$form.Add_MouseUp($endDrag)
$resizeGrip.Add_MouseDown({
    if ($_.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
        $script:resizeStart = @{
            Point = [System.Windows.Forms.Cursor]::Position
            Width = $form.ClientSize.Width
            Height = $form.ClientSize.Height
        }
        $form.Capture = $true
    }
}.GetNewClosure())
$resizeGrip.ContextMenuStrip = $menu

$toggleFormat = {
    $script:settings.Use24HourFormat = -not [bool]$script:settings.Use24HourFormat
    Update-Clock
    Save-Settings
}
$form.Add_DoubleClick($toggleFormat)
$timeLabel.Add_DoubleClick($toggleFormat)
$form.Add_KeyDown({ if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Escape) { $form.Close() } })
$form.Add_FormClosed({ Save-Settings })

Update-Clock
try {
    $savedWidth = [int]$script:settings.Width
    $savedHeight = [int]$script:settings.Height
    if ($savedWidth -ge $form.MinimumSize.Width -and $savedHeight -ge $form.MinimumSize.Height) {
        $form.ClientSize = [System.Drawing.Size]::new($savedWidth, $savedHeight)
    }
} catch { }

if ($null -ne $script:settings.Left -and $null -ne $script:settings.Top) {
    $form.Left = [int]$script:settings.Left
    $form.Top = [int]$script:settings.Top
} else {
    $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $form.Left = $bounds.Left + [int](($bounds.Width - $form.Width) / 2)
    $form.Top = $bounds.Top + [int](($bounds.Height - $form.Height) / 2)
}

$timer = [System.Windows.Forms.Timer]::new()
$timer.Interval = 250
$timer.Add_Tick({ Update-Clock })
$timer.Start()
[void]$form.ShowDialog()
$timer.Stop()
$timer.Dispose()
$menu.Dispose()
$form.Dispose()
