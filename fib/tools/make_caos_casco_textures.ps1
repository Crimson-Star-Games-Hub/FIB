# Dibuixa l'atles d'El Casco Viejo 2.0 (CC0, fet pel projecte):
#   signs.png   2048x2048  rètols de botiga, banderoles, plaques de carrer i el Pasaje
# Els rectangles que fa servir el joc són a scripts/caos_signs.gd.
# Ús: pwsh -NoProfile -File tools/make_caos_casco_textures.ps1
. (Join-Path $PSScriptRoot 'caos_texture_helpers.ps1')
$out = Join-Path $PSScriptRoot '..\assets\materials\caos_casco'
$rng = [Random]::new(1737)

$bmp, $g = New-Canvas 2048 2048
$g.Clear((Get-Tone '#4a453d'))
# Fusta pintada i vidre daurat: text, lletra, estil, fons, color, ombra
$shops = @(
	@('CONFITERÍA LA GLORIA', 'Bodoni MT', 'Bold', '#4c1420', '#e3c27a', '#1c060b'),
	@('LIBRERÍA ANTICUARIA BELTRÁN', 'Garamond', 'Bold', '#1d3328', '#dcc48c', ''),
	@('JOYERÍA ROSELL', 'Engravers MT', 'Regular', '#15161c', '#d9b25a', ''),
	@('Abanicos Casa Bernal', 'Edwardian Script ITC', 'Bold', '#d9cba6', '#7a1c22', ''),
	@('Taberna El Rejoneo', 'Old English Text MT', 'Regular', '#5a1a14', '#efd9a0', '#220806'),
	@('ENCAJES Y MANTILLAS AMPARO', 'Perpetua Titling MT', 'Bold', '#e4dcc6', '#3a2a22', ''),
	@('RELOJERÍA MONTIEL', 'Castellar', 'Bold', '#243246', '#e0d3ae', '#0e1622'),
	@('SOMBRERERÍA FUENTES', 'Bodoni MT Condensed', 'Bold', '#2a211b', '#e8d8ac', ''),
	@('CERERÍA SANTA CLARA', 'Perpetua Titling MT', 'Regular', '#d8c48e', '#4a2413', ''),
	@('Café del Cardenal', 'Vivaldi', 'Italic', '#3b1016', '#ecd08a', '#170508'),
	@('SASTRERÍA OLMOS', 'Century Schoolbook', 'Bold', '#343a2c', '#e6dabb', ''),
	@('BELENES EL ANGELICO', 'Goudy Old Style', 'Bold', '#2b4a63', '#f0dfa8', '#122433'),
	@('BOTICA DEL COSO', 'Copperplate Gothic Bold', 'Regular', '#e6e0cc', '#234a34', ''),
	@('Bodega La Parra', 'Harrington', 'Bold', '#3a1730', '#e6cf97', '#170812'),
	@('NOTARÍA', 'Trajan Pro', 'Bold', '#8a7038', '#1c1710', ''),
	@('CURTIDOS HIJOS DE SEVILLA', 'Rockwell Condensed', 'Bold', '#5b3a20', '#ecdcb4', '#28170b')
)
$installed = [Drawing.FontFamily]::Families.Name
for ($i = 0; $i -lt 16; $i++) {
	$s = $shops[$i]; $x = 1024 * ($i % 2); $y = 160 * [Math]::Floor($i / 2)
	$font = $(if ($installed -contains $s[1]) { $s[1] } else { 'Georgia' })
	Add-Board $g $x $y 1024 160 $s[3]
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone $s[4] 190), 4), $x + 18, $y + 16, 988, 128)
	Add-Text $g $s[0] $font $s[2] $s[4] ($x + 80) ($y + 36) 864 88 $s[5]
	Add-Wear $g $x $y 1024 160 1.1
}
# Banderoles quadrades.
$blades = @(
	@('TABERNA', 'Bernard MT Condensed', '#5a1a14', '#efd9a0'), @('VINOS', 'Goudy Stout', '#3a1730', '#e6cf97'),
	@('LIBROS', 'Garamond', '#1d3328', '#dcc48c'), @('HELADOS', 'Berlin Sans FB Demi', '#e4dcc6', '#a8364a')
)
for ($i = 0; $i -lt 4; $i++) {
	$s = $blades[$i]; $x = 256 * $i
	$font = $(if ($installed -contains $s[1]) { $s[1] } else { 'Georgia' })
	Add-Board $g $x 1280 256 256 $s[2]
	$g.DrawEllipse([Drawing.Pen]::new((Get-Tone $s[3]), 6), $x + 16, 1296, 224, 224)
	Add-Text $g $s[0] $font 'Regular' $s[3] ($x + 40) 1360 176 96
	Add-Wear $g $x 1280 256 256 1.1
}
# Plaques de ceràmica blanca i blava amb sanefa.
$plates = @('CALLE|MAYOR', 'PLAZA DEL|CARDENAL', 'CALLE DEL|COSO', 'CALLE DE LAS|ADOBERÍAS',
	'PASEO|DEL RÍO', 'PUENTE DE LOS|PELIGROS', 'CALLE DE|LA CARIDAD', 'TRAVESÍA|DEL OBISPO')
for ($i = 0; $i -lt 8; $i++) {
	$x = 512 * ($i % 4); $y = 1536 + 160 * [Math]::Floor($i / 4)
	Add-Board $g $x $y 512 160 '#e8e4d2'
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#1c3f7d'), 6), $x + 10, $y + 10, 492, 140)
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#c08a2a'), 4), $x + 20, $y + 20, 472, 120)
	$l = $plates[$i].Split('|')
	Add-Text $g $l[0] 'Garamond' 'Bold' '#1c3f7d' ($x + 70) ($y + 32) 372 38
	Add-Text $g $l[1] 'Garamond' 'Bold' '#1c3f7d' ($x + 46) ($y + 78) 420 50
	for ($k = 1; $k -lt 4; $k++) { $g.DrawLine([Drawing.Pen]::new((Get-Tone '#8f8974' 130), 2), $x + 128 * $k, $y, $x + 128 * $k, $y + 160) }
	Add-Wear $g $x $y 512 160 0.6
}
# El Pasaje: lletra Art Déco daurada sobre granit negre.
Add-Board $g 0 1856 1024 96 '#101014'
$deco = $(if ($installed -contains 'Broadway') { 'Broadway' } else { 'Bahnschrift' })
Add-Text $g 'PASAJE  DEL  CARDENAL' $deco 'Regular' '#d8a94a' 40 1874 944 60 '#3a2708'
$bmp.Save((Join-Path $out 'signs.png')); $g.Dispose()
