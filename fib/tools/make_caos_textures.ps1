# Dibuixa els dos atles d'El Ensanche 2.0 (CC0, fets pel projecte):
#   signs.png   2048x2048  rètols de botiga, banderoles, plaques de carrer i tramvia
#   plants.png  1024x1024  fulla de palmera, taronger i buguenvíl·lea, amb alfa
# Els rectangles que fa servir el joc són a scripts/caos_signs.gd i scripts/caos_plants.gd.
# Ús: pwsh -NoProfile -File tools/make_caos_textures.ps1
$out = Join-Path $PSScriptRoot '..\assets\materials\caos_ensanche'
$rng = [Random]::new(1907)

. (Join-Path $PSScriptRoot 'caos_texture_helpers.ps1')

$bmp, $g = New-Canvas 2048 2048
$g.Clear((Get-Tone '#4a453d'))
# text, subtítol, lletra, estil, fons, color, ombra
$shops = @(
	@('Bar El Limonar', '', 'Brush Script MT', 'Italic', '#1f4d33', '#f2e6b8', '#0d2417'),
	@('FARMACIA', '', 'Gill Sans MT', 'Bold', '#e9e6da', '#1c7a43', ''),
	@('Mercería Paquita', '', 'Cooper Black', 'Regular', '#7a2f45', '#f4dfc9', '#3d1420'),
	@('ELECTRODOMÉSTICOS SEGURA', '', 'Bahnschrift', 'Bold', '#123a63', '#f0c23a', ''),
	@('ZAPATERÍA BELMONTE', '', 'Rockwell', 'Bold', '#5a3a1f', '#ecd9b0', ''),
	@('Cafetería Trafalgar', '', 'Harlow Solid Italic', 'Italic', '#7d1f17', '#f6e3b4', '#350b07'),
	@('ULTRAMARINOS EL HUERTANO', '', 'Rockwell Condensed', 'Bold', '#c98a1e', '#3a1d0c', ''),
	@('Peluquería Loli', '', 'Magneto', 'Bold', '#d8a7b0', '#5c1c33', ''),
	@('AUTOESCUELA VEGA', '', 'Arial Black', 'Regular', '#e6e2d6', '#a81f1a', ''),
	@('Ferretería Sureste', '', 'Franklin Gothic Heavy', 'Regular', '#e0a321', '#1d1d1b', ''),
	@('RECREATIVOS JÚPITER', '', 'Bauhaus 93', 'Regular', '#2b1b4f', '#ff9a3c', '#0f0820'),
	@('MUEBLES LA HUERTA', '', 'Bernard MT Condensed', 'Regular', '#38512a', '#efe6cd', ''),
	@('ÓPTICA LEVANTE', '', 'Century Gothic', 'Bold', '#0f5c69', '#eef0e6', ''),
	@('PENSIÓN CARMEN', '', 'Bodoni MT Black', 'Regular', '#e4d7bb', '#6e1a1a', ''),
	@('Panadería San Blas', '', 'Berlin Sans FB Demi', 'Bold', '#b0552b', '#f7ead0', '#4b200d'),
	@('CAJA DE AHORROS DE LA VEGA', '', 'Swis721 BlkEx BT', 'Regular', '#20402f', '#e7e2d2', '')
)
for ($i = 0; $i -lt 16; $i++) {
	$s = $shops[$i]; $x = 1024 * ($i % 2); $y = 160 * [Math]::Floor($i / 2)
	Add-Board $g $x $y 1024 160 $s[4]
	Add-Text $g $s[0] $s[2] $s[3] $s[5] ($x + 70) ($y + 32) 884 96 $s[6]
	Add-Wear $g $x $y 1024 160
}
# Banderoles quadrades.
$blades = @(
	@('BAR', 'Cooper Black', '#a81f1a', '#f5e9c8'), @('+', 'Arial Black', '#e9e6da', '#1c7a43'),
	@('HOTEL', 'Broadway', '#14213a', '#e9b949'), @('CAFÉ', 'Cooper Black', '#4a2a17', '#f0d9a8'),
	@('P', 'Arial Black', '#1b4a9c', '#f2f2ee'), @('PAN', 'Berlin Sans FB Demi', '#e0a321', '#4b200d'),
	@('FOTO', 'Bahnschrift', '#e4d7bb', '#a81f1a'), @('24 H', 'Arial Black', '#1f4d33', '#f2e6b8')
)
for ($i = 0; $i -lt 8; $i++) {
	$s = $blades[$i]; $x = 256 * $i
	Add-Board $g $x 1280 256 256 $s[2]
	Add-Text $g $s[0] $s[1] 'Regular' $s[3] ($x + 34) 1318 188 180
	Add-Wear $g $x 1280 256 256
}
# Plaques de carrer de ceràmica blanca i blava.
$plates = @('AVENIDA DE LA|RECONSTRUCCIÓN', 'PLAZA DE LA|RECONSTRUCCIÓN', 'PASEO DE LOS|NARANJOS', 'CALLE DEL|INGENIERO', 'CALLE DE LA|ACEQUIA', 'CALLE DE LA|ESTACIÓN', 'CALLE DEL|AZAHAR')
for ($i = 0; $i -lt 7; $i++) {
	$x = 512 * ($i % 4); $y = 1536 + 160 * [Math]::Floor($i / 4)
	Add-Board $g $x $y 512 160 '#e6e4d8'
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#1c3f7d'), 8), $x + 14, $y + 14, 484, 132)
	$l = $plates[$i].Split('|')
	Add-Text $g $l[0] 'Georgia' 'Bold' '#1c3f7d' ($x + 60) ($y + 30) 392 38
	Add-Text $g $l[1] 'Georgia' 'Bold' '#1c3f7d' ($x + 40) ($y + 78) 432 48
	Add-Wear $g $x $y 512 160 0.45
}
# El casino, al lloc de l'última placa.
Add-Board $g 1536 1696 512 160 '#100f10'
$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#d9a441'), 5), 1552, 1712, 480, 128)
Add-Text $g 'CASINO' 'Broadway' 'Regular' '#d9a441' 1596 1734 392 84
Add-Wear $g 1536 1696 512 160 0.7
# Tramvia i La Colonia.
Add-Board $g 0 1856 1024 96 '#15130f'
Add-Text $g '1  PLAZA CIRCULAR' 'OCR A Extended' 'Bold' '#d98a2b' 60 1876 904 56
Add-Board $g 0 1952 1024 96 '#e6dfc8'
Add-Text $g 'TRANVÍA  DE  LEVANTE' 'Gill Sans MT' 'Bold' '#1f4d33' 120 1974 784 52
Add-Wear $g 0 1952 1024 96 0.8
Add-Board $g 1024 1856 1024 96 '#100f10'
Add-Text $g 'LA  COLONIA' 'Broadway' 'Regular' '#d9a441' 1200 1874 672 60
Add-Board $g 1024 1952 1024 96 '#100f10'
Add-Text $g 'EDIFICIO  AZAHAR' 'Broadway' 'Regular' '#d9a441' 1160 1970 752 60
$bmp.Save((Join-Path $out 'signs.png')); $g.Dispose()

