# Pinta les cares impreses del laboratori i de medicina: pissarra, optotip, radiografies i rètols.
# Ús: pwsh pinta_medic.ps1   (Windows; escriu a assets/materials/reserva/)
$d = Join-Path $PSScriptRoot '..\..\materials\reserva'
Add-Type -AssemblyName System.Drawing
$rng = New-Object Random 7
$px = [Drawing.GraphicsUnit]::Pixel
$bold = [Drawing.FontStyle]::Bold
$sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'

function New-Canvas($w, $h, $c) {
	$b = New-Object Drawing.Bitmap $w, $h
	$g = [Drawing.Graphics]::FromImage($b)
	$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAlias'
	$g.Clear([Drawing.Color]::FromArgb($c[0], $c[1], $c[2]))
	return @($b, $g)
}
function Br($a, $r, $gg, $b) { New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb($a, $r, $gg, $b)) }
function Pc($a, $r, $gg, $b, $w) { New-Object Drawing.Pen ([Drawing.Color]::FromArgb($a, $r, $gg, $b)), $w }
function Add-Dirt($g, $n, $w, $h, $r, $gg, $b, $max) {
	for ($i = 0; $i -lt $n; $i++) {
		$s = $rng.Next(10, $max)
		$g.FillEllipse((Br ($rng.Next(3, 12)) $r $gg $b), $rng.Next(-40, $w), $rng.Next(-40, $h), $s, [int]($s * (0.4 + $rng.NextDouble())))
	}
}

# --- Pissarra
$b, $g = New-Canvas 1024 640 @(34, 48, 42)
Add-Dirt $g 240 1024 640 190 200 190 260
$ch = Br 215 226 226 214; $ch2 = Br 200 226 190 110; $pen = Pc 205 224 224 212 3
function Tx($t, $x, $y, $s, $br) { $g.DrawString($t, (New-Object Drawing.Font 'Segoe Print', $s, ([Drawing.FontStyle]::Regular), $px), $br, $x, $y) }
Tx 'MUESTRA 7-B' 40 22 46 $ch
$g.DrawLine($pen, 44, 88, 360, 84)
Tx 'N(t) = N₀ · e^(kt)' 44 104 40 $ch
Tx 'k = ln 2 / 36 h' 44 160 34 $ch
Tx 'pH 7,2   T = 4 °C' 44 214 34 $ch
Tx 'ΔG = ΔH − TΔS' 44 268 38 $ch
Tx 'NO se detiene en frío' 44 336 34 $ch2
$g.DrawEllipse((Pc 190 226 190 110 3), 30, 326, 400, 62)
Tx 'día 1    12' 60 420 28 $ch; Tx 'día 3    196' 60 458 28 $ch; Tx 'día 9    3,1·10⁶' 60 496 28 $ch; Tx 'día 12   ?' 60 534 28 $ch2
$g.DrawLine($pen, 520, 420, 520, 90); $g.DrawLine($pen, 520, 420, 950, 420)
$pts = @()
for ($i = 0; $i -le 24; $i++) { $pts += New-Object Drawing.PointF (520 + $i * 17), (412 - 300 * [Math]::Exp(($i - 24) / 5.0) - 6 * $rng.NextDouble()) }
$g.DrawCurve((Pc 220 226 190 110 4), [Drawing.PointF[]]$pts)
Tx 'N' 480 84 32 $ch; Tx 't' 950 414 32 $ch
foreach ($c in @(@(600, 520), @(676, 520), @(714, 585))) {
	$h = @()
	for ($i = 0; $i -lt 6; $i++) { $a = [Math]::PI / 6 + $i * [Math]::PI / 3; $h += New-Object Drawing.PointF ($c[0] + 44 * [Math]::Cos($a)), ($c[1] + 44 * [Math]::Sin($a)) }
	$g.DrawPolygon($pen, [Drawing.PointF[]]$h)
}
$g.DrawLine($pen, 562, 498, 520, 474); Tx 'OH' 478 440 28 $ch; $g.DrawLine($pen, 752, 563, 800, 540); Tx 'NH₂' 800 512 28 $ch
Add-Dirt $g 60 1024 640 34 48 42 200
$b.Save("$d/pizarra_lab.png")

