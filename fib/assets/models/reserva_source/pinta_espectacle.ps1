Add-Type -AssemblyName System.Drawing
$out = (Join-Path $PSScriptRoot '../../materials/reserva') + '/'
New-Item -ItemType Directory -Force $out | Out-Null
$rng = New-Object Random 7
function C($r,$g,$b,$a=255){ [Drawing.Color]::FromArgb($a,$r,$g,$b) }
function New-Canvas($w,$h,$c){ $script:bmp = New-Object Drawing.Bitmap $w,$h,([Drawing.Imaging.PixelFormat]::Format24bppRgb); $script:g=[Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode='AntiAlias'; $g.TextRenderingHint='AntiAlias'; $g.Clear($c) }
function Add-Wear($w,$h,$n=260){ for($i=0;$i -lt $n;$i++){ $x=$rng.Next($w);$y=$rng.Next($h);$s=$rng.Next(3,[int]($h/7)); $b=New-Object Drawing.SolidBrush (C 60 38 20 $rng.Next(6,26)); $g.FillEllipse($b,$x-$s/2,$y-$s/2,$s*(0.5+$rng.NextDouble()*2),$s) }
  for($i=0;$i -lt $n/3;$i++){ $x=$rng.Next($w);$y=$rng.Next($h);$p=New-Object Drawing.Pen (C 120 95 60 90),(1+$rng.NextDouble()*2); $g.DrawLine($p,$x,$y,$x+$rng.Next(-30,30),$y+$rng.Next(-8,8)) } }
function Save-It($n){ $g.Dispose(); $bmp.Save("$out/$n.png",[Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose() }
function Draw-Mid($t,$font,$size,$c,$x,$y,$w,$h,$shadow=$null){ $f=New-Object Drawing.Font $font,$size,([Drawing.FontStyle]::Bold),([Drawing.GraphicsUnit]::Pixel); $sf=New-Object Drawing.StringFormat; $sf.Alignment='Center';$sf.LineAlignment='Center'; $sf.FormatFlags='NoWrap'
  if($shadow){ $g.DrawString($t,$f,(New-Object Drawing.SolidBrush $shadow),(New-Object Drawing.RectangleF ($x+$size*0.05),($y+$size*0.05),$w,$h),$sf) }
  $g.DrawString($t,$f,(New-Object Drawing.SolidBrush $c),(New-Object Drawing.RectangleF $x,$y,$w,$h),$sf) }
function New-Sign($n,$t,$bg,$fg,$size){ New-Canvas 1024 256 $bg; $p=New-Object Drawing.Pen $fg,9; $g.DrawRectangle($p,16,16,992,224); $p.Width=3; $g.DrawRectangle($p,30,30,964,196)
  foreach($x in 66,958){ $pts=@(); for($i=0;$i -lt 10;$i++){ $r=if($i%2){10}else{25}; $a=[Math]::PI*$i/5-[Math]::PI/2; $pts+=New-Object Drawing.PointF ($x+$r*[Math]::Cos($a)),(128+$r*[Math]::Sin($a)) }; $g.FillPolygon((New-Object Drawing.SolidBrush $fg),$pts) }
  Draw-Mid $t 'Georgia' $size $fg 90 6 844 250 (C 20 10 8 170); Add-Wear 1024 256; Save-It $n }
New-Sign 'fira_taquilla' 'TAQUILLA' (C 118 22 18) (C 226 184 96) 112
New-Sign 'fira_tiro' 'TIRO AL BLANCO' (C 24 44 66) (C 228 196 120) 78
New-Sign 'fira_adivina' 'LA ADIVINA' (C 46 20 54) (C 222 178 88) 98
New-Sign 'fira_algodon' ('ALGOD'+[char]0xD3+'N DE AZ'+[char]0xDA+'CAR') (C 206 186 150) (C 140 30 36) 58
# Màquina de força
New-Canvas 96 1024 (C 214 192 146)
$names='CAMPEON','FORZUDO','HOMBRE','CHAVAL','FLOJO','MOSQUITO'; $cols=(C 150 26 20),(C 176 84 24),(C 184 140 40),(C 60 104 70),(C 40 78 110),(C 70 50 80)
$names[0]='CAMPE'+[char]0xD3+'N'
for($i=0;$i -lt 6;$i++){ $y=14+$i*168; $g.FillRectangle((New-Object Drawing.SolidBrush $cols[$i]),5,$y,86,156); Draw-Mid $names[$i] 'Georgia' 14 (C 236 214 164) 0 ($y+4) 96 60 (C 20 10 8 170); Draw-Mid ("{0}" -f (600-$i*100)) 'Georgia' 34 (C 236 214 164) 0 ($y+64) 96 70 (C 20 10 8 170) }
Add-Wear 96 1024 70; Save-It 'fira_fuerza'
# Diana
New-Canvas 512 512 (C 206 190 152)
$k=0; foreach($r in 246,200,154,108,62,24){ $c=if($k%2){C 208 194 158}else{C 130 26 22}; $g.FillEllipse((New-Object Drawing.SolidBrush $c),256-$r,256-$r,2*$r,2*$r); $k++ }
for($i=0;$i -lt 26;$i++){ $x=256+$rng.Next(-190,190);$y=256+$rng.Next(-190,190); $g.FillEllipse((New-Object Drawing.SolidBrush (C 25 20 16)),$x,$y,11,11) }
Add-Wear 512 512; Save-It 'fira_diana'
# Tela de cavallet: marina amb posta
New-Canvas 640 512 (C 60 70 90)
for($y=0;$y -lt 300;$y++){ $t=$y/300; $g.FillRectangle((New-Object Drawing.SolidBrush (C ([int](62+150*$t)) ([int](76+70*$t)) ([int](104-30*$t)))),0,$y,640,1) }
for($y=300;$y -lt 512;$y++){ $t=($y-300)/212; $g.FillRectangle((New-Object Drawing.SolidBrush (C ([int](120-80*$t)) ([int](100-52*$t)) ([int](84-28*$t)))),0,$y,640,1) }
$g.FillEllipse((New-Object Drawing.SolidBrush (C 232 170 84)),388,238,70,70); $g.FillRectangle((New-Object Drawing.SolidBrush (C 112 94 82)),0,300,640,16)
for($i=0;$i -lt 900;$i++){ $x=$rng.Next(640);$y=$rng.Next(512); $c=$bmp.GetPixel($x,$y); $d=$rng.Next(-16,20); $p=New-Object Drawing.Pen (C ([Math]::Max(0,[Math]::Min(255,$c.R+$d))) ([Math]::Max(0,[Math]::Min(255,$c.G+$d))) ([Math]::Max(0,[Math]::Min(255,$c.B+$d)))),($rng.Next(4,12)); $p.StartCap='Round';$p.EndCap='Round'; $g.DrawLine($p,$x,$y,$x+$rng.Next(10,44),$y+$rng.Next(-5,5)) }
for($i=0;$i -lt 60;$i++){ $y=$rng.Next(316,470); $p=New-Object Drawing.Pen (C 226 160 86 150),($rng.Next(2,6)); $x=423+$rng.Next(-40,40)*(($y-260)/160); $g.DrawLine($p,[single]($x-14),[single]$y,[single]($x+16),[single]$y) }
$h=@((0,330),(90,262),(170,284),(250,250),(330,318),(260,360),(0,380)) | % { New-Object Drawing.Point $_[0],$_[1] }; $g.FillPolygon((New-Object Drawing.SolidBrush (C 52 44 46)),$h)
$g.FillRectangle((New-Object Drawing.SolidBrush (C 190 170 134)),196,176,30,92); $g.FillRectangle((New-Object Drawing.SolidBrush (C 120 40 30)),192,166,38,14)
$raw=@((640,512),(640,380),(520,430),(430,512)) | % { New-Object Drawing.Point $_[0],$_[1] }; $g.FillPolygon((New-Object Drawing.SolidBrush (C 196 180 146)),$raw)
for($i=0;$i -lt 1300;$i++){ $x=$rng.Next(640);$y=$rng.Next(512); $c=$bmp.GetPixel($x,$y); $d=$rng.Next(-22,24); $p=New-Object Drawing.Pen (C ([Math]::Max(0,[Math]::Min(255,$c.R+$d))) ([Math]::Max(0,[Math]::Min(255,$c.G+$d))) ([Math]::Max(0,[Math]::Min(255,$c.B+$d)))),($rng.Next(4,12)); $p.StartCap='Round';$p.EndCap='Round'; $g.DrawLine($p,$x,$y,$x+$rng.Next(10,44),$y+$rng.Next(-5,5)) }
Add-Wear 640 512 60; Save-It 'esp_marina'
# Partitura
New-Canvas 512 700 (C 206 190 150)
Draw-Mid 'PASODOBLE' 'Georgia' 40 (C 40 32 26) 0 24 512 60
for($s=0;$s -lt 8;$s++){ $y=120+$s*70; for($l=0;$l -lt 5;$l++){ $g.DrawLine((New-Object Drawing.Pen (C 60 50 42),1.6),40,$y+$l*8,472,$y+$l*8) }
 for($x=84;$x -lt 460;$x+=$rng.Next(16,34)){ $n=$y+$rng.Next(0,8)*4; $g.FillEllipse([Drawing.Brushes]::Black,$x,$n-3,10,7); $g.DrawLine((New-Object Drawing.Pen (C 30 24 20),2),$x+9,$n,$x+9,$n-26) } }
Add-Wear 512 700 160; Save-It 'esp_partitura'
# Dial de ràdio
New-Canvas 512 256 (C 196 168 104)
$ink=C 50 30 18; for($i=0;$i -le 40;$i++){ $x=36+$i*11; $hh=if($i%5){10}else{22}; foreach($y in 70,150){ $g.DrawLine((New-Object Drawing.Pen $ink,2),$x,$y,$x,$y+$hh) } }
$ci='MADRID','MURCIA','PARIS','LISBOA'; for($i=0;$i -lt 4;$i++){ Draw-Mid $ci[$i] 'Georgia' 20 $ink (20+$i*120) 26 120 36; Draw-Mid ("{0}" -f (550+$i*300)) 'Georgia' 20 $ink (20+$i*120) 108 120 36 }
Draw-Mid 'ONDA MEDIA  -  ONDA CORTA' 'Georgia' 22 $ink 0 196 512 44; $g.DrawLine((New-Object Drawing.Pen (C 170 30 20),4),318,16,318,190); Add-Wear 512 256 90; Save-It 'esp_dial'
