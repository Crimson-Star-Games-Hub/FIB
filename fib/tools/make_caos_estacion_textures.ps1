# Dibuixa les textures de La Estación 2.0 (CC0, fetes pel projecte):
#   signs.png   2048x2048  comerços, rètols d'andana, horari i matrícules dels vagons
#   tank.png    2048x1024  pintura mural del dipòsit d'aigua
# Els rectangles que fa servir el joc són a scripts/caos_signs.gd.
# Ús: pwsh -NoProfile -File tools/make_caos_estacion_textures.ps1
. (Join-Path $PSScriptRoot 'caos_texture_helpers.ps1')
$out = Join-Path $PSScriptRoot '..\assets\materials\caos_estacion'
$rng = [Random]::new(1862)
$installed = [Drawing.FontFamily]::Families.Name
function Get-Font([string]$name) { $(if ($installed -contains $name) { $name } else { 'Arial' }) }

$bmp, $g = New-Canvas 2048 2048
$g.Clear((Get-Tone '#4a453d'))
# Text, lletra, estil, fons, color, sanefa. Els vuit primers són esmalt de la companyia.
$boards = @(
	@('TAQUILLAS', 'Gill Sans MT', 'Bold', '#1f3f6e', '#efe8d2', '#efe8d2'),
	@('SALA DE ESPERA', 'Gill Sans MT', 'Bold', '#1f3f6e', '#efe8d2', '#efe8d2'),
	@('FACTURACIÓN DE EQUIPAJES', 'Gill Sans MT Condensed', 'Bold', '#1f3f6e', '#efe8d2', '#efe8d2'),
	@('JEFE DE ESTACIÓN', 'Gill Sans MT', 'Bold', '#1f3f6e', '#efe8d2', '#efe8d2'),
	@('CONSIGNA', 'Gill Sans MT', 'Bold', '#1f3f6e', '#efe8d2', '#efe8d2'),
	@('CANTINA', 'Gill Sans MT', 'Bold', '#7a2a1c', '#f0e2b8', '#f0e2b8'),
	@('PAQUETERÍA EXPRÉS', 'Rockwell', 'Bold', '#e4dcc6', '#7a2a1c', '#7a2a1c'),
	@('Quiosco Levante', 'Brush Script MT', 'Italic', '#e6d8a8', '#234a34', '#234a34'),
	@('PENSIÓN EL VIAJERO', 'Century Schoolbook', 'Bold', '#e8e0cc', '#2b2620', ''),
	@('ULTRAMARINOS EL CARMEN', 'Rockwell Condensed', 'Bold', '#26462f', '#ecdca0', ''),
	@('Bar La Vía', 'Cooper Black', 'Regular', '#b03a22', '#f6ecd0', ''),
	@('LAVANDERÍA LA ESPUMA', 'Berlin Sans FB Demi', 'Bold', '#cfe0e2', '#1f5872', ''),
	@('CERRAJERÍA SOTO', 'Franklin Gothic Demi Cond', 'Regular', '#d8a62a', '#1c1a17', ''),
	@('MALETAS NAVARRO', 'Bodoni MT', 'Bold', '#4a2c1a', '#e8cf9a', ''),
	@('GUARDAMUEBLES LEVANTE', 'Impact', 'Regular', '#dcd6c4', '#9a2a1c', ''),
	@('ACADEMIA DE CONDUCTORES', 'Bahnschrift', 'Bold', '#2a3a5c', '#e8e4d6', '')
)
for ($i = 0; $i -lt 16; $i++) {
	$s = $boards[$i]; $x = 1024 * ($i % 2); $y = 160 * [Math]::Floor($i / 2)
	Add-Board $g $x $y 1024 160 $s[3]
	if ($s[5]) { $g.DrawRectangle([Drawing.Pen]::new((Get-Tone $s[5]), 7), $x + 20, $y + 18, 984, 124) }
	Add-Text $g $s[0] (Get-Font $s[1]) $s[2] $s[4] ($x + 76) ($y + 38) 872 84
	Add-Wear $g $x $y 1024 160 1.25
}
# Banderoles d'andana.
$blades = @(@('VÍA', '1', '#1f3f6e'), @('VÍA', '2', '#1f3f6e'), @('ESTANCO', '14', '#7a1c1c'), @('BAR', '', '#26462f'))
for ($i = 0; $i -lt 4; $i++) {
	$s = $blades[$i]; $x = 256 * $i
	Add-Board $g $x 1280 256 256 $s[2]
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#efe8d2'), 6), $x + 14, 1294, 228, 228)
	if ($s[1]) {
		Add-Text $g $s[0] (Get-Font 'Gill Sans MT') 'Bold' '#efe8d2' ($x + 48) 1312 160 48
		Add-Text $g $s[1] (Get-Font 'Gill Sans MT') 'Bold' '#efe8d2' ($x + 48) 1376 160 124
	} else { Add-Text $g $s[0] (Get-Font 'Cooper Black') 'Regular' '#f0e2b8' ($x + 40) 1350 176 116 }
	Add-Wear $g $x 1280 256 256 1.2
}
# Horari de plafons giratoris, aturat amb algunes lletres a mig girar.
Add-Board $g 1024 1280 1024 256 '#14130f'
Add-Text $g 'SALIDAS' (Get-Font 'Gill Sans MT') 'Bold' '#d9a53a' 1048 1290 220 34
Add-Text $g 'HORA    DESTINO                 VÍA' (Get-Font 'Consolas') 'Bold' '#a89c80' 1330 1294 680 24
$rows = @('08 15|CARTAGENA|1', '08 40|ALICANTE|2', '09 05|ALBACETE|1', '09 30|LORCA AGUILAS|3', '10 10|MADRID CH  |2', '  : 0|  LEN IA  | ')
for ($r = 0; $r -lt 6; $r++) {
	$y = 1334 + 32 * $r; $f = $rows[$r].Split('|')
	foreach ($col in @(@($f[0], 1052, 5), @($f[1], 1340, 14), @($f[2], 1940, 1))) {
		for ($k = 0; $k -lt $col[2]; $k++) {
			$px = $col[1] + 40 * $k
			$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#26241d')), $px, $y, 36, 28)
			if ($k -lt $col[0].Length -and $col[0][$k] -ne ' ') { Add-Text $g ([string]$col[0][$k]) (Get-Font 'Consolas') 'Bold' '#e6dcbc' ($px + 7) ($y + 4) 22 20 }
			$g.DrawLine([Drawing.Pen]::new((Get-Tone '#0b0a08'), 2), $px, $y + 14, $px + 36, $y + 14)
		}
	}
}
Add-Wear $g 1024 1280 1024 256 0.7
# Plaques de carrer i, a la segona fila, matrícules dels vagons (lletra sobre xapa pintada).
$plates = @('PLAZA DE|LA ESTACIÓN', 'CALLE DE|LA INDUSTRIA', 'CALLE DE LOS|FERROVIARIOS', 'TRAVESÍA|DEL MUELLE')
for ($i = 0; $i -lt 4; $i++) {
	$x = 512 * $i; $l = $plates[$i].Split('|')
	Add-Board $g $x 1536 512 160 '#dfe3e0'
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#1d4478'), 9), $x + 12, 1548, 488, 136)
	Add-Text $g $l[0] (Get-Font 'Gill Sans MT') 'Bold' '#1d4478' ($x + 90) 1566 332 34
	Add-Text $g $l[1] (Get-Font 'Gill Sans MT') 'Bold' '#1d4478' ($x + 40) 1610 432 52
	Add-Wear $g $x 1536 512 160 0.9
}
$cars = @(@('LEVANTE 1104', 'J  CARGA 24 T', '#5a2a1c'), @('LEVANTE 2217', 'VINO A GRANEL', '#8a8778'), @('LEVANTE 3051', 'BB  2ª CLASE', '#2c4434'), @('LEVANTE 4408', 'X  TARA 11 T', '#33312c'))
for ($i = 0; $i -lt 4; $i++) {
	$s = $cars[$i]; $x = 512 * $i
	Add-Board $g $x 1696 512 160 $s[2]
	Add-Text $g $s[0] (Get-Font 'Bahnschrift') 'Bold' '#e4dcc6' ($x + 40) 1716 432 62
	Add-Text $g $s[1] (Get-Font 'Bahnschrift') 'Regular' '#d0c6aa' ($x + 90) 1796 332 34
	$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone $s[2] 60)), $x, 1696, 512, 160)
}
$wide = @(
	@(0, 1856, 'MURCIA  DEL  CARMEN', '#e8e2cf', '#1f3f6e'), @(0, 1952, 'PROHIBIDO  CRUZAR  LAS  VÍAS', '#e8e2cf', '#8f1f16'),
	@(1024, 1856, 'FERROCARRILES  DE  LEVANTE', '#2c4434', '#e6d49a'), @(1024, 1952, 'CARTAGENA  ·  MURCIA  ·  ALBACETE', '#e8e2cf', '#2a2622')
)
foreach ($s in $wide) {
	Add-Board $g $s[0] $s[1] 1024 96 $s[3]
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone $s[4]), 6), $s[0] + 12, $s[1] + 10, 1000, 76)
	Add-Text $g $s[2] (Get-Font 'Gill Sans MT') 'Bold' $s[4] ($s[0] + 50) ($s[1] + 25) 924 46
	Add-Wear $g $s[0] $s[1] 1024 96 1.1
}
$bmp.Save((Join-Path $out 'signs.png')); $g.Dispose()