# --- Optotip
$b, $g = New-Canvas 512 768 @(222, 214, 190)
Add-Dirt $g 120 512 768 110 80 40 200
$k = Br 235 24 22 20; $y = 24
foreach ($r in @(@('E', 190), @('F P', 130), @('T O Z', 96), @('L P E D', 72), @('P E C F D', 54), @('E D F C Z P', 40), @('F E L O P Z D', 30), @('D E F P O T E C', 22))) {
	$g.DrawString($r[0], (New-Object Drawing.Font 'Courier New', $r[1], $bold, $px), $k, 256, $y, $sf)
	$y += [int]($r[1] * 0.98 + 16)
}
$g.FillRectangle((Br 200 150 30 24), 60, $y - 6, 392, 5)
$b.Save("$d/optotipo.png")

# --- Radiografies: dibuix nítid barrejat amb una còpia desenfocada
function Rx($name, $draw) {
	$s = New-Canvas 384 480 @(10, 16, 22); $script:b = $s[0]; $script:g = $s[1]
	& $draw
	$sm = New-Object Drawing.Bitmap $script:b, 96, 120
	$big = New-Object Drawing.Bitmap 384, 480
	$gg = [Drawing.Graphics]::FromImage($big); $gg.InterpolationMode = 'HighQualityBicubic'
	$gg.DrawImage($sm, -3, -3, 390, 486)
	$m = New-Object Drawing.Imaging.ColorMatrix; $m.Matrix33 = 0.62
	$ia = New-Object Drawing.Imaging.ImageAttributes; $ia.SetColorMatrix($m)
	$gg.DrawImage($script:b, (New-Object Drawing.Rectangle 0, 0, 384, 480), 0, 0, 384, 480, 'Pixel', $ia)
	$gg.DrawString('14-3-62   D', (New-Object Drawing.Font 'Courier New', 16, $bold, $px), (Br 220 230 240 240), 10, 456)
	$big.Save("$d/$name.png")
}
function Pn($a, $w) { $p = Pc $a 205 222 228 $w; $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p }
Rx 'rx_torax' {
	$g.FillEllipse((Br 90 130 150 160), 30, 40, 324, 460); $g.FillEllipse((Br 200 8 14 20), 70, 80, 110, 300); $g.FillEllipse((Br 200 8 14 20), 204, 80, 110, 300)
	$g.FillEllipse((Br 130 170 190 196), 160, 220, 120, 130)
	for ($i = 0; $i -lt 9; $i++) { $yy = 70 + $i * 36; $ww = [Math]::Min(150, 100 + $i * 8); $g.DrawArc((Pn 110 11), 192 - $ww, $yy, $ww, 70, 180, 165); $g.DrawArc((Pn 110 11), 192, $yy, $ww, 70, 195, 165) }
	for ($i = 0; $i -lt 17; $i++) { $g.FillRectangle((Br 170 210 224 228), 180, 20 + $i * 27, 24, 20) }
	$g.DrawLine((Pn 170 13), 180, 66, 60, 40); $g.DrawLine((Pn 170 13), 204, 66, 324, 40); $g.FillEllipse((Br 90 200 220 224), 226, 250, 60, 54)
}
Rx 'rx_craneo' {
	$g.FillEllipse((Br 120 150 170 176), 50, 40, 290, 270); $g.DrawEllipse((Pn 190 12), 50, 40, 290, 270); $g.FillEllipse((Br 150 170 190 196), 60, 200, 150, 190); $g.FillEllipse((Br 215 8 12 18), 80, 210, 70, 64)
	$g.FillPolygon((Br 200 8 12 18), [Drawing.Point[]]@((New-Object Drawing.Point 62, 300), (New-Object Drawing.Point 96, 286), (New-Object Drawing.Point 92, 326)))
	$g.DrawBezier((Pn 200 26), 230, 300, 240, 390, 180, 410, 84, 408)
	for ($i = 0; $i -lt 8; $i++) { $g.FillRectangle((Br 210 226 236 238), (78 + $i * 15), 346, 11, 20); $g.FillRectangle((Br 200 226 236 238), (80 + $i * 15), 370, 11, 20) }
	for ($i = 0; $i -lt 5; $i++) { $g.FillRectangle((Br 160 200 214 220), (226 + $i * 3), (330 + $i * 28), 46, 20) }
	$g.DrawArc((Pn 120 4), 180, 60, 130, 200, 250, 130)
}
Rx 'rx_mano' {
	$g.FillEllipse((Br 60 130 150 160), 110, 210, 180, 190); $n = 0
	foreach ($q in @(@(120, 300, 40, 190), @(158, 240, 130, 70), @(194, 232, 192, 40), @(228, 240, 250, 66), @(258, 262, 308, 130))) {
		$g.DrawLine((Pn 55 44), 192, 360, $q[0], $q[1]); $g.DrawLine((Pn 55 38), $q[0], $q[1], $q[2], $q[3])
		foreach ($s in @(@(0.05, 0.42), @(0.5, 0.72), @(0.80, 0.95))) {
			$x0 = $q[0] + ($q[2] - $q[0]) * $s[0]; $y0 = $q[1] + ($q[3] - $q[1]) * $s[0]; $x1 = $q[0] + ($q[2] - $q[0]) * $s[1]; $y1 = $q[1] + ($q[3] - $q[1]) * $s[1]
			$g.DrawLine((Pn 190 13), [float]$x0, [float]$y0, [float]$x1, [float]$y1); $g.FillEllipse((Br 200 215 228 232), [float]($x0 - 10), [float]($y0 - 9), 20, 18)
		}
		$g.DrawLine((Pn 180 14), (192 + ($n - 2) * 13), 364, $q[0], ($q[1] + 6)); $n++
	}
	for ($i = 0; $i -lt 7; $i++) { $g.FillEllipse((Br 170 205 220 226), (150 + ($i % 4) * 22), (362 + [Math]::Floor($i / 4) * 22), 24, 22) }
	$g.DrawLine((Pn 180 24), 176, 480, 176, 410); $g.DrawLine((Pn 180 19), 212, 480, 210, 410)
}

