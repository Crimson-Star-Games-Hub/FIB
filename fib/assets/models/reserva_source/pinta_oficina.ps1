Add-Type -AssemblyName System.Drawing
$out= (Join-Path $PSScriptRoot '../../materials/reserva') + '/'
$rng=New-Object Random 7
function New-Img($w,$h,$bg){ $b=New-Object Drawing.Bitmap $w,$h,([Drawing.Imaging.PixelFormat]::Format24bppRgb); $g=[Drawing.Graphics]::FromImage($b); $g.SmoothingMode='AntiAlias'; $g.TextRenderingHint='AntiAlias'; $g.Clear($bg); return @($b,$g) }
function Col($a,$r,$g,$b){ [Drawing.Color]::FromArgb($a,$r,$g,$b) }
function Br($c){ New-Object Drawing.SolidBrush $c }
function Stains($g,$w,$h,$n,$c,$max){ for($i=0;$i -lt $n;$i++){ $s=$rng.Next(20,$max); $x=$rng.Next(-40,$w); $y=$rng.Next(-40,$h); $p=New-Object Drawing.Drawing2D.GraphicsPath; $p.AddEllipse($x,$y,$s*2,$s); $q=New-Object Drawing.Drawing2D.PathGradientBrush $p; $q.CenterColor=$c; $q.SurroundColors=@((Col 0 $c.R $c.G $c.B)); $g.FillPath($q,$p) } }
# --- Pissarra
$r=New-Img 1024 512 (Col 255 30 46 40); $b=$r[0];$g=$r[1]
for($i=0;$i -lt 60;$i++){ $pen=New-Object Drawing.Pen (Col 10 210 215 205),($rng.Next(20,60)); $pen.StartCap='Round';$pen.EndCap='Round'; $x=$rng.Next(0,1024);$y=$rng.Next(0,512); $g.DrawBezier($pen,$x,$y,$x+120,$y-40,$x+200,$y+50,$x+$rng.Next(200,420),$y+$rng.Next(-40,40)) }
$tz=Br (Col 205 225 225 212); $tz2=Br (Col 70 225 225 212); $f=New-Object Drawing.Font 'Segoe Script',30; $f2=New-Object Drawing.Font 'Segoe Script',22; $f3=New-Object Drawing.Font 'Segoe Print',34
$g.DrawString('Lunes, 12 de mayo',$f,$tz,40,22)
$pen=New-Object Drawing.Pen (Col 190 225 225 212),3; $g.DrawLine($pen,44,86,455,80)
$g.DrawString("El agua es de todos.",$f2,$tz,48,110); $g.DrawString("El agua es de todos.",$f2,$tz,52,160); $g.DrawString("El agua es de",$f2,$tz,47,210); $g.DrawString("El agua",$f2,$tz2,50,262)
$g.DrawString("  348`n+ 275",$f3,$tz,640,40); $g.DrawLine($pen,650,180,810,176); $g.DrawString("  623",$f3,$tz,640,180)
$g.DrawString("7 x 8 = 56",$f2,$tz,640,300); $g.DrawString("9 x 6 =",$f2,$tz,640,350)
$g.DrawEllipse($pen,300,330,120,120); $g.DrawLine($pen,360,390,412,358); $g.DrawLine($pen,300,391,420,389); $g.DrawString("r",$f2,$tz,375,330)
$pen2=New-Object Drawing.Pen (Col 150 215 170 110),4; $g.DrawLines($pen2,[Drawing.PointF[]]@((New-Object Drawing.PointF 100,460),(New-Object Drawing.PointF 100,390),(New-Object Drawing.PointF 145,345),(New-Object Drawing.PointF 190,390),(New-Object Drawing.PointF 190,460),(New-Object Drawing.PointF 100,460)))
$b.Save($out+'pizarra_clase.png'); 
# --- Mapa
function Geo($pts,$w,$h,$x0,$y0,$x1,$y1){ $o=@(); for($i=0;$i -lt $pts.Count;$i+=2){ $o+=New-Object Drawing.PointF (($pts[$i]-$x0)/($x1-$x0)*$w),(($y1-$pts[$i+1])/($y1-$y0)*$h) }; ,[Drawing.PointF[]]$o }
$r=New-Img 1024 768 (Col 255 146 170 166); $b=$r[0];$g=$r[1]
$ib=@(-9.2,43.1,-8.0,43.75,-6.0,43.6,-3.8,43.45,-1.8,43.35,0.3,42.7,1.7,42.5,3.2,42.4,3.1,41.8,2.1,41.3,0.9,41.0,0.0,40.0,-0.35,39.4,0.2,38.75,-0.6,38.1,-0.8,37.6,-1.6,37.35,-2.2,36.75,-3.6,36.75,-4.6,36.55,-5.6,36.0,-6.3,36.6,-6.9,37.2,-8.9,37.0,-8.7,38.4,-9.5,38.75,-8.8,40.2,-8.8,41.8,-8.9,42.4)
$fr=@(-1.8,43.35,-1.3,44.6,-1.2,46.5,5.5,46.5,5.5,43.3,3.1,43.1,3.2,42.4,1.7,42.5,0.3,42.7); $af=@(-9.5,33.5,-8.5,33.4,-6.8,34.2,-5.9,35.8,-5.3,35.9,-4.3,35.2,-2.9,35.3,-1.0,35.8,0.5,36.3,3,36.9,5.5,36.8,5.5,33,-9.5,33)
foreach($q in @(@($fr,(Col 255 201 187 148)),@($af,(Col 255 201 187 148)))){ $pp=Geo $q[0] 1024 768 -10.5 34.4 4.6 45; $g.FillPolygon((Br $q[1]),$pp); $g.DrawPolygon((New-Object Drawing.Pen (Col 200 90 80 60),2),$pp) }
$pp=Geo $ib 1024 768 -10.5 34.4 4.6 45
for($k=5;$k -ge 1;$k--){ $g.DrawPolygon((New-Object Drawing.Pen (Col 40 230 235 220),($k*7)),$pp) }
$g.FillPolygon((Br (Col 255 176 172 112)),$pp)
$path=New-Object Drawing.Drawing2D.GraphicsPath; $path.AddPolygon($pp); $g.SetClip($path)
Stains $g 1024 768 70 (Col 110 168 118 62) 90; Stains $g 1024 768 40 (Col 90 128 152 92) 80
foreach($m in @(@(-6.5,43.0,-2,43.0),@(-1.5,42.9,2.5,42.4),@(-6.5,40.3,-3.6,41.0),@(-3.6,37.0,-2.4,37.2),@(-6.5,38.2,-3,38.4),@(-3,42,-1.2,40.6))){ for($i=0;$i -lt 26;$i++){ $t=$i/25; $x=($m[0]+($m[2]-$m[0])*$t+10.5)/15.1*1024+$rng.Next(-8,8); $y=(45-($m[1]+($m[3]-$m[1])*$t))/10.6*768+$rng.Next(-9,9); $s=$rng.Next(7,15); $g.FillPolygon((Br (Col 200 112 72 40)),[Drawing.PointF[]]@((New-Object Drawing.PointF ($x-$s),($y+$s)),(New-Object Drawing.PointF $x,($y-$s)),(New-Object Drawing.PointF ($x+$s),($y+$s)))) } }
$rp=New-Object Drawing.Pen (Col 230 60 98 118),3
foreach($rv in @(@(-4.2,43,-2.5,42.4,-0.9,41.6,0.8,40.7),@(-2.9,42,-4.7,41.6,-6.8,41.1,-8.7,41.1),@(-1.7,40.4,-4,39.9,-7,39.6,-9.2,38.8),@(-2.6,39,-4.5,39,-7,38.8,-7.4,37.2),@(-2.9,38,-4.8,37.9,-6,37.4,-6.4,36.8),@(-2.6,38.1,-1.5,38.2,-0.7,38.1),@(-1.7,40.3,-1.2,39.4,-0.3,39.2))){ $g.DrawCurve($rp,(Geo $rv 1024 768 -10.5 34.4 4.6 45)) }
$g.ResetClip(); $g.DrawPolygon((New-Object Drawing.Pen (Col 255 74 60 42),3),$pp)
foreach($is in @(@(3.0,39.6,46,30),@(1.4,39.0,20,16),@(4.05,39.95,22,12))){ $x=($is[0]+10.5)/15.1*1024;$y=(45-$is[1])/10.6*768; $g.FillEllipse((Br (Col 255 176 160 102)),[single]($x-$is[2]/2),[single]($y-$is[3]/2),[single]$is[2],[single]$is[3]) }
$cf=New-Object Drawing.Font 'Georgia',13,([Drawing.FontStyle]::Bold); $ink=Br (Col 235 40 30 24)
foreach($c in @(@('MADRID',-3.7,40.4),@('Murcia',-1.13,37.98),@('Barcelona',1.6,41.4),@('Valencia',-1.0,39.47),@('Sevilla',-5.98,37.38),@('Zaragoza',-0.9,41.75),@('Bilbao',-2.93,43.2),@('Valladolid',-4.7,41.8),@('LISBOA',-9.1,38.72),@('Granada',-3.6,37.3))){ $x=($c[1]+10.5)/15.1*1024;$y=(45-$c[2])/10.6*768; $g.FillEllipse((Br (Col 255 130 24 18)),[single]($x-5),[single]($y-5),10,10); $g.DrawString($c[0],$cf,$ink,[single]($x+6),[single]($y-10)) }
$sf=New-Object Drawing.Font 'Georgia',17,([Drawing.FontStyle]::Italic); $sb=Br (Col 170 40 66 78); $g.DrawString('OCÉANO ATLÁNTICO',$sf,$sb,20,560); $g.DrawString('MAR MEDITERRÁNEO',$sf,$sb,720,600); $g.DrawString('MAR CANTÁBRICO',$sf,$sb,330,50)
$g.FillRectangle((Br (Col 255 214 200 162)),640,672,366,78); $g.DrawRectangle((New-Object Drawing.Pen (Col 255 74 60 42),3),646,678,354,66); $g.DrawString('ESPAÑA FÍSICA',(New-Object Drawing.Font 'Georgia',26,([Drawing.FontStyle]::Bold)),$ink,668,688)
Stains $g 1024 768 26 (Col 60 110 78 36) 220
$g.DrawRectangle((New-Object Drawing.Pen (Col 255 214 200 162),26),6,6,1012,756); $g.DrawRectangle((New-Object Drawing.Pen (Col 255 74 60 42),3),20,20,984,728)
$b.Save($out+'mapa_escolar.png')
# --- Globus
$r=New-Img 1024 512 (Col 255 104 140 146); $b=$r[0];$g=$r[1]
$gp=New-Object Drawing.Pen (Col 70 230 225 190),1; for($i=0;$i -le 24;$i++){ $g.DrawLine($gp,[single]($i*1024/24),0,[single]($i*1024/24),512) }; for($i=0;$i -le 12;$i++){ $g.DrawLine($gp,0,[single]($i*512/12),1024,[single]($i*512/12)) }
$lands=@(
 @((Col 255 190 160 84),@(-168,66,-140,70,-95,72,-80,68,-62,58,-55,52,-66,44,-75,38,-81,28,-90,30,-97,24,-94,17,-84,14,-78,8,-86,11,-105,20,-114,30,-124,40,-128,52,-150,60,-165,58)),
 @((Col 255 150 160 92),@(-78,8,-62,10,-50,1,-35,-7,-40,-22,-55,-34,-66,-45,-70,-54,-75,-48,-71,-20,-81,-5)),
 @((Col 255 200 142 86),@(-9,38,-9,44,-1,46,-4,49,8,54,12,65,25,71,60,69,100,76,140,73,180,68,162,58,142,58,130,43,121,38,122,30,108,20,104,9,100,14,90,22,80,8,72,20,60,25,55,15,43,13,34,28,35,36,26,38,22,36,14,44,16,38,8,44,-1,37)),
 @((Col 255 184 176 106),@(-17,15,-16,24,-6,35,10,37,20,31,32,31,43,12,51,11,40,-4,35,-24,26,-34,18,-34,12,-16,9,3,-8,5)),
 @((Col 255 196 122 88),@(114,-22,130,-12,136,-12,142,-11,153,-26,148,-38,138,-35,128,-32,115,-34)),
 @((Col 255 214 206 180),@(-55,60,-44,60,-20,72,-30,82,-60,81,-68,76)),
 @((Col 255 216 210 190),@(-180,-78,-120,-73,-60,-66,0,-70,60,-67,120,-66,180,-76,180,-90,-180,-90)),
 @((Col 255 190 160 84),@(95,5,106,-6,118,-8,118,6,110,2)),@((Col 255 190 160 84),@(131,-1,150,-8,142,-9)),@((Col 255 150 160 92),@(44,-14,50,-16,46,-25)),@((Col 255 200 142 86),@(131,32,141,37,142,44,138,36)),@((Col 255 190 160 84),@(-5,50,1,52,-3,58,-6,56)))
