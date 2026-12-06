# Draw the FirmyVPN app icon (1024x1024 PNG) with System.Drawing.
# Deep green-black rounded square + aurora glows + glass shield + lime keyhole.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$out = Join-Path (Split-Path -Parent $PSScriptRoot) "build\icon-source.png"
$size = 1024
$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.Clear([System.Drawing.Color]::Transparent)

# ---- rounded-square clip ----
$radius = 224
$rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
$roundPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$d = $radius * 2
$roundPath.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
$roundPath.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
$roundPath.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
$roundPath.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
$roundPath.CloseFigure()
$g.SetClip($roundPath)

# ---- background gradient ----
$bgRect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
  $bgRect,
  [System.Drawing.Color]::FromArgb(255, 5, 20, 12),
  [System.Drawing.Color]::FromArgb(255, 1, 6, 4),
  90.0)
$g.FillRectangle($bg, $bgRect)

# ---- aurora glows (radial via PathGradientBrush) ----
function Add-Glow([System.Drawing.Graphics]$gfx, [int]$cx, [int]$cy, [int]$r, [System.Drawing.Color]$color, [int]$alpha) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddEllipse($cx - $r, $cy - $r, 2 * $r, 2 * $r)
  $pgb = New-Object System.Drawing.Drawing2D.PathGradientBrush($path)
  $pgb.CenterColor = [System.Drawing.Color]::FromArgb($alpha, $color)
  $pgb.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(0, $color))
  $gfx.FillPath($pgb, $path)
  $pgb.Dispose(); $path.Dispose()
}
Add-Glow $g 220 140 620 ([System.Drawing.Color]::FromArgb(163, 230, 53)) 120
Add-Glow $g 900 860 680 ([System.Drawing.Color]::FromArgb(45, 212, 191)) 95
Add-Glow $g 820 140 420 ([System.Drawing.Color]::FromArgb(56, 189, 248)) 45

# ---- faint grid ----
$gridPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(14, 255, 255, 255), 1)
for ($i = 0; $i -le $size; $i += 64) { $g.DrawLine($gridPen, $i, 0, $i, $size); $g.DrawLine($gridPen, 0, $i, $size, $i) }
$gridPen.Dispose()

# ---- shield path ----
$shield = New-Object System.Drawing.Drawing2D.GraphicsPath
$pts = @(
  (New-Object System.Drawing.PointF(512, 168)),
  (New-Object System.Drawing.PointF(788, 268)),
  (New-Object System.Drawing.PointF(788, 520)),
  (New-Object System.Drawing.PointF(770, 640)),
  (New-Object System.Drawing.PointF(700, 748)),
  (New-Object System.Drawing.PointF(600, 822)),
  (New-Object System.Drawing.PointF(512, 856)),
  (New-Object System.Drawing.PointF(424, 822)),
  (New-Object System.Drawing.PointF(324, 748)),
  (New-Object System.Drawing.PointF(254, 640)),
  (New-Object System.Drawing.PointF(236, 520)),
  (New-Object System.Drawing.PointF(236, 268))
)
$shield.AddPolygon($pts)

# glass fill
$shieldRect = $shield.GetBounds()
$fill = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
  $shieldRect,
  [System.Drawing.Color]::FromArgb(70, 163, 230, 53),
  [System.Drawing.Color]::FromArgb(22, 45, 212, 191),
  60.0)
$g.FillPath($fill, $shield)
$fill.Dispose()

# outer glow: wide low-alpha strokes
foreach ($w in @(64, 44, 28)) {
  $glowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(18, 163, 230, 53), $w)
  $glowPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $g.DrawPath($glowPen, $shield)
  $glowPen.Dispose()
}

# main stroke: lime -> mint
$stroke = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
  $shieldRect,
  [System.Drawing.Color]::FromArgb(255, 190, 242, 100),
  [System.Drawing.Color]::FromArgb(255, 45, 212, 191),
  55.0)
$pen = New-Object System.Drawing.Pen($stroke, 22)
$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawPath($pen, $shield)
$pen.Dispose(); $stroke.Dispose()

# ---- keyhole ----
$dark = [System.Drawing.Color]::FromArgb(255, 4, 17, 10)
$kb = New-Object System.Drawing.SolidBrush($dark)
$g.FillEllipse($kb, 512 - 58, 448 - 58, 116, 116)
$stem = New-Object System.Drawing.Drawing2D.GraphicsPath
$stem.AddPolygon(@(
  (New-Object System.Drawing.PointF(486, 492)),
  (New-Object System.Drawing.PointF(538, 492)),
  (New-Object System.Drawing.PointF(552, 648)),
  (New-Object System.Drawing.PointF(472, 648))
))
$g.FillPath($kb, $stem)
$kb.Dispose(); $stem.Dispose()

# keyhole rim glow
$kpen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(70, 190, 242, 100), 6)
$kpen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawEllipse($kpen, 512 - 58, 448 - 58, 116, 116)
$kpen.Dispose()

# ---- inner top highlight ----
$hl = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
  (New-Object System.Drawing.Rectangle(0, 0, $size, 380)),
  [System.Drawing.Color]::FromArgb(26, 255, 255, 255),
  [System.Drawing.Color]::FromArgb(0, 255, 255, 255),
  90.0)
$g.FillRectangle($hl, 0, 0, $size, 380)
$hl.Dispose()

# ---- border ----
$g.ResetClip()
$borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(60, 255, 255, 255), 3)
$g.DrawPath($borderPen, $roundPath)
$borderPen.Dispose()

$g.Dispose()
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Host "saved: $out"
