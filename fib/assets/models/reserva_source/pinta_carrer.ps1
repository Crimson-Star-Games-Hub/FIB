# Pinta les 13 textures del mobiliari de carrer i de parc (carrer_*.png), amb System.Drawing.
# Ús, des de qualsevol carpeta:  pwsh -File pinta_carrer.ps1
Add-Type -AssemblyName System.Drawing
$out = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../materials/reserva'))

function C($h) { [System.Drawing.ColorTranslator]::FromHtml($h) }
function Br($h) { New-Object System.Drawing.SolidBrush (C $h) }
function Pt($x, $y) { New-Object System.Drawing.Point $x, $y }
function New-Art($w, $h, $bg) {
    $script:bmp = New-Object System.Drawing.Bitmap $w, $h
    $script:g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAlias'; $g.Clear((C $bg))
}
# Text centrat en un requadre; si no hi cap d'ample, abaixa el cos fins que hi entra sencer.
function Put($t, $font, $size, $col, $x, $y, $w, $h, $style = 'Bold') {
    do {
        $f = New-Object System.Drawing.Font $font, $size, ([System.Drawing.FontStyle]$style), ([System.Drawing.GraphicsUnit]::Pixel)
        $wide = $g.MeasureString($t, $f).Width
        $size -= 1
    } while ($wide -gt $w -and $size -gt 6)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'; $sf.FormatFlags = 'NoWrap'
    $g.DrawString($t, $f, (Br $col), (New-Object System.Drawing.RectangleF $x, $y, $w, $h), $sf)
}
# Taques d'humitat i pintura saltada
function Wear($seed, $n, $paper) {
    $r = New-Object System.Random $seed; $w = $bmp.Width; $h = $bmp.Height
    for ($i = 0; $i -lt $n; $i++) {
        $a = $r.Next(6, 34)
        $c = if ($paper) { [System.Drawing.Color]::FromArgb($a, 92, 64, 30) } else { [System.Drawing.Color]::FromArgb($a, 70, 35, 15) }
        $s = $r.Next(8, 120)
        $g.FillEllipse((New-Object System.Drawing.SolidBrush $c), $r.Next(-40, $w), $r.Next(-40, $h), $s, [int]($s * (0.4 + $r.NextDouble() * 1.6)))
    }
    for ($i = 0; $i -lt ($n * 2); $i++) {
        $b = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb($r.Next(40, 130), 190, 172, 132)); $s = $r.Next(1, 7)
        $g.FillEllipse($b, $r.Next(0, $w), $r.Next(0, $h), $s, $s * $r.Next(1, 4))
    }
}
function Save($n) { $g.Dispose(); $bmp.Save("$out/$n.png", [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose() }
function Frame($col, $width, $x, $w, $h) { $g.DrawRectangle((New-Object System.Drawing.Pen (C $col), $width), $x, $x, $w, $h) }

# Accents per codi: el fitxer es llegeix igual amb qualsevol codificació
$acA = [char]0xC1; $acE = [char]0xC9; $acI = [char]0xCD; $acO = [char]0xD3; $acU = [char]0xDA; $minO = [char]0xF3; $minN = [char]0xF1

# --- Cartells ---
New-Art 384 576 '#d8c79a'
$g.FillRectangle((Br '#1b2a33'), 14, 14, 356, 548); $g.SetClip((New-Object System.Drawing.Rectangle 14, 14, 356, 548))
for ($i = 0; $i -lt 18; $i++) { $g.FillPie((Br '#c08a2c'), -228, -90, 840, 840, [float](180 + 10 * $i), [float]5) }
$g.FillEllipse((Br '#e2c067'), 102, 240, 180, 180); $g.FillRectangle((Br '#7a1f1a'), 14, 330, 356, 232); $g.ResetClip()
Put 'GRAN BAILE' 'Impact' 58 '#e9d6a0' 14 345 356 70
Put 'DE VERANO' 'Impact' 44 '#e9d6a0' 14 410 356 50
Put 'PLAZA MAYOR' 'Georgia' 24 '#d9a94a' 14 465 356 30
Put "S${acA}BADO A LAS 10" 'Georgia' 20 '#e9d6a0' 14 500 356 30
Wear 3 60 $true; Save 'carrer_cartel_baile'

New-Art 384 576 '#c9462a'
$g.FillPolygon((Br '#e5cf96'), [System.Drawing.Point[]]@((Pt 192 60), (Pt 360 250), (Pt 24 250)))
for ($i = 0; $i -lt 4; $i++) { $x = 24 + 84 * $i; $g.FillPolygon((Br '#8d1f18'), [System.Drawing.Point[]]@((Pt 192 60), (Pt ($x + 42) 250), (Pt $x 250))) }
$g.FillRectangle((Br '#e5cf96'), 40, 250, 304, 110); $g.FillPie((Br '#2a1713'), 140, 270, 104, 180, 180, 180)
Put 'CIRCO' 'Impact' 120 '#f0dca6' 0 370 384 110
Put 'FIERAS Y TRAPECIO' 'Georgia' 28 '#f0dca6' 0 480 384 36
Put "TRES ${acU}NICOS D${acI}AS" 'Georgia' 24 '#2a1713' 0 520 384 34
Wear 5 60 $true; Save 'carrer_cartel_circo'

New-Art 384 576 '#e0d2aa'
$g.FillRectangle((Br '#2f6470'), 20, 20, 344, 330); $g.FillEllipse((Br '#e3a53a'), 230, 50, 90, 90)
$g.FillRectangle((Br '#c9a35a'), 20, 270, 344, 80); $g.FillPie((Br '#b5392a'), 80, 150, 170, 170, 180, 180); $g.FillRectangle((Br '#e0d2aa'), 162, 235, 6, 90)
Put 'VISITE LA COSTA' 'Impact' 48 '#2b2a26' 0 365 384 60
Put 'TRENES DIARIOS' 'Georgia' 30 '#b5392a' 0 430 384 40
Put "Billetes en la estaci${minO}n" 'Georgia' 22 '#2b2a26' 0 480 384 34 'Italic'
Wear 8 60 $true; Save 'carrer_cartel_costa'

# --- Rètols i plaques ---
New-Art 1024 160 '#5a1512'; Frame '#d2b065' 7 12 1000 136
Put 'PRENSA Y REVISTAS' 'Georgia' 82 '#e6d09a' 0 6 1024 150; Wear 11 50 $false; Save 'carrer_rotulo_prensa'
New-Art 512 128 '#e0d8bd'
Put "TEL${acE}FONO" 'Arial' 78 '#5a1512' 0 4 512 124; Wear 12 24 $false; Save 'carrer_rotulo_telefono'
New-Art 512 128 '#1d2733'; Frame '#d2b065' 5 8 496 112
Put 'TAQUILLA' 'Georgia' 74 '#e6d09a' 0 4 512 124; Wear 13 24 $false; Save 'carrer_rotulo_taquilla'
New-Art 512 128 '#b99a4c'
Put 'CORREOS' 'Georgia' 78 '#2a1a10' 0 4 512 124; Wear 14 24 $false; Save 'carrer_rotulo_correos'
New-Art 512 128 '#23382c'; Frame '#c9b06a' 4 7 498 114
Put 'PARQUE MUNICIPAL' 'Georgia' 39 '#dcc88e' 14 4 484 120; Wear 15 24 $false; Save 'carrer_rotulo_parque'
New-Art 512 384 '#7d6a45'
Put 'A LOS VECINOS' 'Georgia' 50 '#2a2013' 0 40 512 60; Put 'DE ESTA VILLA' 'Georgia' 50 '#2a2013' 0 105 512 60
Put 'QUE LA LEVANTARON' 'Georgia' 34 '#2a2013' 0 190 512 50; Put 'CON SUS MANOS' 'Georgia' 34 '#2a2013' 0 240 512 50
Put '1934' 'Georgia' 50 '#2a2013' 0 305 512 60; Wear 16 30 $false; Save 'carrer_placa_busto'
New-Art 256 256 '#c9a21c'; Frame '#1b1a17' 8 8 240 240
$g.FillPolygon((Br '#1b1a17'), [System.Drawing.Point[]]@((Pt 150 28), (Pt 82 122), (Pt 122 122), (Pt 100 186), (Pt 176 92), (Pt 134 92)))
Put "ALTA TENSI${acO}N" 'Arial' 28 '#1b1a17' 14 196 228 40; Wear 17 20 $false; Save 'carrer_placa_tension'

# --- Esfera del rellotge ---
New-Art 512 512 '#d9cfae'
$g.DrawEllipse((New-Object System.Drawing.Pen (C '#1c1915'), 10), 16, 16, 480, 480); $g.DrawEllipse((New-Object System.Drawing.Pen (C '#1c1915'), 3), 70, 70, 372, 372)
for ($i = 0; $i -lt 60; $i++) {
    $q = $i * [Math]::PI / 30; $big = $i % 5 -eq 0; $l = 232 - $(if ($big) { 22 } else { 12 })
    $p = New-Object System.Drawing.Pen (C '#1c1915'), $(if ($big) { 7 } else { 3 })
    $g.DrawLine($p, [float](256 + 232 * [Math]::Sin($q)), [float](256 - 232 * [Math]::Cos($q)), [float](256 + $l * [Math]::Sin($q)), [float](256 - $l * [Math]::Cos($q)))
}
$rom = 'XII', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'
for ($i = 0; $i -lt 12; $i++) { $q = $i * [Math]::PI / 6; Put $rom[$i] 'Georgia' 44 '#1c1915' (256 + 152 * [Math]::Sin($q) - 60) (256 - 152 * [Math]::Cos($q) - 30) 120 60 }
Wear 18 40 $true; Save 'carrer_esfera'

# --- Portades ---
New-Art 256 352 '#cfc3a0'
Put 'EL ECO DE LEVANTE' 'Georgia' 38 '#1f1c18' 8 6 240 46; $g.FillRectangle((Br '#1f1c18'), 10, 54, 236, 3)
Put 'SIN NOTICIAS DE LA CAPITAL' 'Arial' 15 '#1f1c18' 8 60 240 24; $g.FillRectangle((Br '#6f6652'), 14, 90, 136, 100)
$r = New-Object System.Random 4
for ($c = 0; $c -lt 3; $c++) {
    for ($y = 0; $y -lt 30; $y++) {
        $yy = 92 + $y * 8.4
        if ($c -lt 2 -and $yy -lt 196) { continue }
        $g.FillRectangle((Br '#6a6250'), 14 + $c * 78, [int]$yy, $r.Next(48, 70), 3)
    }
}
Wear 21 24 $true; Save 'carrer_diario'
New-Art 256 352 '#a8402c'
Put 'HOGAR' 'Impact' 74 '#ecd9a4' 0 4 256 80; $g.FillEllipse((Br '#e0b98c'), 78, 110, 100, 130); $g.FillPie((Br '#3a2016'), 64, 90, 128, 130, 170, 200)
$g.FillRectangle((Br '#2c5058'), 58, 235, 140, 117); Put "Moda de oto${minN}o" 'Georgia' 24 '#ecd9a4' 0 300 256 40 'Italic'
Wear 22 20 $true; Save 'carrer_revista'
