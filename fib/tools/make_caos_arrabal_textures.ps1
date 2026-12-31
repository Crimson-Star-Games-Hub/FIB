# Dibuixa els atles d'El Arrabal 2.0 (CC0, fets pel projecte):
#   signs.png   2048x2048  rètols de botiga, plaques de carrer, autobús i banderoles
#   murals.png  2048x2048  dos murals pintats a les mitgeres, amb alfa on ha saltat la pintura
# Els rectangles que fa servir el joc són a scripts/caos_signs.gd.
# Ús: pwsh -NoProfile -File tools/make_caos_arrabal_textures.ps1
. (Join-Path $PSScriptRoot 'caos_texture_helpers.ps1')
$out = Join-Path $PSScriptRoot '..\assets\materials\caos_arrabal'
$rng = [Random]::new(1968)

$bmp, $g = New-Canvas 2048 2048
$g.Clear((Get-Tone '#4a453d'))
# text, lletra, estil, fons, color, ombra
$shops = @(
	@('Bar Los Cañizos', 'Brush Script MT', 'Italic', '#7d1f17', '#f6e3b4', '#350b07'),
	@('CARNICERÍA HERMANOS NICOLÁS', 'Rockwell Condensed', 'Bold', '#e6e2d6', '#a81f1a', ''),
	@('TALLERES MULERO', 'Franklin Gothic Heavy', 'Regular', '#e0a321', '#1d1d1b', ''),
	@('Frutas La Acequia', 'Cooper Black', 'Regular', '#38612a', '#f3e2a0', '#16300f'),
	@('PELUQUERÍA MARI CRUZ', 'Bahnschrift', 'Bold', '#c98aa0', '#3a1626', ''),
	@('VIDEOCLUB ORIÓN', 'Bauhaus 93', 'Regular', '#1c1c46', '#f0c23a', '#07071c'),
	@('ALIMENTACIÓN 24 HORAS', 'Arial Black', 'Regular', '#123a63', '#f2f2ee', ''),
	@('LOCUTORIO EL PUENTE', 'Bahnschrift', 'Bold', '#c65a1e', '#f7f0dc', ''),
	@('KEBAB ORIENTE', 'Bernard MT Condensed', 'Regular', '#a81f1a', '#f0c23a', '#4a0c0a'),
	@('Churrería La Paz', 'Berlin Sans FB Demi', 'Bold', '#e4d7bb', '#7a3b17', ''),
	@('RECAMBIOS SURESTE', 'Rockwell', 'Bold', '#1d4a4f', '#ecd9b0', ''),
	@('Peña El Azarbe', 'Harlow Solid Italic', 'Italic', '#2f3f22', '#e9b949', '#10170a'),
	@('ASOCIACIÓN DE VECINOS', 'Gill Sans MT', 'Bold', '#e9e6da', '#1b4a9c', ''),
	@('TODO A CIEN', 'Arial Black', 'Regular', '#f0c23a', '#a81f1a', ''),
	@('Droguería Conchi', 'Magneto', 'Bold', '#5b8a94', '#f4efdc', '#1d3b42'),
	@('BAZAR LEVANTE', 'Bodoni MT Black', 'Regular', '#5a1f3a', '#f0d9a8', '')
)
for ($i = 0; $i -lt 16; $i++) {
	$s = $shops[$i]; $x = 1024 * ($i % 2); $y = 160 * [Math]::Floor($i / 2)
	Add-Board $g $x $y 1024 160 $s[3]
	Add-Text $g $s[0] $s[1] $s[2] $s[4] ($x + 70) ($y + 32) 884 96 $s[5]
	Add-Wear $g $x $y 1024 160 1.25
}
# Banderoles quadrades.
$blades = @(
	@('KEBAB', 'Bernard MT Condensed', '#a81f1a', '#f0c23a'), @('VÍDEO', 'Bauhaus 93', '#1c1c46', '#f0c23a'),
	@('TALLER', 'Franklin Gothic Heavy', '#e0a321', '#1d1d1b'), @('CHURROS', 'Berlin Sans FB Demi', '#e4d7bb', '#7a3b17')
)
for ($i = 0; $i -lt 4; $i++) {
	$s = $blades[$i]; $x = 256 * $i
	Add-Board $g $x 1280 256 256 $s[2]
	Add-Text $g $s[0] $s[1] 'Regular' $s[3] ($x + 30) 1328 196 160
	Add-Wear $g $x 1280 256 256 1.2
}
# Plaques de carrer de ceràmica blanca i blava.
$plates = @('AVENIDA DE|LA FAMA', 'PLAZA DEL|ARRABAL', 'CALLE DEL|BARRANCO', 'CALLE DE|LA POSADA')
for ($i = 0; $i -lt 4; $i++) {
	$x = 512 * $i
	Add-Board $g $x 1536 512 160 '#e6e4d8'
	$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#1c3f7d'), 8), $x + 14, 1550, 484, 132)
	$l = $plates[$i].Split('|')
	Add-Text $g $l[0] 'Georgia' 'Bold' '#1c3f7d' ($x + 60) 1566 392 38
	Add-Text $g $l[1] 'Georgia' 'Bold' '#1c3f7d' ($x + 40) 1614 432 48
	Add-Wear $g $x 1536 512 160 0.6
}
# Autobús.
Add-Board $g 0 1856 1024 96 '#15130f'
Add-Text $g '26  LA FAMA' 'OCR A Extended' 'Bold' '#d98a2b' 60 1876 904 56
Add-Board $g 0 1952 1024 96 '#b9b2a0'
Add-Text $g 'AUTOBUSES  DE  LA  HUERTA' 'Gill Sans MT' 'Bold' '#8a1f1a' 90 1974 844 52
Add-Wear $g 0 1952 1024 96 1.0
$bmp.Save((Join-Path $out 'signs.png')); $g.Dispose()

