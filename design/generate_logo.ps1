$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function New-RoundRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = [Math]::Max(0.5, $r * 2)
  if ($d -gt $w) { $d = $w }
  if ($d -gt $h) { $d = $h }
  $path.AddArc($x, $y, $d, $d, 180, 90)
  $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  return $path
}

function Draw-Logo([System.Drawing.Graphics]$g, [int]$size) {
  # Match the HTML preview: 64px mark inside a 96px app icon.
  $markRatio = 64.0 / 96.0
  $mark = $size * $markRatio
  $offset = ($size - $mark) / 2.0
  $s = $mark / 64.0
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

  $blue = [System.Drawing.Color]::FromArgb(255, 29, 155, 240)
  $g.Clear($blue)
  $g.TranslateTransform([float]$offset, [float]$offset)

  $stack = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(92, 255, 255, 255))
  $white = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)

  $stackPath = New-RoundRectPath (16 * $s) (5.5 * $s) (45 * $s) (47.5 * $s) (5 * $s)
  $g.FillPath($stack, $stackPath)

  $dx = -2 * $s
  $dy = 3 * $s
  $p1 = New-RoundRectPath ((10 * $s) + $dx) ((10 * $s) + $dy) (26 * $s) (44 * $s) (3.5 * $s)
  $p2 = New-RoundRectPath ((40 * $s) + $dx) ((10 * $s) + $dy) (14 * $s) (20 * $s) (3 * $s)
  $p3 = New-RoundRectPath ((40 * $s) + $dx) ((34 * $s) + $dy) (14 * $s) (20 * $s) (3 * $s)
  $g.FillPath($white, $p1)
  $g.FillPath($white, $p2)
  $g.FillPath($white, $p3)

  $stackPath.Dispose(); $p1.Dispose(); $p2.Dispose(); $p3.Dispose()
  $stack.Dispose(); $white.Dispose()
}

function New-LogoBitmap([int]$size, [bool]$opaque) {
  $format = if ($opaque) {
    [System.Drawing.Imaging.PixelFormat]::Format24bppRgb
  } else {
    [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
  }
  $bmp = New-Object System.Drawing.Bitmap $size, $size, $format
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  Draw-Logo $g $size
  $g.Dispose()
  return $bmp
}

function New-MacBitmap([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([System.Drawing.Color]::Transparent)

  $inset = [Math]::Max(1, [int][Math]::Round($size * 0.08))
  $inner = $size - 2 * $inset
  $logo = New-LogoBitmap $inner $true
  $radius = [Math]::Max(2, $inner * 0.22)
  $clip = New-RoundRectPath $inset $inset $inner $inner $radius
  $g.SetClip($clip)
  $g.DrawImage($logo, $inset, $inset, $inner, $inner)
  $g.ResetClip()
  $clip.Dispose(); $logo.Dispose(); $g.Dispose()
  return $bmp
}

function Save-Png([System.Drawing.Bitmap]$bmp, [string]$path) {
  $dir = Split-Path $path -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
}

function Save-Ico([string]$path, [int[]]$sizes) {
  $msList = @()
  foreach ($size in $sizes) {
    $bmp = New-LogoBitmap $size $true
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $msList += ,$ms
  }

  $fs = [System.IO.File]::Create($path)
  $bw = New-Object System.IO.BinaryWriter $fs
  $bw.Write([uint16]0)
  $bw.Write([uint16]1)
  $bw.Write([uint16]$sizes.Count)
  $offset = 6 + (16 * $sizes.Count)
  for ($i = 0; $i -lt $sizes.Count; $i++) {
    $size = $sizes[$i]
    $bytes = $msList[$i].ToArray()
    $bw.Write([byte]($(if ($size -ge 256) { 0 } else { $size })))
    $bw.Write([byte]($(if ($size -ge 256) { 0 } else { $size })))
    $bw.Write([byte]0)
    $bw.Write([byte]0)
    $bw.Write([uint16]1)
    $bw.Write([uint16]32)
    $bw.Write([uint32]$bytes.Length)
    $bw.Write([uint32]$offset)
    $offset += $bytes.Length
  }
  foreach ($ms in $msList) {
    $bw.Write($ms.ToArray())
    $ms.Dispose()
  }
  $bw.Dispose(); $fs.Dispose()
}

$root = Split-Path $PSScriptRoot -Parent
if (-not $root) { $root = 'D:\Projects\manga_reader' }

$iosDir = Join-Path $root 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
$ios = @{
  'Icon-App-20x20@1x.png' = 20
  'Icon-App-20x20@2x.png' = 40
  'Icon-App-20x20@3x.png' = 60
  'Icon-App-29x29@1x.png' = 29
  'Icon-App-29x29@2x.png' = 58
  'Icon-App-29x29@3x.png' = 87
  'Icon-App-40x40@1x.png' = 40
  'Icon-App-40x40@2x.png' = 80
  'Icon-App-40x40@3x.png' = 120
  'Icon-App-60x60@2x.png' = 120
  'Icon-App-60x60@3x.png' = 180
  'Icon-App-76x76@1x.png' = 76
  'Icon-App-76x76@2x.png' = 152
  'Icon-App-83.5x83.5@2x.png' = 167
  'Icon-App-1024x1024@1x.png' = 1024
}
foreach ($name in $ios.Keys) {
  $bmp = New-LogoBitmap $ios[$name] $true
  Save-Png $bmp (Join-Path $iosDir $name)
  $bmp.Dispose()
}

$android = @{
  'mipmap-mdpi' = 48
  'mipmap-hdpi' = 72
  'mipmap-xhdpi' = 96
  'mipmap-xxhdpi' = 144
  'mipmap-xxxhdpi' = 192
}
foreach ($folder in $android.Keys) {
  $bmp = New-LogoBitmap $android[$folder] $false
  Save-Png $bmp (Join-Path $root "android\app\src\main\res\$folder\ic_launcher.png")
  $bmp.Dispose()
}

$macDir = Join-Path $root 'macos\Runner\Assets.xcassets\AppIcon.appiconset'
foreach ($size in 16, 32, 64, 128, 256, 512, 1024) {
  $bmp = New-MacBitmap $size
  Save-Png $bmp (Join-Path $macDir "app_icon_$size.png")
  $bmp.Dispose()
}

Save-Ico (Join-Path $root 'windows\runner\resources\app_icon.ico') @(16, 32, 48, 64, 128, 256)

$preview = New-LogoBitmap 1024 $true
Save-Png $preview (Join-Path $root 'design\logo-1024.png')
$preview.Dispose()

Write-Output 'logo assets written'
