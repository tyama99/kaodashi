param([string]$Out)
Add-Type -AssemblyName System.Drawing
$W = 1600; $H = 900
$bmp = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'

# 背景（空と地面）
$sky = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.Rectangle 0,0,$W,$H), ([System.Drawing.Color]::FromArgb(255,255,214,140)), ([System.Drawing.Color]::FromArgb(255,255,244,220)), 90
$g.FillRectangle($sky, 0, 0, $W, $H)
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,255,140,60))), 1300, 80, 180, 180)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,120,180,90))), 0, 760, $W, 140)

# 題字
$font = New-Object System.Drawing.Font 'Yu Gothic UI', 64, ([System.Drawing.FontStyle]::Bold)
$fmt = New-Object System.Drawing.StringFormat; $fmt.Alignment = 'Center'
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,200,40,46))), 400, 30, 800, 110)
$g.DrawString('顔出し看板サンプル', $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF 400, 38, 800, 110), $fmt)

# 人物2人（体・髪）。顔の穴はあとで透明にする
function Draw-Person($cx, $cy, $body, $hair) {
  $g.FillEllipse((New-Object System.Drawing.SolidBrush $hair), $cx - 150, $cy - 175, 300, 330)      # 髪
  $g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,240,198,160))), $cx - 45, $cy + 100, 90, 90)  # 首
  [System.Drawing.PointF[]]$pts = @(
    [System.Drawing.PointF]::new($cx - 90, $cy + 170),
    [System.Drawing.PointF]::new($cx - 250, $cy + 230),
    [System.Drawing.PointF]::new($cx - 290, 900),
    [System.Drawing.PointF]::new($cx + 290, 900),
    [System.Drawing.PointF]::new($cx + 250, $cy + 230),
    [System.Drawing.PointF]::new($cx + 90, $cy + 170)
  )
  $g.FillPolygon((New-Object System.Drawing.SolidBrush $body), $pts)                                 # 体
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255,250,245,235)), 22
  $g.DrawLine($pen, ($cx - 80), ($cy + 175), $cx, ($cy + 330)); $g.DrawLine($pen, ($cx + 80), ($cy + 175), $cx, ($cy + 330))  # 襟
  $g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,240,200,70))), ($cx - 270), ($cy + 400), 540, 90)  # 帯
  $ring = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255,74,46,20)), 12
  $g.DrawEllipse($ring, $cx - 112, $cy - 140, 224, 270)                                                # 穴の縁
}
Draw-Person 520 380 ([System.Drawing.Color]::FromArgb(255,36,66,127)) ([System.Drawing.Color]::FromArgb(255,40,30,25))
Draw-Person 1080 380 ([System.Drawing.Color]::FromArgb(255,194,58,107)) ([System.Drawing.Color]::FromArgb(255,40,30,25))

# 顔の穴を透明にくり抜く
$g.CompositingMode = 'SourceCopy'
$clear = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(0,0,0,0))
$g.FillEllipse($clear, 520 - 106, 380 - 134, 212, 258)
$g.FillEllipse($clear, 1080 - 106, 380 - 134, 212, 258)

$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
