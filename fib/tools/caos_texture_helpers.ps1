# Funcions de dibuix dels atles de Ciudad Caos 2.0. Es carrega amb `. caos_texture_helpers.ps1`
# des de `make_caos_textures.ps1` i `make_caos_arrabal_textures.ps1`, que hi posen `$rng`.
Add-Type -AssemblyName System.Drawing

function Get-Tone([string]$hex, [int]$alpha = 255) {
	$c = [Drawing.ColorTranslator]::FromHtml($hex)
	[Drawing.Color]::FromArgb($alpha, $c.R, $c.G, $c.B)
}

function New-Canvas([int]$w, [int]$h) {
	$bmp = [Drawing.Bitmap]::new($w, $h, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [Drawing.Graphics]::FromImage($bmp)
	$g.SmoothingMode = 'AntiAlias'
	$g.TextRenderingHint = 'AntiAlias'
	$g.InterpolationMode = 'HighQualityBicubic'
	@($bmp, $g)
}

# Text ajustat a una caixa: es dibuixa com a traçat perquè ompli l'amplada.
function Add-Text($g, [string]$text, [string]$font, [string]$style, [string]$color, $x, $y, $w, $h, [string]$shadow = '') {
	$path = [Drawing.Drawing2D.GraphicsPath]::new()
	$family = [Drawing.FontFamily]::new($font)
	$path.AddString($text, $family, [int][Drawing.FontStyle]$style, 100, [Drawing.PointF]::new(0, 0), [Drawing.StringFormat]::GenericTypographic)
	$b = $path.GetBounds()
	$s = [Math]::Min($w / $b.Width, $h / $b.Height)
	$sx = [Math]::Min($s * 1.12, $w / $b.Width)
	$m = [Drawing.Drawing2D.Matrix]::new()
	$m.Translate($x + ($w - $b.Width * $sx) / 2, $y + ($h - $b.Height * $s) / 2)
	$m.Scale($sx, $s)
	$m.Translate(-$b.X, -$b.Y)
	$path.Transform($m)
	if ($shadow) {
		$g.TranslateTransform(5, 5)
		$g.FillPath([Drawing.SolidBrush]::new((Get-Tone $shadow)), $path)
		$g.TranslateTransform(-5, -5)
	}
	$g.FillPath([Drawing.SolidBrush]::new((Get-Tone $color)), $path)
}

# Cent cinquanta anys de sol i pols: descolorit, regalims, escrostonats i rovell.
function Add-Wear($g, $x, $y, $w, $h, [double]$amount = 1.0) {
	$g.SetClip([Drawing.Rectangle]::new($x, $y, $w, $h))
	$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#8d8470' ([int](46 * $amount)))), $x, $y, $w, $h)
	for ($i = 0; $i -lt 70 * $amount * $w / 1024; $i++) {
		$px = $x + $rng.Next($w); $len = $rng.Next(20, $h)
		$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#2a2118' $rng.Next(6, 34))), $px, $y, $rng.Next(2, 14), $len)
	}
	for ($i = 0; $i -lt 80 * $amount * $w / 1024; $i++) {
		$px = $x + $rng.Next($w); $py = $y + $rng.Next($h); $r = 1.5 + 6 * [Math]::Pow($rng.NextDouble(), 3); if ($rng.Next(3) -gt 0) { $py = $y + $(if ($rng.Next(2)) { $rng.Next(16) } else { $h - $rng.Next(16) }) }
		$tone = @('#c9c2b0', '#6b3a1c', '#4a2a17', '#a39a86')[$rng.Next(4)]
		$pts = 0..6 | ForEach-Object { $a = 0.9 * $_; [Drawing.PointF]::new($px + $r * (0.5 + $rng.NextDouble()) * [Math]::Cos($a), $py + $r * (0.4 + $rng.NextDouble()) * [Math]::Sin($a)) }
		$g.FillPolygon([Drawing.SolidBrush]::new((Get-Tone $tone $rng.Next(120, 235))), [Drawing.PointF[]]$pts)
	}
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#33261b' 150), 7), $x + 3, $y + 3, $w - 7, $h - 7)
	$g.ResetClip()
}

function Add-Board($g, $x, $y, $w, $h, [string]$back) {
	$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone $back)), $x, $y, $w, $h)
}

function Add-Leaf($g, $x, $y, [double]$angle, $len, $width, [string]$tone, [string]$vein) {
	$state = $g.Save()
	$g.TranslateTransform($x, $y); $g.RotateTransform($angle)
	$p = [Drawing.Drawing2D.GraphicsPath]::new()
	$p.AddBezier(0, 0, $len * 0.25, -$width, $len * 0.7, -$width * 0.9, $len, 0)
	$p.AddBezier($len, 0, $len * 0.7, $width * 0.9, $len * 0.25, $width, 0, 0)
	$base = Get-Tone $tone
	$k = 0.72 + 0.5 * $rng.NextDouble()
	$c = [Drawing.Color]::FromArgb(255, [Math]::Min(255, $base.R * $k), [Math]::Min(255, $base.G * $k), [Math]::Min(255, $base.B * $k))
	$g.FillPath([Drawing.SolidBrush]::new($c), $p)
	if ($vein) { $g.DrawLine([Drawing.Pen]::new((Get-Tone $vein 150), [Math]::Max(1.2, $width * 0.10)), 0, 0, $len * 0.95, 0) }
	$g.Restore($state)
}