foreach($l in $lands){ $pp=Geo $l[1] 1024 512 -180 -90 180 90; $g.FillClosedCurve((Br $l[0]),$pp,'Winding',0.25); $g.DrawClosedCurve((New-Object Drawing.Pen (Col 230 84 60 38),2),$pp,0.25,'Winding') }
$g.DrawLine((New-Object Drawing.Pen (Col 200 140 40 30),2),0,256,1024,256)
Stains $g 1024 512 30 (Col 60 90 62 30) 140
$b.Save($out+'globo_terraqueo.png')
# --- Fotos del cas: 4 x 2
$r=New-Img 1024 512 (Col 255 60 52 42); $b=$r[0];$g=$r[1]
for($i=0;$i -lt 8;$i++){ $x=($i%4)*256; $y=[math]::Floor($i/4)*256; $g.SetClip((New-Object Drawing.Rectangle $x,$y,256,256)); $g.FillRectangle((Br (Col 255 206 194 164)),$x,$y,256,256)
 $lg=New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle ($x+14),($y+14),228,228),(Col 255 150 134 106),(Col 255 84 72 56),90; $g.FillRectangle($lg,$x+14,$y+14,228,228); $g.SetClip((New-Object Drawing.Rectangle ($x+14),($y+14),228,228)); $d=Br (Col 255 36 30 24); $m=Br (Col 255 172 152 120)
 if($i -in 0,2,5){ $g.FillEllipse($d,$x+40,$y+168,176,150); $g.FillRectangle($m,$x+112,$y+140,32,44); $g.FillEllipse($m,$x+88,$y+66,80,98); if($i -eq 0){ $g.FillEllipse($d,$x+66,$y+68,124,22); $g.FillRectangle($d,$x+88,$y+34,80,44) } elseif($i -eq 2){ $g.FillPie($d,$x+80,$y+54,96,90,180,180) } else { $g.FillPie($d,$x+76,$y+50,104,130,170,200); $g.FillEllipse($m,$x+94,$y+82,68,82) }
  $g.FillEllipse($d,$x+106,$y+106,10,6); $g.FillEllipse($d,$x+140,$y+106,10,6); $g.DrawLine((New-Object Drawing.Pen (Col 200 60 40 30),3),$x+114,$y+142,$x+142,$y+142) }
 elseif($i -in 1,6){ $g.FillRectangle($d,$x+50,$y+80,110,170); $g.FillRectangle($d,$x+160,$y+130,60,120); for($a=0;$a -lt 3;$a++){ for($c=0;$c -lt 4;$c++){ if($rng.Next(4)){ $g.FillRectangle((Br (Col 255 196 176 130)),$x+62+$a*32,$y+94+$c*32,16,18) } } } }
 elseif($i -eq 3){ $g.FillRectangle($d,$x+40,$y+140,176,44); $g.FillPie($d,$x+72,$y+100,110,90,180,180); $g.FillEllipse($d,$x+56,$y+166,42,42); $g.FillEllipse($d,$x+158,$y+166,42,42); $g.FillEllipse($m,$x+68,$y+178,18,18); $g.FillEllipse($m,$x+170,$y+178,18,18) }
 elseif($i -eq 4){ $g.FillRectangle((Br (Col 255 212 200 166)),$x+14,$y+14,228,228); $pn=New-Object Drawing.Pen (Col 160 70 64 60),3; for($k=0;$k -lt 9;$k++){ $g.DrawLine($pn,$x+30,$y+54+$k*20,$x+$rng.Next(150,226),$y+54+$k*20) }; $g.DrawString('INFORME',(New-Object Drawing.Font 'Courier New',18,([Drawing.FontStyle]::Bold)),$d,$x+28,$y+20) }
 else { $g.FillRectangle((Br (Col 255 212 200 166)),$x+14,$y+14,228,228); $pn=New-Object Drawing.Pen (Col 160 90 84 70),5; for($k=0;$k -lt 7;$k++){ $g.DrawLine($pn,$x+14,$y+$rng.Next(20,240),$x+240,$y+$rng.Next(20,240)); $g.DrawLine($pn,$x+$rng.Next(20,240),$y+14,$x+$rng.Next(20,240),$y+240) }; $g.DrawEllipse((New-Object Drawing.Pen (Col 240 170 26 18),8),$x+110,$y+84,70,64) } }
$g.ResetClip(); Stains $g 1024 512 20 (Col 60 100 66 26) 120
$b.Save($out+'fotos_caso.png')
# --- Terminal
$r=New-Img 512 384 (Col 255 4 14 8); $b=$r[0];$g=$r[1]; $tf=New-Object Drawing.Font 'Consolas',17,([Drawing.FontStyle]::Bold); $gr=Br (Col 255 70 235 120); $gd=Br (Col 255 34 130 66)
$k=18; foreach($l in @('CENTRO DE CALCULO    TERM 04','----------------------------','> LISTAR EXPEDIENTES','  0412  ARCHIVO      1.204','  0413  CENSO       18.330','  0414  RACIONES       977','  0415  SIN TITULO       1','','> ABRIR 0415','  CLAVE DE ACCESO: _')){ $g.DrawString($l,$tf,$(if($l -match '^ '){$gd}else{$gr}),18,$k); $k+=34 }
for($y=0;$y -lt 384;$y+=4){ $g.FillRectangle((Br (Col 70 0 0 0)),0,$y,512,2) }
$b.Save($out+'terminal_verde.png')
'fet'
