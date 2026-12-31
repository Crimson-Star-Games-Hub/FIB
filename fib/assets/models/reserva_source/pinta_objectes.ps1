# Pinta els dos atles dels objectes petits (paper i cares impreses): pwsh -File pinta_objectes.ps1
Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot '../../materials/reserva'
$rng = [Random]::new(7)
function C($r, $g, $b, $a = 255) { [Drawing.Color]::FromArgb($a, $r, $g, $b) }
function B($c) { [Drawing.SolidBrush]::new($c) }
$ink = C 38 32 28; $sepia = C 74 54 38; $red = C 138 30 24; $gold = C 176 128 40; $paper = C 206 186 146
$script:g = $null
function New-Atlas { $script:bmp = [Drawing.Bitmap]::new(1024, 1024, 'Format24bppRgb'); $script:g = [Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.Clear($paper) }
function Rect($x, $y, $w, $h, $c) { $g.FillRectangle((B $c), [float]$x, [float]$y, [float]$w, [float]$h) }
function Oval($x, $y, $w, $h, $c) { $g.FillEllipse((B $c), [float]$x, [float]$y, [float]$w, [float]$h) }
function Frame($x, $y, $w, $h, $c, $t = 1) { $g.DrawRectangle([Drawing.Pen]::new($c, $t), [float]$x, [float]$y, [float]$w, [float]$h) }
function Circ($x, $y, $r, $c, $t = 1) { $g.DrawEllipse([Drawing.Pen]::new($c, $t), [float]($x - $r), [float]($y - $r), [float](2 * $r), [float](2 * $r)) }
function Line($a, $b, $c, $d, $col, $t = 1) { $g.DrawLine([Drawing.Pen]::new($col, $t), [float]$a, [float]$b, [float]$c, [float]$d) }
function Poly($pts, $c) { $g.FillPolygon((B $c), [Drawing.PointF[]]@(for ($i = 0; $i -lt $pts.Count; $i += 2) { [Drawing.PointF]::new($pts[$i], $pts[$i + 1]) })) }
function Text($s, $x, $y, $px, $c, $font = 'Georgia', $style = 'Bold', $rot = 0) {
	$f = [Drawing.Font]::new($font, [float]$px, [Drawing.FontStyle]$style, [Drawing.GraphicsUnit]::Pixel)
	$sf = [Drawing.StringFormat]::new(); $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
	$st = $g.Save(); $g.TranslateTransform([float]$x, [float]$y); $g.RotateTransform([float]$rot)
	$g.DrawString($s, $f, (B $c), 0.0, 0.0, $sf); $g.Restore($st)
}
function Lines($x, $y, $w, $h, $step, $c, $t = 1.6) {
	for ($q = $y; $q -lt $y + $h; $q += $step) { $p = $x; while ($p -lt $x + $w - 3) { $l = [Math]::Min($rng.Next(5, 22), $x + $w - $p); Line $p $q ($p + $l) $q $c $t; $p += $l + 3 } }
}
function Age($x, $y, $w, $h, $n = 24) {
	$g.SetClip([Drawing.RectangleF]::new($x, $y, $w, $h))
	for ($i = 0; $i -lt $n; $i++) { $r = $rng.Next(8, 70); Oval ($x + $rng.Next(-20, $w)) ($y + $rng.Next(-20, $h)) $r ($r * 0.8) (C 92 62 30 $rng.Next(4, 15)) }
	for ($i = 0; $i -lt 7; $i++) { Frame ($x + $i) ($y + $i) ($w - 2 * $i) ($h - 2 * $i) (C 88 58 26 (44 - 6 * $i)) 1.6 }
	$g.ResetClip()
}
function Photo($x, $y, $w, $h, $kind) {
	Rect $x $y $w $h (C 214 200 168); $a = $x + 9; $b = $y + 9; $u = $w - 18; $v = $h - 18
	$g.SetClip([Drawing.RectangleF]::new($a, $b, $u, $v)); Rect $a $b $u $v (C 172 150 116)
	switch ($kind) {
		'platja' { Rect $a ($b + $v * .45) $u ($v * .3) (C 112 94 70); Rect $a ($b + $v * .7) $u $v (C 190 168 128); Poly @(($a + 10), ($b + $v * .46), ($a + 60), ($b + 14), ($a + 118), ($b + $v * .46)) (C 128 106 80)
			foreach ($k in 0..2) { $q = $a + 92 + 24 * $k; Rect $q ($b + $v * .52) 11 34 $sepia; Oval ($q + 0) ($b + $v * .40) 11 14 (C 120 92 66) } }
		'casa' { Rect ($a + 30) ($b + 34) 116 80 (C 208 188 150); Poly @(($a + 20), ($b + 36), ($a + 88), ($b + 8), ($a + 156), ($b + 36)) (C 94 70 50); foreach ($k in 44, 84, 118) { Rect ($a + $k) ($b + 58) 18 30 $sepia }; Oval ($a + 142) ($b + 26) 50 70 (C 92 76 54); Rect $a ($b + 108) $u 40 (C 142 118 86) }
		'grup' { Rect $a $b $u $v (C 112 92 68); Rect $a ($b + 92) $u 60 (C 88 70 50)
			$skin = C 228 204 168; $hair = C 44 32 24; $coats = @((C 52 40 32), (C 150 126 96), (C 66 52 40), (C 168 144 112), (C 46 36 30))
			foreach ($k in 0..4) {
				$m = $a + 23 + 40 * $k; $t = $b + @(16, 28, 12, 30, 18)[$k]; $dona = $k % 2
				if ($dona) { Oval ($m - 13) ($t - 3) 26 36 $hair }
				Oval ($m - 19) ($t + 32) 38 130 $coats[$k]; Rect ($m - 4.5) ($t + 22) 9 15 (C 204 178 142)
				if (-not $dona) { Poly @(($m - 7), ($t + 33), ($m + 7), ($t + 33), $m, ($t + 52)) (C 222 206 176); Line $m ($t + 36) $m ($t + 50) $hair 2.4 }
				Oval ($m - 9.5) $t 19 27 $skin
				$g.FillPie((B $hair), [float]($m - 10.5), [float]($t - 4), [float]21, [float]21, [float]180, [float]180)
				foreach ($e in -5.5, 2) { Rect ($m + $e) ($t + 12) 3.5 2.2 $hair }; Rect ($m - 2.5) ($t + 20) 5 1.6 (C 134 84 64)
			} }
		default { Oval ($a - 6) ($b + $v * .62) ($u + 12) ($v * .8) (C 58 44 34); Oval ($a + $u * .27) ($b + $v * .2) ($u * .46) ($v * .46) (C 196 166 128); Oval ($a + $u * .23) ($b + $v * .13) ($u * .54) ($v * .24) (C 50 36 28)
			if ($kind -eq 'dona') { Oval ($a + $u * .18) ($b + $v * .2) ($u * .16) ($v * .4) (C 50 36 28); Oval ($a + $u * .66) ($b + $v * .2) ($u * .16) ($v * .4) (C 50 36 28) } else { Poly @(($a + $u * .4), ($b + $v * .66), ($a + $u * .6), ($b + $v * .66), ($a + $u * .5), ($b + $v * .92)) (C 206 188 156) }
			foreach ($k in .38, .56) { Rect ($a + $u * $k) ($b + $v * .40) 5 3 $sepia }; Rect ($a + $u * .44) ($b + $v * .56) 10 2 (C 126 76 58) }
	}
	$g.ResetClip(); Age $x $y $w $h 8
}
# --- Atles de paper ---
New-Atlas
Rect 0 0 400 560 (C 196 180 146)
Text 'EL ECO DE LEVANTE' 200 32 34 $ink; Line 12 54 388 54 $ink 2; Text 'DIARIO DE LA MAÑANA  ·  MURCIA  ·  15 CÉNTIMOS' 200 64 11 $ink 'Georgia' 'Regular'; Line 12 74 388 74 $ink 1
Text 'CIERRAN EL PUERTO' 200 98 33 $ink; Text 'Las familias esperan noticias del último barco' 200 126 14 $ink 'Georgia' 'Italic'
Photo 134 144 254 172 'platja'
foreach ($k in @(12, 144, 412), @(140, 326, 230), @(266, 326, 230)) { Lines $k[0] ($k[1] + 6) 114 $k[2] 7 (C 60 52 44 190) }
Rect 140 470 248 82 (C 178 160 124); Frame 140 470 248 82 $ink 2; Text 'JABÓN LA PALMERA' 264 494 20 $ink; Text 'blanquea y perfuma' 264 520 13 $ink 'Georgia' 'Italic'
Line 0 280 400 280 (C 90 66 40 80) 3; Age 0 0 400 560 40
Rect 400 0 624 440 (C 198 190 150); $g.SetClip([Drawing.RectangleF]::new(400, 0, 624, 440))
$coast = @(400, 372, 470, 350, 520, 366, 590, 332, 640, 344, 690, 300, 748, 318, 800, 280, 850, 296, 900, 240, 960, 226, 1024, 170)
Poly ($coast + @(1024, 440, 400, 440)) (C 128 154 152)
foreach ($k in 0..5) { foreach ($m in 0..1) { $cx = 500 + 330 * $m; $cy = 120 + 70 * $m; $r = 18 + 17 * $k; $g.DrawEllipse([Drawing.Pen]::new((C 142 104 62 130), 1.2), [float]($cx - $r * 1.5), [float]($cy - $r), [float]($r * 2.9), [float]($r * 1.9)) } }
$roads = @(@(400, 220, 480, 236, 560, 210, 650, 250, 760, 214, 880, 190, 1024, 96), @(560, 0, 574, 90, 560, 210, 600, 330), @(760, 214, 780, 100, 850, 0), @(650, 250, 690, 300))
foreach ($r in $roads) { $p = [Drawing.PointF[]]@(for ($i = 0; $i -lt $r.Count; $i += 2) { [Drawing.PointF]::new($r[$i], $r[$i + 1]) }); $g.DrawCurve([Drawing.Pen]::new($ink, 5), $p); $g.DrawCurve([Drawing.Pen]::new((C 186 70 44), 3), $p) }
foreach ($k in @(560, 210, 'El Raso'), @(760, 214, 'Los Llanos'), @(690, 300, 'Puerto Viejo'), @(574, 90, 'La Sierra'), @(880, 190, 'Torre Alta')) { Oval ($k[0] - 6) ($k[1] - 6) 12 12 $ink; Oval ($k[0] - 3) ($k[1] - 3) 6 6 $paper; Text $k[2] ($k[0] + 8) ($k[1] - 17) 15 $ink 'Georgia' 'Italic' }
Text 'M A R   M E D I T E R R Á N E O' 830 380 17 (C 42 74 80) 'Georgia' 'Italic' -14; Circ 560 210 19 $red 3; Line 540 262 574 296 $red 3; Line 574 262 540 296 $red 3
foreach ($k in 1..3) { Line (400 + 156 * $k) 0 (400 + 156 * $k) 440 (C 96 76 44 76) 3 }; Line 400 220 1024 220 (C 96 76 44 76) 3
$g.ResetClip(); Rect 408 8 164 40 (C 208 198 160); Frame 408 8 164 40 $ink 1.5; Text 'MAPA DE CARRETERAS' 490 28 13 $ink; Age 400 0 624 440 40
Rect 400 440 420 290 (C 210 194 158)
Text 'CAPÍTULO VII' 505 470 17 $ink; Text 'De la huerta y el agua' 505 490 13 $ink 'Georgia' 'Italic'; Lines 424 508 164 196 9 (C 56 46 38 200); Lines 632 466 164 96 9 (C 56 46 38 200)
Frame 644 576 140 96 $sepia 1.5; Oval 662 592 60 60 (C 150 122 84); Line 714 666 714 584 $sepia 3; foreach ($k in 0..5) { Line 714 (590 + 9 * $k) (738 + 3 * $k) (580 + 9 * $k) $sepia 2 }; Lines 632 686 164 20 9 (C 56 46 38 200)
for ($i = 0; $i -lt 26; $i++) { Rect (597 + $i) 440 1 290 (C 70 46 24 ([int](74 - 5.6 * [Math]::Abs($i - 13)))) }; Age 400 440 420 290 24
Rect 820 440 204 290 (C 216 202 168); Text 'Querida Amparo:' 916 470 17 (C 34 44 84) 'Segoe Script' 'Regular'
for ($q = 498; $q -lt 672; $q += 17) { $pts = [Drawing.PointF[]]@(for ($p = 838; $p -lt (1000 - $rng.Next(0, 34)); $p += 4) { [Drawing.PointF]::new($p, $q + $rng.Next(-4, 5)) }); $g.DrawCurve([Drawing.Pen]::new((C 34 44 84 220), 1.3), $pts) }
Text 'Tuyo, Ginés' 950 700 17 (C 34 44 84) 'Segoe Script' 'Regular' -5; Age 820 440 204 290 14
Photo 400 730 200 145 'casa'; Photo 600 730 200 145 'platja'; Photo 800 730 224 145 'grup'; Photo 400 875 110 149 'home'; Photo 510 875 110 149 'dona'
foreach ($k in @(560, (C 122 140 108), (C 46 74 48), '100'), @(690, (C 166 128 104), (C 104 50 38), '500')) { $y = $k[0]; Rect 0 $y 300 130 $k[1]; Frame 7 ($y + 7) 286 116 $k[2] 4; Frame 14 ($y + 14) 272 102 $k[2] 1
	foreach ($r in 0..7) { Circ 232 ($y + 65) (12 + 5 * $r) $k[2] 1; Circ 74 ($y + 65) (8 + 4 * $r) $k[2] 1 }; Oval 206 ($y + 34) 52 62 $paper; Oval 218 ($y + 42) 28 34 $k[2]; Oval 208 ($y + 72) 48 24 $k[2]
	Text $k[3] 74 ($y + 65) 40 $k[2]; Text 'BANCO DE LEVANTE' 142 ($y + 28) 14 $k[2]; Text 'PESETAS' 146 ($y + 102) 15 $k[2]; Age 0 $y 300 130 12 }
Rect 0 820 260 165 (C 200 176 132); Rect 206 830 44 54 (C 152 60 46); Rect 211 835 34 44 (C 204 176 140); Oval 219 842 18 26 (C 152 60 46); foreach ($k in 14, 20, 26) { Circ 192 862 $k (C 40 36 40 150) 2 }
Text 'Srta. Amparo Ruiz' 104 906 18 (C 34 44 84) 'Segoe Script' 'Regular'; Text 'Calle Mayor, 12 · El Raso' 112 934 14 (C 34 44 84) 'Segoe Script' 'Regular'; Age 0 820 260 165 12
Rect 300 560 100 260 (C 184 150 96); Frame 306 566 88 248 $ink 2; Text 'BILLETE DE TREN' 336 690 20 $ink 'Arial' 'Bold' 90; Text '3.ª clase · 0471' 368 690 15 $ink 'Arial' 'Regular' 90; Age 300 560 100 260 8
Rect 620 875 404 149 (C 190 168 122); Rect 632 887 210 125 (C 126 148 146); Rect 632 962 210 50 (C 186 156 104); Poly @(652, 964, 716, 906, 790, 964) (C 112 96 72); Rect 756 920 18 46 (C 208 196 164); Text 'Recuerdo del mar' 737 992 18 $red 'Georgia' 'Italic'; Line 856 890 856 1010 $ink 1.4; Lines 872 942 134 60 17 (C 34 44 84) 1.4; Rect 978 887 34 42 (C 66 92 74); Age 620 875 404 149 14
$bmp.Save((Join-Path $out 'objectes_paper.png'))
# --- Atles de cares ---
New-Atlas
function Dial($cx, $cy, $r, $roman) {
	Rect ($cx - 128) ($cy - 128) 256 256 (C 206 196 166); $names = if ($roman) { 'XII I II III IV V VI VII VIII IX X XI' -split ' ' } else { 12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }
	foreach ($i in 0..59) { $a = $i * [Math]::PI / 30; $l = if ($i % 5) { 6 } else { 12 }; Line ($cx + [Math]::Sin($a) * $r) ($cy - [Math]::Cos($a) * $r) ($cx + [Math]::Sin($a) * ($r - $l)) ($cy - [Math]::Cos($a) * ($r - $l)) $ink $(if ($i % 5) { 1.5 } else { 4 }) }
	foreach ($i in 0..11) { $a = $i * [Math]::PI / 6; Text "$($names[$i])" ($cx + [Math]::Sin($a) * ($r - 30)) ($cy - [Math]::Cos($a) * ($r - 30)) $(if ($roman) { 21 } else { 30 }) $ink 'Georgia' 'Bold' $(if ($roman) { $i * 30 } else { 0 }) }
	Circ $cx $cy ($r + 3) $ink 1.5; Age ($cx - 128) ($cy - 128) 256 256 14
}
Dial 128 128 114 $false; Dial 384 128 114 $true; Text 'LEVANTE' 128 92 13 $ink 'Georgia' 'Italic'
Rect 512 0 256 256 (C 210 200 170); Circ 640 128 114 $ink 2; Circ 640 128 92 $ink 1
foreach ($i in 0..71) { $a = $i * [Math]::PI / 36; Line (640 + [Math]::Sin($a) * 114) (128 - [Math]::Cos($a) * 114) (640 + [Math]::Sin($a) * 104) (128 - [Math]::Cos($a) * 104) $ink 1.6 }
foreach ($k in 0..7) { $a = $k * [Math]::PI / 4; $l = if ($k % 2) { 46 } else { 72 }; foreach ($s in -1, 1) { $b = $a + $s * 0.36; Poly @(640, 128, (640 + [Math]::Sin($a) * $l), (128 - [Math]::Cos($a) * $l), (640 + [Math]::Sin($b) * 19), (128 - [Math]::Cos($b) * 19)) $(if ($s -gt 0) { $ink } else { C 150 128 92 }) } }
foreach ($k in @('N', 640, 46), @('E', 722, 128), @('S', 640, 210), @('O', 558, 128)) { Text $k[0] $k[1] $k[2] 24 $(if ($k[0] -eq 'N') { $red } else { $ink }) }
foreach ($i in 0..7) { foreach ($j in 0..7) { Rect (768 + 32 * $i) (32 * $j) 32 32 $(if (($i + $j) % 2) { C 58 34 22 } else { C 190 156 104 }) } }; Age 768 0 256 256 20
Rect 0 256 512 96 (C 196 176 120); foreach ($i in 0..46) { Line (26 + 10 * $i) 296 (26 + 10 * $i) $(if ($i % 5) { 306 } else { 316 }) $ink 2 }; Line 20 296 492 296 $ink 2; foreach ($i in 0..8) { Text "$(54 + 12 * $i)" (30 + 56 * $i) 278 20 $ink 'Arial' }; Text 'ONDA MEDIA     kHz x 10' 256 334 18 $red 'Arial'
Rect 512 256 256 160 (C 212 204 178); $g.DrawArc([Drawing.Pen]::new($ink, 3), 540, 288, 200, 200, 205, 130); $g.DrawArc([Drawing.Pen]::new($red, 9), 548, 296, 184, 184, 295, 40)
foreach ($i in 0..10) { $a = (205 + 13 * $i) * [Math]::PI / 180; Line (640 + 100 * [Math]::Cos($a)) (388 + 100 * [Math]::Sin($a)) (640 + 114 * [Math]::Cos($a)) (388 + 114 * [Math]::Sin($a)) $ink 3 }; Text 'mR/h' 640 372 22 $ink 'Arial'; Line 640 408 572 318 $ink 3
Rect 780 256 160 160 (C 210 202 176); $g.DrawArc([Drawing.Pen]::new((C 40 110 50), 10), 804, 280, 112, 112, 230, 110); $g.DrawArc([Drawing.Pen]::new($red, 10), 804, 280, 112, 112, 160, 70); Line 860 336 900 300 $ink 5; Oval 851 327 18 18 $ink; Text 'bar' 860 378 22 $ink 'Arial'
Rect 0 352 512 32 (C 214 180 52); foreach ($i in 0..63) { Line (4 + 8 * $i) 352 (4 + 8 * $i) $(if ($i % 8) { 364 } else { 380 }) $ink 2; if ($i % 8 -eq 0) { Text "$($i / 8 + 1)" (18 + 8 * $i) 373 15 $red 'Arial' } }
function Pip($s, $x, $y, $k) { switch ($s) {
	0 { Oval ($x - 13 * $k) ($y - 13 * $k) (26 * $k) (26 * $k) $gold; Circ $x $y (12 * $k) $red 2; Circ $x $y (5 * $k) $red 2 }
	1 { Oval ($x - 11 * $k) ($y - 16 * $k) (22 * $k) (22 * $k) $red; Rect ($x - 12 * $k) ($y - 17 * $k) (24 * $k) (9 * $k) $gold; Rect ($x - 2 * $k) $y (4 * $k) (12 * $k) $gold; Rect ($x - 9 * $k) ($y + 11 * $k) (18 * $k) (4 * $k) $gold }
	2 { Line $x ($y - 18 * $k) $x ($y + 9 * $k) (C 66 98 134) (5 * $k); Line ($x - 8 * $k) ($y + 8 * $k) ($x + 8 * $k) ($y + 8 * $k) $gold 4; Line $x ($y + 9 * $k) $x ($y + 17 * $k) $red 4 }
	3 { Line ($x - 5 * $k) ($y + 17 * $k) ($x + 5 * $k) ($y - 16 * $k) (C 60 104 48) (9 * $k); Oval ($x - 9 * $k) ($y - 2 * $k) (6 * $k) (6 * $k) $red } } }
$lay = @{ 1 = @(, @(48, 70)); 2 = @(@(48, 42), @(48, 98)); 3 = @(@(48, 32), @(48, 70), @(48, 108)); 4 = @(@(30, 42), @(66, 42), @(30, 98), @(66, 98)); 5 = @(@(30, 36), @(66, 36), @(48, 70), @(30, 104), @(66, 104)); 6 = @(@(30, 32), @(66, 32), @(30, 70), @(66, 70), @(30, 108), @(66, 108)) }
$i = 0
foreach ($k in @(1, 0), @(5, 1), @(3, 2), @(4, 3), @(6, 0), @(2, 1), @(5, 2)) { $x = 96 * $i; Rect $x 420 96 140 (C 220 210 182); Frame ($x + 6) 426 84 128 (C 52 60 96) 1.6; foreach ($p in $lay[$k[0]]) { Pip $k[1] ($x + $p[0]) (420 + $p[1]) $(if ($k[0] -eq 1) { 2.0 } else { 0.86 }) }; Text "$($k[0])" ($x + 14) 438 15 $ink; Text "$($k[0])" ($x + 82) 543 15 $ink 'Georgia' 'Bold' 180; Age $x 420 96 140 5; $i++ }
Rect 672 420 96 140 (C 214 202 172); Rect 679 427 82 126 (C 116 30 28); foreach ($a in 0..9) { Line (679 + 9 * $a) 427 (679) (427 + 9 * $a * 1.5) (C 208 178 122) 1.4; Line (761 - 9 * $a) 553 761 (553 - 9 * $a * 1.5) (C 208 178 122) 1.4 }; Oval 700 466 40 48 (C 208 178 122); Oval 706 472 28 36 (C 116 30 28)
Rect 0 570 130 200 (C 190 164 108); Rect 0 570 130 44 (C 112 32 26); Rect 0 728 130 42 (C 112 32 26); Text 'LA ALMENARA' 65 594 16 (C 222 196 134); Poly @(44, 712, 52, 640, 78, 640, 86, 712) $sepia; Rect 48 630 34 12 $sepia; Oval 54 616 22 16 (C 186 78 36); Text 'TABACO NEGRO' 65 749 13 (C 222 196 134); Age 0 570 130 200 8
Rect 140 570 300 150 (C 196 168 92); Frame 147 577 286 136 $ink 3; Text 'MUNICIÓN' 290 610 44 $ink 'Arial Black'; Text 'CAL. 7 mm · 250 CARTUCHOS' 290 652 17 $ink 'Arial'; Text 'LOTE 38-114' 290 684 19 $red 'Arial'; Age 140 570 300 150 14
Rect 440 570 200 200 (C 214 208 190); Rect 518 592 44 126 $red; Rect 477 633 126 44 $red; Text 'BOTIQUÍN' 540 746 27 $red 'Arial Black'; Age 440 570 200 200 12
Rect 640 570 128 128 (C 46 88 92); Poly @(640, 660, 704, 600, 768, 660, 768, 698, 640, 698) (C 196 122 52); Text 'HOTEL' 704 592 21 (C 222 206 160); Text 'PALMERAS' 704 678 20 (C 222 206 160)
Rect 768 570 128 128 (C 170 52 38); Oval 780 582 104 104 (C 214 194 144); Text 'CARTAGENA' 832 634 15 $red; Line 802 652 862 652 $red 3; Text 'ESPAÑA' 832 668 12 $red
Rect 896 570 128 128 (C 204 178 116); Frame 902 576 116 116 (C 40 60 92) 4; Text 'FRÁGIL' 960 618 26 (C 40 60 92) 'Arial Black'; Text 'VAGÓN 4' 960 656 19 (C 40 60 92) 'Arial'; Age 640 570 384 128 16
$dom = @(@(6, 5), @(3, 3), @(1, 4), @(5, 2), @(6, 6), @(0, 1), @(2, 4), @(5, 5)); $spots = @{ 0 = @(); 1 = @(4); 2 = @(0, 8); 3 = @(0, 4, 8); 4 = @(0, 2, 6, 8); 5 = @(0, 2, 4, 6, 8); 6 = @(0, 2, 3, 5, 6, 8) }
foreach ($i in 0..7) { $x = 64 * $i; Rect $x 780 64 128 (C 212 200 168); Line ($x + 8) 844 ($x + 56) 844 $ink 3; foreach ($h in 0, 1) { foreach ($s in $spots[$dom[$i][$h]]) { Oval ($x + 10 + 17 * ($s % 3)) (787 + 64 * $h + 17 * [Math]::Floor($s / 3)) 11 11 $ink } } }
Rect 0 920 160 104 (C 206 190 150); Frame 6 926 148 92 $gold 3; Text 'Agua de' 80 950 22 $sepia 'Georgia' 'Italic'; Text 'AZAHAR' 80 980 26 $sepia; Text 'Murcia' 80 1004 13 $sepia 'Georgia' 'Italic'
Rect 160 920 200 104 (C 212 206 188); Text 'EXTINTOR' 260 940 24 $red 'Arial Black'; Text '1. Tire del pasador' 260 966 14 $ink 'Arial'; Text '2. Apunte a la base' 260 984 14 $ink 'Arial'; Text '3. Apriete la palanca' 260 1002 14 $ink 'Arial'
Rect 360 920 200 104 (C 196 160 60); Text 'GASOLINA' 460 958 32 $ink 'Arial Black'; Text '20 LITROS' 460 996 20 $red 'Arial'
Rect 560 920 200 104 (C 44 66 58); Text 'ACEITE' 660 952 34 (C 216 188 116) 'Arial Black'; Text 'LUBRICANTE' 660 980 18 (C 216 188 116) 'Arial'; Text 'SAE 30' 660 1004 17 (C 216 188 116) 'Arial'
Rect 760 920 200 104 (C 208 194 156); Rect 760 920 200 30 (C 40 92 70); Text 'ESMALTE' 860 936 23 $paper 'Arial Black'; Text 'VERDE BOTELLA' 860 972 18 $ink 'Arial'; Text '750 ml' 860 1000 18 $ink 'Arial'; Age 0 920 960 104 24
$bmp.Save((Join-Path $out 'objectes_cares.png'))