# --- Dipòsit: el riu, l'horta i la torre, en tintes planes molt descolorides --------------
$bmp, $g = New-Canvas 2048 1024
$g.Clear((Get-Tone '#c9b27e'))
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#dcc89a')), 0, 0, 2048, 560)
for ($k = 0; $k -lt 15; $k++) {
	$a = [Math]::PI * $k / 14
	$pts = @([Drawing.PointF]::new(1024, 560), [Drawing.PointF]::new(1024 - 1500 * [Math]::Cos($a - 0.055), 560 - 1500 * [Math]::Sin($a - 0.055)), [Drawing.PointF]::new(1024 - 1500 * [Math]::Cos($a + 0.055), 560 - 1500 * [Math]::Sin($a + 0.055)))
	$g.FillPolygon([Drawing.SolidBrush]::new((Get-Tone '#cf9a4c' 170)), [Drawing.PointF[]]$pts)
}
$g.FillEllipse([Drawing.SolidBrush]::new((Get-Tone '#b9502c')), 804, 300, 440, 520)
$g.FillEllipse([Drawing.SolidBrush]::new((Get-Tone '#cf7038')), 846, 350, 356, 420)
# Serra i torre de la catedral.
$hill = @(0, 560, 0, 470, 180, 400, 340, 450, 520, 350, 700, 460, 860, 430, 1240, 480, 1400, 390, 1560, 440, 1760, 340, 1920, 420, 2048, 380, 2048, 560)
$pts = for ($i = 0; $i -lt $hill.Count; $i += 2) { [Drawing.PointF]::new($hill[$i], $hill[$i + 1]) }
$g.FillPolygon([Drawing.SolidBrush]::new((Get-Tone '#8a5a44')), [Drawing.PointF[]]$pts)
foreach ($t in @(@(1590, 250, 110, 320), @(1602, 150, 86, 110), @(1618, 90, 54, 70), @(1634, 40, 22, 60))) { $g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#4c4a4e')), $t[0], $t[1], $t[2], $t[3]) }
# Aigua en franges ondulades.
for ($k = 0; $k -lt 9; $k++) {
	$y = 545 + 58 * $k
	$pts = @([Drawing.PointF]::new(-10, 1040)) + (0..34 | ForEach-Object { [Drawing.PointF]::new(-10 + 62 * $_, $y + 17 * [Math]::Sin(0.62 * $_ + 1.3 * $k)) }) + @([Drawing.PointF]::new(2110, 1040))
	$g.FillPolygon([Drawing.SolidBrush]::new((Get-Tone @('#2f6470', '#8fb4a8', '#3f7c84')[$k % 3])), [Drawing.PointF[]]$pts)
}
foreach ($s in @(@(210, 660, 128), @(360, 730, 104), @(1880, 690, 120))) {
	$g.FillEllipse([Drawing.SolidBrush]::new((Get-Tone '#9a4a18')), $s[0] - $s[2], $s[1] - $s[2] * 1.2, 2 * $s[2], 2.4 * $s[2])
	$g.FillEllipse([Drawing.SolidBrush]::new((Get-Tone '#d9822f')), $s[0] - $s[2] * 0.92, $s[1] - $s[2] * 1.12, 1.84 * $s[2], 2.24 * $s[2])
	Add-Leaf $g $s[0] ($s[1] - $s[2] * 1.1) (-35 - $rng.Next(40)) 150 40 '#3f6b34' '#a9c077'
}
Add-Text $g 'AGUA' (Get-Font 'Gill Sans MT') 'Bold' '#efe4c4' 560 640 928 250 '#1f4a54'
Add-Text $g 'DE  MURCIA' (Get-Font 'Gill Sans MT') 'Bold' '#efc65a' 640 908 768 76 '#1f4a54'
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#c4b68e' 74)), 0, 0, 2048, 1024)
for ($i = 0; $i -lt 260; $i++) {
	$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone @('#6b3a1c', '#2a2118', '#d8ccaa')[$rng.Next(3)] $rng.Next(10, 60))), $rng.Next(2048), $(if ($rng.Next(3)) { 0 } else { $rng.Next(700) }), $rng.Next(3, 22), $rng.Next(80, 760))
}
for ($i = 0; $i -lt 420; $i++) {
	$px = $rng.Next(2048); $py = $rng.Next(1024); $r = 3 + 26 * [Math]::Pow($rng.NextDouble(), 4)
	$pts = 0..7 | ForEach-Object { $a = 0.785 * $_; [Drawing.PointF]::new($px + $r * (0.5 + $rng.NextDouble()) * [Math]::Cos($a), $py + $r * (0.5 + $rng.NextDouble()) * [Math]::Sin($a)) }
	$g.FillPolygon([Drawing.SolidBrush]::new((Get-Tone @('#c2a878', '#7a4424', '#b49a6c')[$rng.Next(3)] $rng.Next(150, 245))), [Drawing.PointF[]]$pts)
}
$bmp.Save((Join-Path $out 'tank.png')); $g.Dispose()