# --- Rètols
function Sign($name, $w, $h, $bg, $draw) {
	$s = New-Canvas $w $h $bg; $script:b = $s[0]; $script:g = $s[1]
	& $draw
	Add-Dirt $script:g 60 $w $h 60 40 20 90
	$script:b.Save("$d/$name.png")
}
Sign 'riesgo_biologico' 384 384 @(205, 160, 24) {
	$yl = Br 255 205 160 24; $k = Br 240 20 18 16; $cx = 192; $cy = 160
	$g.DrawRectangle((Pc 240 20 18 16 8), 8, 8, 368, 368)
	for ($i = 0; $i -lt 3; $i++) { $a = -[Math]::PI / 2 + $i * 2 * [Math]::PI / 3; $g.FillEllipse($k, [float]($cx + 46 * [Math]::Cos($a) - 56), [float]($cy + 46 * [Math]::Sin($a) - 56), 112, 112) }
	for ($i = 0; $i -lt 3; $i++) { $a = -[Math]::PI / 2 + $i * 2 * [Math]::PI / 3; $g.FillEllipse($yl, [float]($cx + 62 * [Math]::Cos($a) - 42), [float]($cy + 62 * [Math]::Sin($a) - 42), 84, 84) }
	$g.DrawEllipse((Pc 240 20 18 16 11), $cx - 46, $cy - 46, 92, 92); $g.FillEllipse($yl, $cx - 11, $cy - 11, 22, 22)
	$g.DrawString("RIESGO`nBIOLÓGICO", (New-Object Drawing.Font 'Arial Narrow', 44, $bold, $px), $k, 192, 272, $sf)
}
Sign 'ducha_emergencia' 384 256 @(22, 84, 52) {
	$w2 = Br 240 226 226 212
	$g.DrawRectangle((Pc 240 226 226 212 6), 10, 10, 364, 236)
	$g.DrawString("DUCHA DE`nEMERGENCIA", (New-Object Drawing.Font 'Arial Narrow', 50, $bold, $px), $w2, 192, 30, $sf)
	$g.DrawString('LAVAOJOS', (New-Object Drawing.Font 'Arial Narrow', 40, $bold, $px), $w2, 192, 178, $sf)
}
