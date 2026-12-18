# Draws the Pocket app icon (a wallet) into assets/icon/. Run from the project root:
#   powershell -ExecutionPolicy Bypass -File tool/make_icons.ps1
Add-Type -AssemblyName System.Drawing

$black = [System.Drawing.Color]::FromArgb(255, 17, 17, 19)
$red = [System.Drawing.Color]::FromArgb(255, 215, 20, 47)
$white = [System.Drawing.Color]::White

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

# The wallet is drawn on a 1024 x 1024 canvas, then scaled around the centre.
function Draw-Glyph($g, [float]$scale) {
    $g.TranslateTransform(512, 512)
    $g.ScaleTransform($scale, $scale)
    $g.TranslateTransform(-512, -512)

    $back = New-RoundRect 292 262 440 200 50
    $g.FillPath((New-Object System.Drawing.SolidBrush($red)), $back)

    $body = New-RoundRect 232 340 560 400 76
    $g.FillPath((New-Object System.Drawing.SolidBrush($white)), $body)

    $tab = New-RoundRect 600 462 220 168 56
    $g.FillPath((New-Object System.Drawing.SolidBrush($red)), $tab)
    $g.FillEllipse((New-Object System.Drawing.SolidBrush($white)), 652, 520, 52, 52)
    $g.ResetTransform()
}

function Save-Image([string]$path, [scriptblock]$paint) {
    $bmp = New-Object System.Drawing.Bitmap 1024, 1024, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.Clear([System.Drawing.Color]::Transparent)
    & $paint $g
    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

$dir = Join-Path (Get-Location) 'assets/icon'
New-Item -ItemType Directory -Force $dir | Out-Null

# Launcher icon: black square with the wallet (the OS rounds the corners).
Save-Image (Join-Path $dir 'icon.png') {
    param($g)
    $g.Clear($black)
    Draw-Glyph $g 1.0
}

# Android adaptive icon foreground: transparent, wallet inside the safe zone.
Save-Image (Join-Path $dir 'icon_foreground.png') {
    param($g)
    Draw-Glyph $g 0.62
}

# Launch screen logo: the rounded black icon on a transparent background.
Save-Image (Join-Path $dir 'splash_logo.png') {
    param($g)
    $tile = New-RoundRect 112 112 800 800 190
    $g.FillPath((New-Object System.Drawing.SolidBrush($black)), $tile)
    $g.TranslateTransform(512, 512)
    $g.ScaleTransform(0.78, 0.78)
    $g.TranslateTransform(-512, -512)
    Draw-Glyph $g 1.0
}
Write-Host 'icons written to' $dir