# --- Plantes ------------------------------------------------------------------
$bmp, $g = New-Canvas 1024 1024
# Fons transparent del color de la fulla: els mipmaps no fan halo negre.
$g.CompositingMode = 'SourceCopy'
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#4d5a2c' 0)), 0, 0, 1024, 512)
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#35481f' 0)), 0, 512, 512, 512)
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#a02a63' 0)), 512, 512, 512, 512)
$g.CompositingMode = 'SourceOver'
# Palma: raquis d'esquerra a dreta amb folíols estrets.
$g.SetClip([Drawing.Rectangle]::new(0, 0, 1024, 512))
for ($i = 0; $i -lt 104; $i++) {
	$t = $i / 104.0
	$x = 40 + 930 * $t
	$len = 232 * [Math]::Pow([Math]::Sin([Math]::PI * [Math]::Min(1.0, 0.12 + $t * 0.86)), 0.6)
	foreach ($side in -1, 1) {
		$a = $side * (68 - 40 * $t + $rng.Next(-7, 8))
		$tone = if ($rng.NextDouble() -lt 0.12) { '#8a7a3c' } else { '#5c6e35' }
		Add-Leaf $g $x 256 $a ($len * (0.86 + 0.2 * $rng.NextDouble())) 7.5 $tone '#8f9458'
	}
}
$g.FillPolygon([Drawing.SolidBrush]::new((Get-Tone '#8c8446')), [Drawing.PointF[]]@([Drawing.PointF]::new(0, 247), [Drawing.PointF]::new(1000, 255), [Drawing.PointF]::new(1000, 257), [Drawing.PointF]::new(0, 265)))
$g.ResetClip()
# Branca de taronger: fulles ovalades fosques i lluents.
$g.SetClip([Drawing.Rectangle]::new(0, 512, 512, 512))
for ($i = 0; $i -lt 150; $i++) {
	$r = 168 * [Math]::Sqrt($rng.NextDouble()); $a = $rng.NextDouble() * 6.283
	$tone = @('#3c5524', '#4c6a2c', '#324a20', '#5f7a35')[$rng.Next(4)]
	Add-Leaf $g (256 + $r * [Math]::Cos($a)) (768 + $r * [Math]::Sin($a)) ($a * 57.3 + $rng.Next(-70, 70)) $rng.Next(58, 86) $rng.Next(15, 22) $tone '#8a9a58'
}
$g.ResetClip()
# Buguenvíl·lea: bràctees de color sobre poques fulles.
$g.SetClip([Drawing.Rectangle]::new(512, 512, 512, 512))
for ($i = 0; $i -lt 120; $i++) {
	$r = 178 * [Math]::Sqrt($rng.NextDouble()); $a = $rng.NextDouble() * 6.283
	$x = 768 + $r * [Math]::Cos($a); $y = 768 + $r * [Math]::Sin($a)
	if ($i % 4 -eq 0) { Add-Leaf $g $x $y $rng.Next(360) $rng.Next(44, 62) 15 '#4a6129' '#8a9a58' }
	else {
		$turn = $rng.Next(120)
		foreach ($k in 0, 120, 240) { Add-Leaf $g $x $y ($turn + $k) $rng.Next(26, 36) 14 '#b5306f' '#e07fae' }
	}
}
$g.ResetClip()
$bmp.Save((Join-Path $out 'plants.png')); $g.Dispose()
