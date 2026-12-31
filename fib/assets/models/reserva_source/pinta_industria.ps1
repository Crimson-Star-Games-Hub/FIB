Add-Type -AssemblyName System.Drawing
$O= (Join-Path $PSScriptRoot '../../materials/reserva') + '/'
New-Item -ItemType Directory -Force $O | Out-Null
function New-Canvas($w,$h,$c){ $b=New-Object Drawing.Bitmap $w,$h; $g=[Drawing.Graphics]::FromImage($b); $g.SmoothingMode='AntiAlias'; $g.TextRenderingHint='AntiAlias'; $g.Clear([Drawing.ColorTranslator]::FromHtml($c)); return $b,$g }
function Br($c){ New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($c)) }
function Txt($g,$t,$s,$c,$x,$y,$w,$h,$f='Arial Narrow'){ $sf=New-Object Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'; $fn=New-Object Drawing.Font $f,$s,([Drawing.FontStyle]::Bold),([Drawing.GraphicsUnit]::Pixel); $g.DrawString($t,$fn,(Br $c),(New-Object Drawing.RectangleF $x,$y,$w,$h),$sf) }
function Dirt($b,$g,$n,$seed){ $r=New-Object Random $seed; for($i=0;$i -lt $n;$i++){ $a=$r.Next(8,40); $q=New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb($a,70,45,22)); $s=$r.Next(3,46); $g.FillEllipse($q,$r.Next(-20,$b.Width),$r.Next(-20,$b.Height),$s,$s*($r.NextDouble()*0.8+0.3)) } }
# Alta tensió
$b,$g=New-Canvas 384 480 '#c9a227'
$p=New-Object Drawing.Pen ([Drawing.ColorTranslator]::FromHtml('#17140f')),12; $g.DrawRectangle($p,14,14,356,452)
$g.FillPolygon((Br '#17140f'),[Drawing.Point[]]@((New-Object Drawing.Point 220,44),(New-Object Drawing.Point 120,190),(New-Object Drawing.Point 184,190),(New-Object Drawing.Point 150,310),(New-Object Drawing.Point 268,146),(New-Object Drawing.Point 202,146)))
Txt $g "PELIGRO" 74 '#17140f' 14 310 356 80; Txt $g "ALTA TENSIÓN" 46 '#17140f' 14 385 356 66
Dirt $b $g 130 1; $b.Save("$O\ind_alta_tension.png")
# Sac de ciment
$b,$g=New-Canvas 384 512 '#a89878'
$g.FillRectangle((Br '#6d2a1c'),0,70,384,16); $g.FillRectangle((Br '#6d2a1c'),0,420,384,16)
Txt $g "CEMENTO" 80 '#6d2a1c' 0 110 384 90; Txt $g "PORTLAND" 56 '#3a3128' 0 195 384 70; Txt $g "GRIS" 40 '#3a3128' 0 262 384 50; Txt $g "50 KG" 84 '#6d2a1c' 0 315 384 100
Dirt $b $g 170 2; $b.Save("$O\ind_saco_cemento.png")
# Esfera
$b,$g=New-Canvas 512 512 '#cbbf9f'
$g.TranslateTransform(256,256)
for($i=0;$i -lt 60;$i++){ $k= if($i%5 -eq 0){@(12,44)}else{@(4,22)}; $g.FillRectangle((Br '#1b1712'),-$k[0]/2,-244,$k[0],$k[1]); $g.RotateTransform(6) }
for($i=1;$i -le 12;$i++){ $a=$i*[Math]::PI/6; Txt $g "$i" 50 '#1b1712' ([float]([Math]::Sin($a)*168-50)) ([float](-[Math]::Cos($a)*168-35)) 100 70 'Georgia' }
$g.ResetTransform(); Dirt $b $g 60 3; $b.Save("$O\ind_esfera.png")
# Obra
$b,$g=New-Canvas 640 420 '#b9b09a'
$g.FillRectangle((Br '#1c2a44'),0,0,640,110); Txt $g "OBRA" 90 '#d8cfb8' 0 4 640 104
Txt $g "PROHIBIDO EL PASO" 66 '#7c1f16' 0 130 640 80; Txt $g "A TODA PERSONA AJENA A LA OBRA" 36 '#26211a' 0 205 640 50
Txt $g "USO OBLIGATORIO DEL CASCO" 44 '#26211a' 0 290 640 70
$p=New-Object Drawing.Pen ([Drawing.ColorTranslator]::FromHtml('#26211a')),5; $g.DrawLine($p,60,270,580,270)
Dirt $b $g 200 4; $b.Save("$O\ind_obra.png")
# Lavabo
$b,$g=New-Canvas 384 256 '#24415a'; Txt $g "ASEO" 120 '#d8cfb8' 0 20 384 130; Txt $g "SOLO PERSONAL DE OBRA" 30 '#d8cfb8' 0 160 384 50
Dirt $b $g 90 5; $b.Save("$O\ind_aseo.png")
