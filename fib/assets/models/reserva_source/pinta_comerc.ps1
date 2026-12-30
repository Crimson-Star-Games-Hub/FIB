Add-Type -AssemblyName System.Drawing
$out = (Join-Path $PSScriptRoot '../../materials/reserva') + '/'
$script:rng = New-Object System.Random 7
function New-Canvas($w,$h,$c){ $b=New-Object System.Drawing.Bitmap $w,$h,([System.Drawing.Imaging.PixelFormat]::Format24bppRgb); $g=[System.Drawing.Graphics]::FromImage($b); $g.SmoothingMode='AntiAlias'; $g.TextRenderingHint='AntiAlias'; $g.Clear((Col $c)); return $b,$g }
function Col($s,$a=255){ $c=[System.Drawing.ColorTranslator]::FromHtml($s); return [System.Drawing.Color]::FromArgb($a,$c) }
function Br($s,$a=255){ return New-Object System.Drawing.SolidBrush (Col $s $a) }
function Pn($s,$w,$a=255){ return New-Object System.Drawing.Pen (Col $s $a),$w }
function Txt($g,$t,$f,$sz,$c,$x,$y,$al='Center',$st='Regular'){ $font=New-Object System.Drawing.Font $f,$sz,([System.Drawing.FontStyle]$st),([System.Drawing.GraphicsUnit]::Pixel); $sf=New-Object System.Drawing.StringFormat; $sf.Alignment=$al; $g.DrawString($t,$font,(Br $c),[single]$x,[single]$y,$sf) }
function Grime($g,$w,$h,$n,$c,$a){ for($i=0;$i -lt $n;$i++){ $r=$script:rng.Next(4,[int]($w/6)); $g.FillEllipse((Br $c $script:rng.Next(1,$a)),$script:rng.Next(-20,$w),$script:rng.Next(-20,$h),$r,[int]($r*(0.4+$script:rng.NextDouble()))) } }
function Save($b,$g,$n){ $g.Dispose(); $b.Save($out+$n,[System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose() }

# Pissarra de menú
$b,$g = New-Canvas 512 768 '#1d2320'
Grime $g 512 768 260 '#c8ccc0' 9
Txt $g 'MENÚ' 'Georgia' 92 '#e8e2cc' 256 30 'Center' 'Bold'
Txt $g 'del día' 'Segoe Script' 44 '#d9a441' 256 128
$g.DrawLine((Pn '#d9d4c0' 4),70,205,442,199)
$y=226
foreach($r in @(@('Zarangollo','2'),@('Michirones','2'),@('Caldero','4'),@('Magra con tomate','3'),@('Pulpo al horno','5'),@('Paparajotes','1'))){ Txt $g $r[0] 'Segoe Print' 34 '#ddd9c6' 50 $y 'Near'; Txt $g $r[1] 'Segoe Print' 36 '#d9a441' 452 $y 'Far'; $y+=66 }
$g.DrawLine((Pn '#d9d4c0' 4),70,640,442,644)
Txt $g 'Pan y vino incluidos' 'Segoe Script' 34 '#e4a79a' 256 662
Grime $g 512 768 60 '#1d2320' 70
for($i=0;$i -lt 26;$i++){ $x=$script:rng.Next(0,512);$yy=$script:rng.Next(0,768); $g.DrawLine((Pn '#1d2320' $script:rng.Next(2,7) 90),$x,$yy,$x+$script:rng.Next(-70,70),$yy+$script:rng.Next(-20,20)) }
Save $b $g 'comerc_menu.png'

# Diana
$b,$g = New-Canvas 512 512 '#16130f'
$nums=20,1,18,4,13,6,10,15,2,17,3,19,7,16,8,11,14,9,12,5
function Pie($g,$r0,$c0,$c1){ for($i=0;$i -lt 20;$i++){ $g.FillPie((Br $(if($i%2){$c1}else{$c0})),256-$r0,256-$r0,2*$r0,2*$r0,-99+18*$i,18) } }
Pie $g 190 '#8c2a1e' '#2f5a38'; Pie $g 178 '#1b1814' '#c9b78c'; Pie $g 118 '#8c2a1e' '#2f5a38'; Pie $g 107 '#1b1814' '#c9b78c'
$g.FillEllipse((Br '#2f5a38'),238,238,36,36); $g.FillEllipse((Br '#8c2a1e'),248,248,16,16)
foreach($r in 190,178,118,107,18,8){ $g.DrawEllipse((Pn '#8f8b80' 1.6),256-$r,256-$r,2*$r,2*$r) }
for($i=0;$i -lt 20;$i++){ $a=(-99+18*$i)*[Math]::PI/180; $g.DrawLine((Pn '#8f8b80' 1.6),[single](256+18*[Math]::Cos($a)),[single](256+18*[Math]::Sin($a)),[single](256+190*[Math]::Cos($a)),[single](256+190*[Math]::Sin($a)))
 $a=(-90+18*$i)*[Math]::PI/180; Txt $g ([string]$nums[$i]) 'Arial' 32 '#cfc8b4' (256+220*[Math]::Cos($a)) (238+220*[Math]::Sin($a)) 'Center' 'Bold' }
for($i=0;$i -lt 220;$i++){ $a=$script:rng.NextDouble()*6.28;$r=170*[Math]::Sqrt($script:rng.NextDouble()); $g.FillEllipse((Br '#0c0a08' 170),[single](256+$r*[Math]::Cos($a)),[single](256+$r*[Math]::Sin($a)),3,3) }
Grime $g 512 512 90 '#3a2a18' 26
Save $b $g 'comerc_diana.png'

# Milió: tauler
$b,$g = New-Canvas 512 1024 '#13203c'
for($i=0;$i -lt 24;$i++){ $g.FillPie((Br $(if($i%2){'#1b2f55'}else{'#152544'})),-600,-500,1712,1712,15*$i,15) }
$g.FillEllipse((Br '#d9a441'),116,560,280,280); $g.FillEllipse((Br '#7e1d1a'),130,574,252,252)
$pts=@(); for($i=0;$i -lt 16;$i++){ $r=$(if($i%2){52}else{118}); $a=$i*[Math]::PI/8-1.571; $pts+=New-Object System.Drawing.PointF ([single](256+$r*[Math]::Cos($a))),([single](700+$r*[Math]::Sin($a))) }
$g.FillPolygon((Br '#e6c26a'),[System.Drawing.PointF[]]$pts); Txt $g '500' 'Arial Black' 46 '#7e1d1a' 256 670
foreach($c in @(@(150,210,'#b5342a'),@(362,210,'#2f7d6b'),@(256,350,'#d98a2b'))){ $g.FillEllipse((Br '#efe2bd'),$c[0]-78,$c[1]-78,156,156); $g.FillEllipse((Br $c[2]),$c[0]-66,$c[1]-66,132,132) }
for($i=0;$i -lt 5;$i++){ $x=90+$i*83; $g.FillEllipse((Br '#efe2bd'),$x-22,60,44,60); Txt $g ('LUNAR'[$i]) 'Arial' 34 '#7e1d1a' $x 70 'Center' 'Bold' }
foreach($s in -1,1){ for($i=0;$i -lt 6;$i++){ $g.FillEllipse((Br '#d9a441'),256+$s*(190-$i*4)-14,470+$i*52,28,28) }
 $p=@((New-Object System.Drawing.PointF ([single](256+$s*250)),760),(New-Object System.Drawing.PointF ([single](256+$s*250)),940),(New-Object System.Drawing.PointF ([single](256+$s*110)),930)); $g.FillPolygon((Br '#7e1d1a'),[System.Drawing.PointF[]]$p); $g.DrawPolygon((Pn '#e6c26a' 6),[System.Drawing.PointF[]]$p) }
Txt $g 'BOLA EXTRA' 'Arial Black' 34 '#efe2bd' 256 850
Grime $g 512 1024 130 '#2a1c10' 34
Save $b $g 'comerc_milio.png'

# Milió: vidre del cap
$b,$g = New-Canvas 768 640 '#0d1530'
for($i=0;$i -lt 90;$i++){ $r=$script:rng.Next(1,5); $g.FillEllipse((Br '#f2e6c0' 220),$script:rng.Next(0,768),$script:rng.Next(0,460),$r,$r) }
$g.FillEllipse((Br '#e6cf8f'),480,40,230,230); foreach($c in @(@(540,90,46),@(620,150,60),@(560,190,34),@(640,80,28))){ $g.FillEllipse((Br '#c4a660'),$c[0],$c[1],$c[2],$c[2]) }
$g.FillPolygon((Br '#7e1d1a'),[System.Drawing.PointF[]]@((New-Object System.Drawing.PointF 0,640),(New-Object System.Drawing.PointF 0,430),(New-Object System.Drawing.PointF 170,350),(New-Object System.Drawing.PointF 330,440),(New-Object System.Drawing.PointF 520,370),(New-Object System.Drawing.PointF 768,460),(New-Object System.Drawing.PointF 768,640)))
$st=$g.Save(); $g.TranslateTransform(250,300); $g.RotateTransform(38)
$g.FillPolygon((Br '#d98a2b'),[System.Drawing.PointF[]]@((New-Object System.Drawing.PointF -34,120),(New-Object System.Drawing.PointF 34,120),(New-Object System.Drawing.PointF 0,210)))
$g.FillPolygon((Br '#b5342a'),[System.Drawing.PointF[]]@((New-Object System.Drawing.PointF -90,130),(New-Object System.Drawing.PointF -40,20),(New-Object System.Drawing.PointF 40,20),(New-Object System.Drawing.PointF 90,130)))
$g.FillEllipse((Br '#d8d2c0'),-46,-150,92,290); $g.FillPie((Br '#b5342a'),-46,-150,92,290,-140,100); $g.FillEllipse((Br '#2f7d9b'),-24,-50,48,48); $g.DrawEllipse((Pn '#b08a3a' 7),-24,-50,48,48); $g.Restore($st)
Txt $g 'VIAJE LUNAR' 'Impact' 104 '#4a0f0c' 390 462; Txt $g 'VIAJE LUNAR' 'Impact' 104 '#f0c050' 384 456
for($i=0;$i -lt 4;$i++){ $x=96+$i*150; $g.FillRectangle((Br '#080a10'),$x,578,126,48); Txt $g ('{0:000000}' -f (($i*37411+20480)%99999)) 'Consolas' 32 '#f0a040' ($x+63) 583 'Center' 'Bold' }
Grime $g 768 640 60 '#2a1c10' 30
Save $b $g 'comerc_milio_cap.png'

# Premsa: quatre portades en una quadrícula 2x2
$b,$g = New-Canvas 1024 1024 '#cfc3a2'
$heads=@(@('LA VOZ DEL SEGURA','La huerta espera el agua'),@('EL HERALDO','Llega el tren a la costa'),@('CINE Y RADIO','Las estrellas del verano'),@('TOROS Y FERIA','Tarde grande en la plaza'))
for($k=0;$k -lt 4;$k++){ $x0=512*($k%2); $y0=512*[Math]::Floor($k/2); $paper=('#d2c7a6','#cbbd98','#8e2f22','#c99a3a')[$k]; $ink=$(if($k -eq 2){'#f0dfb0'}else{'#211c16'})
 $g.FillRectangle((Br $paper),$x0,$y0,512,512); Txt $g $heads[$k][0] $(if($k -lt 2){'Times New Roman'}else{'Impact'}) $(if($k -eq 0){44}else{58}) $ink ($x0+256) ($y0+16) 'Center' 'Bold'
 $g.DrawLine((Pn $ink 3),$x0+24,$y0+86,$x0+488,$y0+86); Txt $g $heads[$k][1] 'Times New Roman' 36 $ink ($x0+256) ($y0+94) 'Center' 'Bold'
 $g.FillRectangle((Br '#4a4238'),$x0+40,$y0+150,250,190); $g.FillRectangle((Br '#8a7f69'),$x0+40,$y0+150,250,90); $g.FillEllipse((Br '#2a241d'),$x0+110,$y0+185,90,90); $g.FillRectangle((Br '#2a241d'),$x0+95,$y0+265,120,75)
 for($c=0;$c -lt 4;$c++){ $cx=$x0+28+$c*118; $ys=$(if($c -lt 2){356}else{150}); if($c -eq 2){$cx=$x0+306;}; if($c -eq 3){$cx=$x0+400;}
  for($yy=$ys;$yy -lt 490;$yy+=11){ $g.DrawLine((Pn $ink 4 150),$cx,$y0+$yy,$cx+$(if($c -lt 2){104}else{82})-$script:rng.Next(0,22),$y0+$yy) } } }
Grime $g 1024 1024 160 '#5a4020' 22
Save $b $g 'comerc_premsa.png'

# Postals: 4 x 2
$b,$g = New-Canvas 1024 384 '#d8cba8'
$names='MURCIA','CARTAGENA','ÁGUILAS','LORCA','CARAVACA','MAZARRÓN','YECLA','EL RASO'
for($k=0;$k -lt 8;$k++){ $x0=256*($k%4); $y0=192*[Math]::Floor($k/4); $sky=('#7fa9b0','#c98a58','#86b0a0','#b9a070','#7590a8','#d0a070','#8fae9a','#a86a50')[$k]; $land=('#8a6a3a','#2d5a6a','#c0a468','#6a4a30','#5a6a3a','#2f6a70','#7a3a2a','#3a3a2c')[$k]
 $g.FillRectangle((Br '#ddd2b4'),$x0,$y0,256,192); $g.FillRectangle((Br $sky),$x0+9,$y0+9,238,174); $g.SetClip((New-Object System.Drawing.Rectangle ($x0+9),($y0+9),238,174))
 $g.FillEllipse((Br '#f0dca0'),$x0+170,$y0+26,34,34); $g.FillEllipse((Br $land 190),$x0-40,$y0+86,200,150); $g.FillEllipse((Br $land),$x0+90,$y0+104,240,150)
 if($k%2 -eq 0){ $g.FillRectangle((Br '#d8c49a'),$x0+96,$y0+56,24,76); $g.FillPolygon((Br '#8a3a28'),[System.Drawing.Point[]]@((New-Object System.Drawing.Point ($x0+90),($y0+58)),(New-Object System.Drawing.Point ($x0+108),($y0+32)),(New-Object System.Drawing.Point ($x0+126),($y0+58)))); $g.FillRectangle((Br '#c8b286'),$x0+120,$y0+90,62,44) } else { $g.DrawLine((Pn '#4a3420' 6),$x0+70,$y0+140,$x0+80,$y0+66); for($a=0;$a -lt 7;$a++){ $g.DrawArc((Pn '#3a5a30' 5),$x0+80+$(if($a%2){-52}else{0}),$y0+52+$a*3,52,40,180+$(if($a%2){40}else{0}),130) } }
 $g.ResetClip(); Txt $g $names[$k] 'Georgia' 27 '#3a2414' ($x0+129) ($y0+147) 'Center' 'Bold'; Txt $g $names[$k] 'Georgia' 27 '#f6ecd0' ($x0+127) ($y0+145) 'Center' 'Bold' }
Grime $g 1024 384 80 '#5a4020' 20
Save $b $g 'comerc_postals.png'