# --- Murals -------------------------------------------------------------------
function Add-Ellipse($g, [string]$tone, $cx, $cy, $rx, $ry, [double]$turn = 0) {
	$state = $g.Save()
	$g.TranslateTransform($cx, $cy); $g.RotateTransform($turn)
	$g.FillEllipse([Drawing.SolidBrush]::new((Get-Tone $tone)), -$rx, -$ry, 2 * $rx, 2 * $ry)
	$g.Restore($state)
}

function Add-Lemon($g, $cx, $cy, $r, [double]$turn) {
	$state = $g.Save()
	$g.TranslateTransform($cx, $cy); $g.RotateTransform($turn)
	foreach ($layer in @(@('#a8741a', 1.0, 0, 0), @('#e2ae2c', 0.965, 0, 0), @('#f2cc4e', 0.80, -0.10, -0.12), @('#f8e08a', 0.34, -0.38, -0.30))) {
		$k = $r * $layer[1]; $ox = $r * $layer[2]; $oy = $r * $layer[3]
		$p = [Drawing.Drawing2D.GraphicsPath]::new()
		$p.AddBezier($ox - 1.30 * $k, $oy, $ox - 0.95 * $k, $oy - 0.30 * $k, $ox - 0.75 * $k, $oy - 0.82 * $k, $ox, $oy - 0.82 * $k)
		$p.AddBezier($ox, $oy - 0.82 * $k, $ox + 0.75 * $k, $oy - 0.82 * $k, $ox + 0.95 * $k, $oy - 0.30 * $k, $ox + 1.30 * $k, $oy)
		$p.AddBezier($ox + 1.30 * $k, $oy, $ox + 0.95 * $k, $oy + 0.30 * $k, $ox + 0.75 * $k, $oy + 0.82 * $k, $ox, $oy + 0.82 * $k)
		$p.AddBezier($ox, $oy + 0.82 * $k, $ox - 0.75 * $k, $oy + 0.82 * $k, $ox - 0.95 * $k, $oy + 0.30 * $k, $ox - 1.30 * $k, $oy)
		$g.FillPath([Drawing.SolidBrush]::new((Get-Tone $layer[0])), $p)
	}
	$g.Restore($state)
}

# La pintura salta: soroll fractal sobre l'alfa, amb més forats a baix i a les vores.
Add-Type -ReferencedAssemblies System.Drawing.Common, System.Drawing.Primitives, System.Runtime.InteropServices -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class PaintPeel {
	static double Hash(int x, int y, int seed) { unchecked { uint h = (uint)(x * 374761393 + y * 668265263 + seed * 1274126177); h = (h ^ (h >> 13)) * 1274126177u; return ((h ^ (h >> 16)) & 0xffffff) / 16777215.0; } }
	static double Noise(double x, double y, int seed) {
		int ix = (int)Math.Floor(x), iy = (int)Math.Floor(y); double fx = x - ix, fy = y - iy;
		fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy);
		double top = Hash(ix, iy, seed) * (1 - fx) + Hash(ix + 1, iy, seed) * fx, low = Hash(ix, iy + 1, seed) * (1 - fx) + Hash(ix + 1, iy + 1, seed) * fx;
		return top * (1 - fy) + low * fy;
	}
	public static void Apply(Bitmap bmp, int x0, int w, double amount, int seed) {
		var data = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
		var px = new byte[data.Stride * bmp.Height]; Marshal.Copy(data.Scan0, px, 0, px.Length);
		for (int y = 0; y < bmp.Height; y++) for (int x = x0; x < x0 + w; x++) {
			double n = 0, k = 0.5, s = 1.0 / 210; for (int o = 0; o < 7; o++) { n += k * Noise(x * s, y * s * 0.8, seed + o); k *= 0.56; s *= 2.1; }
			n /= 1.10;
			double edge = Math.Min(x - x0, x0 + w - x) / 120.0, v = (double)y / bmp.Height;
			double limit = amount + 0.10 * v * v + 0.10 * Math.Max(0, 1 - edge);
			int i = y * data.Stride + x * 4;
			if (n < limit) { px[i + 3] = 0; continue; }
			double worn = Math.Min(1, (n - limit) * 9);
			for (int c = 0; c < 3; c++) px[i + c] = (byte)(px[i + c] * (0.80 + 0.20 * worn) + (1 - worn) * 22);
		}
		Marshal.Copy(px, 0, data.Scan0, px.Length); bmp.UnlockBits(data);
	}
}
'@

