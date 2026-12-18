param([string]$Out)
Add-Type -AssemblyName System.Drawing
$W = 600; $H = 900
$bmp = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))   # 背景は透明

function C($a, $r, $gg, $b) { [System.Drawing.Color]::FromArgb($a, $r, $gg, $b) }
function B($col) { New-Object System.Drawing.SolidBrush $col }
$navy = C 255 34 40 70; $navyDark = C 255 22 26 48; $red = C 255 190 40 45

# 体（肩から下）
[System.Drawing.PointF[]]$body = @(
  [System.Drawing.PointF]::new(200, 360), [System.Drawing.PointF]::new(60, 430),
  [System.Drawing.PointF]::new(30, 900),  [System.Drawing.PointF]::new(570, 900),
  [System.Drawing.PointF]::new(540, 430), [System.Drawing.PointF]::new(400, 360))
$g.FillPolygon((B $navy), $body)
# 襟の合わせ
$pen = New-Object System.Drawing.Pen $navyDark, 18
$g.DrawLine($pen, 210, 370, 330, 560); $g.DrawLine($pen, 390, 370, 300, 520)
# 帯
$g.FillRectangle((B $red), 45, 640, 510, 70)
$g.FillRectangle((B (C 255 140 25 30)), 45, 668, 510, 12)
# 手裏剣
[System.Drawing.PointF[]]$star = @()
for ($i = 0; $i -lt 8; $i++) {
  $a = [Math]::PI * $i / 4; $r = $(if ($i % 2 -eq 0) { 42 } else { 14 })
  $star += [System.Drawing.PointF]::new(430 + $r * [Math]::Cos($a), 520 + $r * [Math]::Sin($a))
}
$g.FillPolygon((B (C 255 170 175 185)), $star)
$g.FillEllipse((B $navy), 421, 511, 18, 18)
# 頭巾（顔のまわり）と結び目
$g.FillEllipse((B $navy), 140, 40, 320, 360)
[System.Drawing.PointF[]]$knot = @(
  [System.Drawing.PointF]::new(440, 150), [System.Drawing.PointF]::new(545, 105),
  [System.Drawing.PointF]::new(520, 170), [System.Drawing.PointF]::new(560, 230),
  [System.Drawing.PointF]::new(445, 205))
$g.FillPolygon((B $navy), $knot)
$g.DrawEllipse((New-Object System.Drawing.Pen $navyDark, 6), 140, 40, 320, 360)

# 顔の穴を透明にくり抜く
$g.CompositingMode = 'SourceCopy'
$g.FillEllipse((B (C 0 0 0 0)), 205, 105, 190, 235)
$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
