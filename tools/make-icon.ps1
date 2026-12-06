# Convert a PNG icon into appicon.png + windows/icon.ico (multi-size).
# Usage: powershell -ExecutionPolicy Bypass -File tools\make-icon.ps1 -Source <PNG path>
param(
  [Parameter(Mandatory = $true)][string]$Source
)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot  # ...\FirmyVPN
$srcImg = [System.Drawing.Image]::FromFile((Resolve-Path $Source))

function Resize-Png([System.Drawing.Image]$img, [int]$size) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.DrawImage($img, 0, 0, $size, $size)
  $g.Dispose()
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  return $ms.ToArray()
}

# appicon.png (1024)
$appIcon = "$root\build\appicon.png"
$bmp1024 = New-Object System.Drawing.Bitmap(1024, 1024)
$g = [System.Drawing.Graphics]::FromImage($bmp1024)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($srcImg, 0, 0, 1024, 1024)
$g.Dispose()
$bmp1024.Save($appIcon, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp1024.Dispose()

# ICO with PNG entries 16..256
$sizes = @(16, 20, 24, 32, 40, 48, 64, 96, 128, 256)
$blobs = @()
foreach ($s in $sizes) { $blobs += ,@($s, (Resize-Png $srcImg $s)) }

$icoPath = "$root\build\windows\icon.ico"
$fs = [System.IO.File]::Create($icoPath)
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([UInt16]0)          # reserved
$bw.Write([UInt16]1)          # type = icon
$bw.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
foreach ($pair in $blobs) {
  $s = [int]$pair[0]; $data = [byte[]]$pair[1]
  $dim = if ($s -ge 256) { 0 } else { $s }
  $bw.Write([Byte]$dim)       # width
  $bw.Write([Byte]$dim)       # height
  $bw.Write([Byte]0)          # palette
  $bw.Write([Byte]0)          # reserved
  $bw.Write([UInt16]1)        # planes
  $bw.Write([UInt16]32)       # bpp
  $bw.Write([UInt32]$data.Length)
  $bw.Write([UInt32]$offset)
  $offset += $data.Length
}
foreach ($pair in $blobs) { $bw.Write([byte[]]$pair[1]) }
$bw.Flush(); $bw.Close(); $fs.Close()
$srcImg.Dispose()
Write-Host "icon.ico: $((Get-Item $icoPath).Length) bytes, appicon.png: $((Get-Item $appIcon).Length) bytes"