$bmp, $g = New-Canvas 2048 2048
# «Huerta viva»: llimones sobre l'aigua de la sèquia.
$g.SetClip([Drawing.Rectangle]::new(0, 0, 1024, 2048))
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#2c6a70')), 0, 0, 1024, 2048)
Add-Ellipse $g '#c8703a' 512 560 430 430
Add-Ellipse $g '#d98a48' 512 560 350 350
for ($k = 0; $k -lt 7; $k++) {
	$y = 1330 + 74 * $k
	$pts = 0..16 | ForEach-Object { [Drawing.PointF]::new(-40 + 70 * $_, $y + 26 * [Math]::Sin(1.05 * $_ + 0.9 * $k)) }
	$g.DrawCurve([Drawing.Pen]::new((Get-Tone @('#8fc0b8', '#4f938f', '#c9ded0')[$k % 3]), 26 - 2 * $k), [Drawing.PointF[]]$pts)
}
$g.DrawBezier([Drawing.Pen]::new((Get-Tone '#4a3322'), 30), 1040, 160, 760, 220, 520, 330, 300, 620)
$g.DrawBezier([Drawing.Pen]::new((Get-Tone '#4a3322'), 20), 640, 268, 700, 480, 730, 620, 700, 820)
foreach ($leaf in @(@(820, 205, 150), @(700, 250, 60), @(560, 320, 205), @(470, 400, 95), @(640, 300, -60), @(390, 500, 190), @(690, 520, 15), @(705, 640, 160), @(330, 590, 100), @(880, 190, 70))) {
	Add-Leaf $g $leaf[0] $leaf[1] $leaf[2] 250 62 '#3f6b34' '#a9c077'
}
Add-Lemon $g 330 800 205 72
Add-Lemon $g 700 990 225 100
Add-Lemon $g 520 540 150 60
Add-Text $g 'HUERTA' 'Gill Sans MT' 'Bold' '#f3ead2' 90 1700 844 150 '#173c40'
Add-Text $g 'VIVA' 'Gill Sans MT' 'Bold' '#f0c23a' 250 1876 524 130 '#173c40'
$g.ResetClip()
# Anunci pintat de refrescos, molt més vell.
$g.SetClip([Drawing.Rectangle]::new(1024, 0, 1024, 2048))
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#d8c79c')), 1024, 0, 1024, 2048)
$g.DrawRectangle([Drawing.Pen]::new((Get-Tone '#8f2a1c'), 34), 1060, 40, 952, 1968)
Add-Text $g 'Refrescos' 'Brush Script MT' 'Italic' '#8f2a1c' 1130 110 812 210
Add-Text $g 'SEGURA' 'Cooper Black' 'Regular' '#c4561e' 1110 340 852 230 '#5a1c10'
Add-Ellipse $g '#c4561e' 1536 1190 390 390
Add-Ellipse $g '#dd8a34' 1536 1190 340 340
for ($k = 0; $k -lt 9; $k++) { $a = 0.698 * $k; $g.DrawLine([Drawing.Pen]::new((Get-Tone '#ecc07a'), 13), 1536, 1190, 1536 + 325 * [Math]::Cos($a), 1190 + 325 * [Math]::Sin($a)) }
$p = [Drawing.Drawing2D.GraphicsPath]::new()
$p.AddPolygon([Drawing.PointF[]]@([Drawing.PointF]::new(1494, 700), [Drawing.PointF]::new(1578, 700), [Drawing.PointF]::new(1584, 900), [Drawing.PointF]::new(1650, 1050),
	[Drawing.PointF]::new(1656, 1620), [Drawing.PointF]::new(1416, 1620), [Drawing.PointF]::new(1422, 1050), [Drawing.PointF]::new(1488, 900)))
$g.FillPath([Drawing.SolidBrush]::new((Get-Tone '#2f5a3a')), $p)
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#8f2a1c')), 1484, 660, 104, 56)
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#e9dcb8')), 1418, 1180, 236, 210)
Add-Text $g 'SEGURA' 'Cooper Black' 'Regular' '#c4561e' 1432 1240 208 90
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#6f9a6c')), 1452, 1010, 26, 560)
Add-Text $g 'NARANJA Y LIMÓN' 'Rockwell' 'Bold' '#8f2a1c' 1120 1730 832 110
Add-Text $g 'DE TODA LA VIDA' 'Rockwell' 'Bold' '#5a4630' 1230 1868 612 70
$g.FillRectangle([Drawing.SolidBrush]::new((Get-Tone '#b8a884' 70)), 1024, 0, 1024, 2048)
$g.ResetClip()
[PaintPeel]::Apply($bmp, 0, 1024, 0.345, 11)
[PaintPeel]::Apply($bmp, 1024, 1024, 0.42, 47)
$bmp.Save((Join-Path $out 'murals.png')); $g.Dispose()
