# Pinta els cartells impresos del kit de reserva (estil déco dels anys 30-50) a assets/materials/reserva/.
# Ús: powershell -ExecutionPolicy Bypass -File res_cartells_posters.ps1 [nom ...]
$out = Join-Path $PSScriptRoot '..\..\materials\reserva'
New-Item -ItemType Directory -Force $out | Out-Null
$out = (Resolve-Path $out).Path
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Drawing2D; using System.Drawing.Imaging; using System.Drawing.Text;
public static class Cartell {
  static Graphics g; static int W, H; static Random rnd;
  static Color C(string h){ return ColorTranslator.FromHtml("#"+h); }
  static Brush B(string h){ return new SolidBrush(C(h)); }
  static PointF[] Pts(params float[] v){ var p=new PointF[v.Length/2]; for(int i=0;i<p.Length;i++) p[i]=new PointF(v[2*i],v[2*i+1]); return p; }
  static void Poly(string c, params float[] v){ using(var b=B(c)) g.FillPolygon(b,Pts(v)); }
  static void Blob(string c, float t, params float[] v){ using(var b=B(c)) g.FillClosedCurve(b,Pts(v),FillMode.Winding,t); }
  static void Curve(string c, float w, params float[] v){ using(var p=new Pen(C(c),w)){ p.StartCap=p.EndCap=LineCap.Round; p.LineJoin=LineJoin.Round; g.DrawCurve(p,Pts(v)); } }
  static void Line(string c, float w, params float[] v){ using(var p=new Pen(C(c),w)){ p.LineJoin=LineJoin.Miter; g.DrawLines(p,Pts(v)); } }
  static void Oval(string c, float x, float y, float rx, float ry){ using(var b=B(c)) g.FillEllipse(b,x-rx,y-ry,2*rx,2*ry); }
  static void Ring(string c, float w, float x, float y, float r){ using(var p=new Pen(C(c),w)) g.DrawEllipse(p,x-r,y-r,2*r,2*r); }
  static void Rect(string c, float x, float y, float w, float h){ using(var b=B(c)) g.FillRectangle(b,x,y,w,h); }
  static void Grad(string a, string b, float x, float y, float w, float h, float ang){ using(var q=new LinearGradientBrush(new RectangleF(x-1,y-1,w+2,h+2),C(a),C(b),ang)) g.FillRectangle(q,x,y,w,h); }
  static void Rays(string c, float cx, float cy, float r, int n, float from, float to, float fill){
    float s=(to-from)/n; for(int i=0;i<n;i++){ double a=(from+s*i)*Math.PI/180, b=(from+s*(i+fill))*Math.PI/180;
      Poly(c,cx,cy,cx+(float)Math.Cos(a)*r,cy-(float)Math.Sin(a)*r,cx+(float)Math.Cos(b)*r,cy-(float)Math.Sin(b)*r); } }
  // Text ajustat a una amplada i una altura; si hi ha ombra, es dibuixa desplaçada.
  static void Text(string s, string font, FontStyle st, string c, float cx, float cy, float w, float h, string shadow, float track){
    using(var fam=new FontFamily(font)) using(var p=new GraphicsPath()){ float x=0;
      if(!fam.IsStyleAvailable(st)) st=fam.IsStyleAvailable(FontStyle.Regular)?FontStyle.Regular:FontStyle.Bold;
      if(track<=0) p.AddString(s,fam,(int)st,100,new PointF(0,0),StringFormat.GenericTypographic);
      else foreach(char ch in s){ if(ch==' '){ x+=38+track; continue; } using(var q=new GraphicsPath()){ q.AddString(ch.ToString(),fam,(int)st,100,new PointF(0,0),StringFormat.GenericTypographic);
        var r=q.GetBounds(); if(r.Width<=0) continue; using(var m=new Matrix()){ m.Translate(x-r.X,0); q.Transform(m);} p.AddPath(q,false); x+=r.Width+track; } }
      var bb=p.GetBounds(); float cap; using(var q=new GraphicsPath()){ q.AddString("H",fam,(int)st,100,new PointF(0,0),StringFormat.GenericTypographic); var r=q.GetBounds(); cap=r.Height;
        float ky=h/cap, kx=Math.Min(ky*1.15f,w/bb.Width); ky=Math.Min(ky,kx*1.7f);
        using(var m=new Matrix()){ m.Translate(cx,cy); m.Scale(kx,ky); m.Translate(-(bb.X+bb.Width/2),-(r.Y+r.Height/2)); p.Transform(m); } }
      if(shadow!=null) using(var m=new Matrix()) using(var q=(GraphicsPath)p.Clone()){ m.Translate(h*0.06f,h*0.06f); q.Transform(m); using(var b=B(shadow)) g.FillPath(b,q); }
      using(var b=B(c)) g.FillPath(b,p); } }
  static void T(string s, string font, string c, float cx, float cy, float w, float h){ Text(s,font,FontStyle.Bold,c,cx,cy,w,h,null,0); }
  static void TT(string s, string font, string c, float cx, float cy, float w, float h, string sh, float tr){ Text(s,font,FontStyle.Bold,c,cx,cy,w,h,sh,tr); }
  static void Star(string c, float x, float y, float r, float k, int n){ var v=new float[n*4]; for(int i=0;i<2*n;i++){ double a=-Math.PI/2+Math.PI*i/n; float q=i%2==0?r:r*k; v[2*i]=x+(float)Math.Cos(a)*q; v[2*i+1]=y+(float)Math.Sin(a)*q; } Poly(c,v); }
  static void Border(string c, float o, float w){ using(var p=new Pen(C(c),w)) g.DrawRectangle(p,o,o,W-2*o,H-2*o); }

  // --- Cartells ---
  static void feria(){ Grad("101a3a","5c2350",0,0,W,H,90); Rays("2a2350",256,330,600,24,0,360,0.5f);
    float cx=256,cy=318,R=178; for(int i=0;i<16;i++){ double a=Math.PI*2*i/16; Line(i%2==0?"e2b04a":"c4603c",3,cx,cy,cx+(float)Math.Cos(a)*R,cy+(float)Math.Sin(a)*R); }
    Ring("e2b04a",7,cx,cy,R); Ring("e2b04a",3,cx,cy,R-16); Ring("c4603c",4,cx,cy,R*0.5f);
    string[] cs={"d8432f","e8d8ae","3f8f86","e2b04a"};
    for(int i=0;i<16;i++){ double a=Math.PI*2*i/16+0.1; float x=cx+(float)Math.Cos(a)*R,y=cy+(float)Math.Sin(a)*R; Line("e8d8ae",2,x,y,x,y+14); using(var b=B(cs[i%4])) g.FillPie(b,x-17,y+2,34,34,0,180); Poly(cs[i%4],x-18,y+13,x,y+2,x+18,y+13); }
    Poly("0c1026",cx-8,cy,cx+8,cy,cx+96,560,cx+66,560); Poly("0c1026",cx-8,cy,cx+8,cy,cx-66,560,cx-96,560); Oval("e2b04a",cx,cy,18,18); Star("8c2a22",cx,cy,13,0.45f,5);
    Rect("0c1026",0,545,W,30); for(int i=0;i<12;i++){ float x=20+i*43; Oval("0c1026",x,540+(i%3)*4,10,12); Blob("0c1026",0.4f,x-15,575,x-10,552,x+10,552,x+15,575); }
    for(int i=0;i<3;i++) for(int j=0;j<12;j++){ double a=Math.PI*2*j/12; float x=new float[]{70,430,350}[i],y=new float[]{130,150,95}[i],r=new float[]{40,46,26}[i]; Line(cs[(i+1)%4],3,x+(float)Math.Cos(a)*r*0.35f,y+(float)Math.Sin(a)*r*0.35f,x+(float)Math.Cos(a)*r,y+(float)Math.Sin(a)*r); }
    TT("GRAN FERIA","Broadway","f0dca6",256,62,440,58,"8c2a22",0); Rect("8c2a22",0,575,W,193); Rect("e2b04a",0,575,W,6);
    TT("EL RASO","Broadway","f0dca6",256,630,400,60,"3d0f10",0); T("DEL 1 AL 9 DE SEPTIEMBRE","Tw Cen MT","e2b04a",256,688,420,26); T("NORIA · TÍOVIVO · VERBENA · FUEGOS","Tw Cen MT","f0dca6",256,726,420,17); }
  static void circo(){ Rect("d9c08a",0,0,W,H); Rays("c8472c",256,470,900,18,0,360,0.5f);
    Poly("22335c",256,150,60,400,452,400); for(int i=0;i<8;i++) if(i%2==0) Poly("ead9ac",256,150,60+i*49,400,60+(i+1)*49,400);
    for(int i=0;i<8;i++){ using(var b=B(i%2==0?"22335c":"ead9ac")) g.FillPie(b,60+i*49,378,49,44,0,180); }
    for(int i=0;i<8;i++) Rect(i%2==0?"b8371f":"ead9ac",84+i*43,412,43,150); Blob("1a1418",0.2f,215,562,222,470,256,430,290,470,297,562);
    Line("1a1418",4,256,150,256,108); Poly("c8472c",256,108,306,122,256,136);
    Poly("1a1418",222,562,230,512,248,498,264,498,282,512,290,562); Oval("ead9ac",256,481,13,17); Oval("c8472c",256,484,4,4); Rect("1a1418",238,438,36,26); Rect("1a1418",228,461,56,6);
    Curve("1a1418",9,238,500,208,470,196,438); Curve("1a1418",9,274,500,304,470,316,438); string[] cs={"e2a52e","c8472c","3f8f86","ead9ac","e2a52e"};
    for(int i=0;i<5;i++){ double a=Math.PI*(0.12+0.19*i); Oval("1a1418",256+(float)Math.Cos(a)*88,440-(float)Math.Sin(a)*100,14,14); Oval(cs[i],256+(float)Math.Cos(a)*88,440-(float)Math.Sin(a)*100,11,11); }
    Rect("1a1418",0,562,W,206); Rect("e2a52e",0,562,W,6); TT("CIRCO","Playbill","1a1418",256,66,440,84,null,3);
    TT("MAXIMINO","Playbill","e2a52e",256,622,460,84,"b8371f",3); T("FIERAS · TRAPECIO · PAYASOS · MALABARES","Tw Cen MT Condensed","ead9ac",256,692,440,24); T("DOS FUNCIONES DIARIAS","Tw Cen MT Condensed","c8472c",256,732,300,24); }
  static void cine(){ Grad("0b1420","27485a",0,0,W,560,90); Poly("e8cf86",392,214,-40,60,-40,250); Poly("c9a85c",392,214,-40,120,-40,190);
    Poly("0a0d12",368,560,380,236,406,236,420,560); Rect("8e2a22",372,300,42,40); Rect("8e2a22",369,400,48,44); Rect("0a0d12",372,226,42,10); Rect("f4e2a4",381,200,24,26); Poly("0a0d12",374,200,393,178,412,200);
    Rect("0d1c26",0,500,W,120); for(int i=0;i<16;i++) Line("3f6f7c",2,rnd.Next(0,420),505+i*6,rnd.Next(60,512),505+i*6);
    Blob("06080b",0.25f,60,640,70,470,96,400,150,372,176,352,180,330,232,330,238,352,262,372,316,400,342,480,352,640);
    Blob("06080b",0.6f,176,330,172,290,190,256,214,250,238,262,246,296,238,336); Blob("06080b",0.35f,120,292,150,280,176,276,178,236,196,212,226,212,246,226,252,268,290,276,308,290,260,300,170,302);
    Blob("c9a85c",0.4f,176,300,174,318,182,334,188,328,184,300); Curve("c9a85c",4,180,344,140,384,92,412,74,470); Rect("8e2a22",178,266,74,8); Curve("e8cf86",3,176,320,158,324,146,322); Curve("9aa7a4",2,144,320,136,300,146,286,136,262);
    Rect("0a0d12",0,560,W,208); TT("LA SOMBRA","Bernard MT Condensed","e8cf86",256,606,450,62,"8e2a22",2); TT("DEL PUERTO","Bernard MT Condensed","c8452f",256,676,450,56,null,2);
    T("ELVIRA CANO · TOMÁS LEDESMA","Gill Sans MT","b9b39c",256,726,400,17); T("PRÓXIMAMENTE EN EL CINE GLORIA","Gill Sans MT","b9b39c",256,40,400,17); }
  static void vermut(){ Rect("c4502b",0,0,W,H); Oval("e8a83a",256,330,215,215); Rays("d06a2c",256,330,215,20,0,360,0.5f); Oval("efcf7c",256,330,120,120);
    Blob("1c3324",0.25f,176,600,172,420,186,372,212,340,216,250,214,190,258,190,256,250,260,340,286,372,300,420,296,600); Rect("8e2119",212,172,48,46); Rect("e8a83a",210,214,52,8);
    Curve("4d7a58",7,186,570,184,430,200,384,220,352); Rect("ecdcb0",176,430,121,112); Rect("8e2119",176,430,121,12); Rect("8e2119",176,530,121,12); TT("HILARIO","Broadway","8e2119",236,476,106,24,null,0); T("VERMUT ROJO","Tw Cen MT","1c1a16",236,508,90,12);
    Poly("f3e3bb",318,430,462,430,392,524); Poly("9c2a16",334,452,446,452,392,522); Rect("f3e3bb",387,518,10,70); Oval("f3e3bb",392,592,46,9); Oval("66803a",386,470,17,13); Oval("c4502b",394,470,5,5); Line("3a2415",4,352,488,452,404);
    Poly("f0b84a",430,430,474,402,480,444); Rect("1c1a16",0,600,W,168); TT("DON HILARIO","Broadway","efcf7c",256,650,460,56,"8e2119",0); T("LA HORA DEL APERITIVO","Tw Cen MT","ecdcb0",256,712,400,26); TT("VERMUT","Broadway","f3e3bb",256,74,450,72,"6e1c12",0); }
  static void vacuna(){ Rect("e0d3ae",0,0,W,H); Rect("2f6a70",0,150,W,440); Rays("3b7b80",256,590,700,22,0,180,0.5f); Rect("e0d3ae",0,0,W,150);
    Blob("e9ddb9",0.15f,256,190,390,226,386,380,340,478,256,540,172,478,126,380,122,226); Blob("b8392a",0.15f,256,214,368,244,364,374,324,458,256,512,188,458,148,374,144,244);
    Rect("e9ddb9",232,270,48,170); Rect("e9ddb9",171,331,170,48);
    var st=g.Save(); g.TranslateTransform(262,372); g.RotateTransform(-40); Rect("16242a",-150,-24,250,48); Rect("dfe9e2",-145,-19,240,38); Rect("e2b04a",-60,-19,155,38); for(int i=0;i<9;i++) Rect("16242a",-130+i*24,-19,3,i%2==0?18:11); Rect("16242a",-216,-6,70,12); Rect("16242a",-224,-28,12,56); Rect("16242a",-158,-34,10,68); Poly("16242a",100,-12,124,-7,124,7,100,12); Rect("8fa3a0",122,-2.5f,96,5); g.Restore(st);
    TT("VACÚNATE","Gill Sans Ultra Bold","b8392a",256,84,440,58,null,3); Rect("16242a",0,590,W,178); T("PROTEGE A LOS TUYOS","Gill Sans MT","e9ddb9",256,634,420,34); T("DISPENSARIO MUNICIPAL · GRATUITO","Gill Sans MT","e2b04a",256,684,420,20); T("LUNES Y JUEVES DE 9 A 13 H","Gill Sans MT","e9ddb9",256,722,320,17); }
  static void toros(){ Rect("e3b24c",0,0,W,H); using(var b=B("eedaa0")) g.FillPie(b,-90,250,700,560,180,180); Oval("d99136",256,540,300,70);
    Blob("b3261c",0.55f,20,560,60,430,150,330,250,300,330,330,300,400,200,470,150,570); Blob("d8452c",0.55f,60,540,110,430,190,356,260,330,220,400,140,460,110,548); Curve("7c140f",5,110,540,170,440,290,340);
    Blob("17110f",0.22f,456,404,400,388,340,380,295,356,250,328,214,342,184,382,156,404,126,440,106,478,110,497,130,499,160,476,190,466,206,484,214,520,208,592,234,592,242,524,264,506,320,476,380,458,404,484,420,522,406,560,402,592,426,592,438,550,448,500,464,450);
    Blob("17110f",0.25f,214,478,166,520,172,566,190,566,188,530,240,506); Blob("17110f",0.25f,392,462,366,520,352,562,338,592,360,592,380,556,402,520,424,474); Curve("efe2ba",8,150,414,124,408,104,390,94,364); Curve("efe2ba",8,168,398,150,384,142,362,144,336); Oval("d8452c",140,444,5,4); Curve("17110f",6,456,410,484,432,482,490,496,524);
    Poly("e2b04a",270,344,300,286,306,290,280,348); Poly("b3261c",292,298,304,268,316,274,302,304); Rect("7c140f",0,592,W,176); TT("PLAZA DE TOROS","Rockwell","7c140f",256,58,450,46,null,2); T("DE EL RASO","Rockwell","17110f",256,112,230,26); TT("6 TOROS 6","Rockwell","eedaa0",256,646,430,60,"17110f",2);
    T("DOMINGO 14 · A LAS CINCO DE LA TARDE","Rockwell","e3b24c",256,706,430,20); T("SOL Y SOMBRA","Rockwell","eedaa0",256,740,170,15); Text("CORRIDA EXTRAORDINARIA","Rockwell",FontStyle.Bold,"b3261c",256,160,360,22,null,0); }
  static void ballet(){ Grad("16122a","47305a",0,0,W,H,90); Oval("e9d6a4",256,300,190,190); Oval("f2e6c2",256,300,166,166); for(int i=0;i<34;i++) Star("e9d6a4",rnd.Next(20,492),rnd.Next(20,560),rnd.Next(2,6),0.35f,4);
    Poly("0e0b1a",0,0,96,0,60,200,84,420,40,600,0,600); Poly("0e0b1a",W,0,W-96,0,W-60,200,W-84,420,W-40,600,W,600); Curve("6c2440",10,70,0,40,200,62,420,20,600); Curve("6c2440",10,W-70,0,W-40,200,W-62,420,W-20,600);
    string k="1a1024"; Oval(k,250,190,17,21); Oval(k,254,166,10,9); Blob(k,0.4f,244,206,256,206,258,226,282,238,276,290,262,322,238,322,232,290,224,238,244,226);
    Curve(k,10,278,240,318,206,322,150,296,104); Curve(k,10,230,240,184,256,140,240,104,206); Blob("8d3a56",0.35f,238,314,264,314,330,330,392,362,330,370,256,378,176,370,118,358,176,330); Blob("c26a80",0.35f,238,314,264,314,310,330,352,348,256,358,164,346,190,330);
    Blob(k,0.3f,244,360,266,360,264,450,262,520,268,566,258,590,252,566,250,520,244,450); Blob(k,0.3f,262,356,290,366,360,412,424,424,430,430,360,430,290,398,256,380);
    Rect("0e0b1a",0,596,W,172); TT("BALLET","Castellar","e9d6a4",256,640,420,52,"8d3a56",10); T("TEATRO GLORIA","Perpetua Titling MT","c98a92",256,696,360,26); T("TEMPORADA DE INVIERNO","Perpetua Titling MT","e9d6a4",256,734,330,15); }
  static void tren(){ Grad("d98a3a","edcf8c",0,0,W,560,90); Rays("e8b45a",256,350,700,26,0,180,0.5f); Poly("3a4a4e",0,470,120,380,230,440,340,360,512,460,512,600,0,600); Rect("8a6236",0,520,W,248);
    Poly("5b4024",150,768,240,520,272,520,362,768); Line("2a2018",7,176,768,246,520); Line("2a2018",7,336,768,266,520); for(int i=0;i<8;i++){ float y=530+i*i*4.4f, k=(y-520)/248f; Rect("2a2018",250-86*k-14*k,y,12+172*k+28*k,3+6*k); }
    Blob("d8cdb0",0.6f,250,170,230,120,270,80,340,84,400,50,470,70,512,40,512,120,440,134,380,120,320,140,290,176); Rect("15191c",244,166,26,46);
    Blob("15191c",0.25f,130,600,118,420,136,290,186,222,256,204,326,222,376,290,394,420,382,600); Oval("8e2a20",256,340,96,96); Oval("15191c",256,340,82,82); Ring("d9a440",5,256,340,62); Oval("f7e6b0",256,340,30,30); Rays("d9a440",256,340,58,12,0,360,0.25f); Oval("f7e6b0",256,340,30,30);
    Rect("d9a440",118,452,276,8); Rect("8e2a20",124,462,264,70); T("LEVANTE","Broadway","f0dca6",256,498,220,34); Poly("15191c",112,532,400,532,372,612,140,612); for(int i=0;i<9;i++) Line("d9a440",4,140+i*29,536,158+i*24.5f,608); Oval("f7e6b0",156,420,17,17); Oval("f7e6b0",356,420,17,17);
    Rect("15191c",0,636,W,132); TT("LEVANTE EXPRESO","Broadway","f0dca6",256,676,470,44,"8e2a20",0); T("DE LA HUERTA AL MAR EN TRES HORAS","Tw Cen MT","d9a440",256,732,420,20); T("FERROCARRILES DEL SURESTE","Tw Cen MT","5b2418",256,36,430,24); }
  static void balneario(){ Grad("3e9aa2","b9dcc4",0,0,W,330,90); Oval("f3dc94",400,110,56,56); Rays("7fbdb4",400,110,520,30,0,360,0.4f); Oval("f6e6ac",400,110,54,54); Rect("1f6f80",0,300,W,190); for(int i=0;i<14;i++) Curve("7fc0bd",3,rnd.Next(-30,380),312+i*12,rnd.Next(100,300),308+i*12,rnd.Next(300,540),314+i*12);
    for(int i=0;i<9;i++) Rect("5a3a22",40+i*30,296,6,70); Rect("e9ddb9",30,284,262,14); Rect("d8452c",30,278,262,6); for(int i=0;i<3;i++){ float x=44+i*80; Rect("f0e6c4",x,216,70,64); Poly("d8452c",x-6,216,x+35,176,x+76,216); Rect("2b5a66",x+12,236,16,44); Rect("2b5a66",x+42,236,16,24); }
    Line("5a3a22",3,159,176,159,136); Poly("e2a52e",159,136,196,146,159,156); Poly("f3efe0",420,300,420,210,470,300); Poly("e2a52e",414,300,414,226,384,300); Poly("8e2a20",374,302,480,302,466,318,388,318);
    Blob("ecd094",0.4f,-40,480,120,462,300,476,560,452,560,640,-40,640); var st=g.Save(); g.TranslateTransform(150,560); g.RotateTransform(-16); Line("5a3a22",7,0,-130,0,40); for(int i=0;i<6;i++) using(var b=B(i%2==0?"d8452c":"f3efe0")) g.FillPie(b,-128,-200,256,180,180+i*30,30); g.Restore(st);
    Blob("c98258",0.45f,250,560,268,528,300,520,322,532,392,542,440,520,462,556,470,556,452,506,436,502,392,522,330,508,312,500,284,504,250,530,232,558); Blob("1f3f6a",0.4f,276,528,300,508,344,516,366,532,340,544,300,540); Oval("c98258",272,488,17,20); Blob("d8452c",0.5f,252,488,262,466,284,466,292,484,272,478); Oval("e2a52e",268,588,250,3);
    Rect("1d4c5c",0,618,W,150); TT("BALNEARIO","Broadway","f6e6ac",256,660,450,48,"d8452c",0); T("DEL MAR MENOR","Tw Cen MT","f3efe0",256,708,380,30); T("BAÑOS DE LODO · SALUD Y REPOSO","Tw Cen MT","e2a52e",256,744,350,16); }
  static void alcalde(){ Rect("a32a1e",0,0,W,H); Rays("c64a2a",256,420,800,28,0,360,0.5f); Oval("e2b04a",256,270,176,176); Oval("f0dca6",256,270,158,158);
    Blob("16130f",0.2f,60,600,80,470,130,426,206,400,218,360,294,360,306,400,382,426,432,470,452,600); Blob("16130f",0.55f,206,350,196,280,206,220,256,198,306,220,316,280,306,350,256,386); Blob("c98a4a",0.4f,256,216,300,232,306,290,296,340,262,374,258,340,276,320,262,300,266,262);
    Poly("16130f",266,264,298,258,298,264,268,271); Curve("16130f",9,262,318,282,314,300,322); Poly("16130f",190,240,196,196,216,170,296,170,316,196,322,240); Rect("16130f",176,232,162,13); Rect("a32a1e",196,220,122,12); Poly("f0dca6",256,392,222,412,248,470,256,440,264,470,290,412); Poly("a32a1e",250,420,262,420,268,500,256,520,244,500); Star("e2b04a",356,480,20,0.45f,5);
    for(int i=0;i<13;i++){ float h=20+((i*37)%50); Rect("6e160f",i*40,600-h,38,h); Rect("e2b04a",i*40+10,606-h,5,7); Rect("e2b04a",i*40+22,614-h,5,7);} Rect("16130f",0,596,W,172); Rect("e2b04a",0,596,W,6); TT("EL ALCALDE","Rockwell Extra Bold","f0dca6",256,644,450,50,"a32a1e",0); T("VELA POR EL RASO","Rockwell","e2b04a",256,704,400,32); T("ORDEN · AGUA · LUZ","Rockwell","f0dca6",256,744,260,16); }
  static void aereo(){ Grad("c8d9c4","6da0a4",0,0,W,600,90); Blob("e9ecd6",0.6f,-20,430,60,390,120,410,190,370,260,400,330,390,400,420,540,400,540,480,-20,480); Blob("dfe4cc",0.6f,-20,500,90,470,200,490,320,460,540,490,540,560,-20,560);
    for(int i=0;i<3;i++){ var st=g.Save(); g.TranslateTransform(new float[]{270,110,400}[i],new float[]{290,170,140}[i]); g.RotateTransform(-22); float k=new float[]{1.25f,0.45f,0.4f}[i]; g.ScaleTransform(k,k);
      Curve("f3efe0",10/k*0.5f,-120,8,-260,30,-420,20); Blob("8e2a20",0.4f,-60,-8,-10,-120,16,-126,34,-112,30,-10); Blob("1b2d3c",0.35f,-140,2,-60,-18,60,-24,110,-14,122,0,110,14,60,20,-60,14); Blob("c8452c",0.4f,-50,8,-40,132,-14,140,8,128,44,10); Blob("c8452c",0.3f,-142,4,-166,-44,-146,-48,-104,-8); Blob("8e2a20",0.3f,-140,4,-152,34,-134,38,-108,8); Blob("d6e4dc",0.4f,16,-20,30,-36,54,-34,62,-20); Oval("e2b04a",116,0,8,12); Oval("f3efe0",124,0,4,64); Oval("f0dca6",-14,74,18,20); Star("1b2d3c",-14,74,16,0.45f,5); g.Restore(st); }
    Poly("8a7a44",0,560,512,530,512,620,0,620); Rect("1b2d3c",0,600,W,168); TT("FESTIVAL AÉREO","Broadway","f0dca6",256,650,460,48,"c8452c",0); T("AEROCLUB DEL SURESTE · AERÓDROMO DE LA RIBERA","Gill Sans MT","c8d9c4",256,704,440,18); T("ACROBACIAS · BAUTISMOS DEL AIRE","Gill Sans MT","e2b04a",256,738,380,16); T("¡TODOS AL CIELO!","Tw Cen MT","1b2d3c",256,44,320,34); }
  static void naranjas(){ Rect("1d3a2a",0,0,W,H); Rays("27503a",256,330,700,24,0,360,0.5f); float[] xs={170,340,256,120,398},ys={300,290,420,430,430},rs={96,100,112,76,78}; for(int i=0;i<5;i++){ Oval("a34a12",xs[i]+5,ys[i]+6,rs[i],rs[i]); Oval("dd7a1e",xs[i],ys[i],rs[i],rs[i]); Oval("eb9a35",xs[i]-rs[i]*0.22f,ys[i]-rs[i]*0.22f,rs[i]*0.62f,rs[i]*0.60f); Oval("f4bd62",xs[i]-rs[i]*0.36f,ys[i]-rs[i]*0.38f,rs[i]*0.20f,rs[i]*0.16f); Star("5c3a14",xs[i]+rs[i]*0.2f,ys[i]-rs[i]*0.55f,8,0.5f,5); }
    float[] L={150,205,-150,340,195,-35,256,190,-90,90,340,-160,430,345,-20}; for(int i=0;i<5;i++){ var st=g.Save(); g.TranslateTransform(L[3*i],L[3*i+1]); g.RotateTransform(L[3*i+2]); Blob("4f8a4a",0.45f,0,0,40,-24,100,-14,128,4,96,22,40,22); Curve("a8c878",3,4,2,60,2,118,4); g.Restore(st); }
    for(int i=0;i<3;i++){ float x=new float[]{84,428,262}[i],y=new float[]{230,228,250}[i]; for(int j=0;j<5;j++){ double a=j*Math.PI*0.4; Oval("f3efe0",x+(float)Math.Cos(a)*15,y+(float)Math.Sin(a)*15,11,11);} Oval("e2b04a",x,y,7,7); }
    Rect("f0dfae",0,560,W,208); Rect("dd7a1e",0,560,W,10); TT("NARANJAS","Cooper Black","b8481a",256,624,450,62,null,4); T("DE LA HUERTA DE MURCIA","Tw Cen MT","1d3a2a",256,690,430,28); T("COOPERATIVA DE EL RASO","Tw Cen MT","1d3a2a",256,732,320,18); TT("DULCES COMO EL SOL","Brush Script MT","f0dfae",256,86,420,46,null,0); }
  // --- Tanques i tauler ---
  static void tanca_mar(){ Grad("e08a3c","f3d48a",0,0,W,200,90); Oval("f8ecb8",560,170,88,88); Rays("eeb35c",560,170,700,30,0,180,0.45f); Oval("f8ecb8",560,170,84,84); Rect("1f6f80",0,196,W,110); for(int i=0;i<11;i++) Line("f3d48a",3,560-70+i*4+rnd.Next(-30,10),206+i*9,560+70-i*4+rnd.Next(-10,30),206+i*9);
    Blob("ecd094",0.4f,-40,290,200,272,480,300,820,276,820,400,-40,400); Curve("5a3a22",12,690,310,676,240,690,170,712,120); for(int i=0;i<7;i++){ double a=Math.PI*(-0.1+0.2*i); Curve("2c5a38",11,712,120,712+(float)Math.Cos(a)*52,104-(float)Math.Sin(a)*34,712+(float)Math.Cos(a)*88,128-(float)Math.Sin(a)*26); }
    TT("MAR MENOR","Broadway","f8ecb8",250,92,430,74,"8e2a20",0); T("SOL, SAL Y DESCANSO","Tw Cen MT","5a1f16",250,160,400,30); Rect("8e2a20",0,322,W,62); T("PLAYA DE EL RASO · A 4 KM","Tw Cen MT","f8ecb8",384,354,600,32); }
  static void tanca_vermut(){ Rect("8e2119",0,0,W,H); Oval("e8a83a",610,190,170,170); Rays("d06a2c",610,190,170,18,0,360,0.5f); Blob("1c3324",0.25f,566,384,564,240,574,206,594,180,596,110,594,60,628,60,626,110,628,180,648,206,658,240,656,384); Rect("c4502b",592,44,38,34); Rect("ecdcb0",566,240,91,84); TT("HILARIO","Broadway","8e2119",611,282,82,20,null,0);
    Poly("f3e3bb",674,250,752,250,713,304); Poly("c4502b",684,264,742,264,713,302); Rect("f3e3bb",710,300,6,60); Oval("f3e3bb",713,364,28,6); TT("VERMUT","Broadway","f3e3bb",230,76,380,56,null,0); TT("DON HILARIO","Broadway","efcf7c",230,176,420,72,"3d0f0b",0); T("¿Y USTED, YA TOMÓ EL SUYO?","Tw Cen MT","f3e3bb",230,280,400,28); Line("e8a83a",4,40,326,420,326); }

  // Paper vell: tint groguenc, taques, plecs, gra i vores gastades.
  static void Age(Bitmap bmp, float amount, bool folds){
    int w=bmp.Width,h=bmp.Height; int gx=w/48+3, gy=h/48+3; var n=new float[gx,gy]; for(int i=0;i<gx;i++) for(int j=0;j<gy;j++) n[i,j]=(float)rnd.NextDouble();
    var d=bmp.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadWrite,PixelFormat.Format24bppRgb); var px=new byte[d.Stride*h]; System.Runtime.InteropServices.Marshal.Copy(d.Scan0,px,0,px.Length);
    float[] fx={0.5f}, fy={0.333f,0.667f};
    for(int y=0;y<h;y++) for(int x=0;x<w;x++){ int i=y*d.Stride+x*3; float u=x/48f,v=y/48f; int a=(int)u,b=(int)v; u-=a; v-=b; u=u*u*(3-2*u); v=v*v*(3-2*v);
      float s=(n[a,b]*(1-u)+n[a+1,b]*u)*(1-v)+(n[a,b+1]*(1-u)+n[a+1,b+1]*u)*v; float edge=Math.Min(Math.Min(x,w-1-x),Math.Min(y,h-1-y)); float e=(float)Math.Exp(-edge/(10+26*s));
      float mix=amount*(0.10f+0.32f*s*s+0.50f*e); float k=1-0.10f*s-0.22f*e+(float)(rnd.NextDouble()-0.5)*0.045f;
      if(folds){ foreach(float f in fx){ float q=Math.Abs(x-f*w); if(q<1.4f) { mix+=0.35f*(0.4f+s); } else if(q<7) k-=0.05f*(1-q/7); } foreach(float f in fy){ float q=Math.Abs(y-f*h); if(q<1.4f) { mix+=0.35f*(0.4f+s); } else if(q<7) k-=0.05f*(1-q/7); } }
      float R=px[i+2],G=px[i+1],Bl=px[i]; float grey=(R+G+Bl)/3; R=R*0.90f+grey*0.10f; G=G*0.90f+grey*0.10f; Bl=Bl*0.90f+grey*0.10f;
      R=(R*(1-mix)+176*mix)*k; G=(G*(1-mix)+146*mix)*k; Bl=(Bl*(1-mix)+100*mix)*k; px[i+2]=(byte)Math.Max(0,Math.Min(255,R)); px[i+1]=(byte)Math.Max(0,Math.Min(255,G)); px[i]=(byte)Math.Max(0,Math.Min(255,Bl)); }
    System.Runtime.InteropServices.Marshal.Copy(px,0,d.Scan0,px.Length); bmp.UnlockBits(d); }
  public static void Make(string name, string dir){
    bool wide=name.StartsWith("tanca"); W=wide?768:512; H=wide?384:768; rnd=new Random(name.GetHashCode()&0xffff);
    using(var bmp=new Bitmap(W,H,PixelFormat.Format24bppRgb)){ g=Graphics.FromImage(bmp); g.SmoothingMode=SmoothingMode.AntiAlias;
      typeof(Cartell).GetMethod(name,System.Reflection.BindingFlags.Static|System.Reflection.BindingFlags.NonPublic).Invoke(null,null);
      if(!wide){ using(var p=new Pen(C("eadfbe"),20)) g.DrawRectangle(p,0,0,W,H); }
      g.Dispose(); Age(bmp,wide?0.7f:0.8f,!wide);
      ImageCodecInfo enc=null; foreach(var c in ImageCodecInfo.GetImageEncoders()) if(c.MimeType=="image/jpeg") enc=c;
      for(long q=88;q>30;q-=8){ var ep=new EncoderParameters(1); ep.Param[0]=new EncoderParameter(System.Drawing.Imaging.Encoder.Quality,q); string f=System.IO.Path.Combine(dir,"cartell_"+name+".jpg"); bmp.Save(f,enc,ep); if(new System.IO.FileInfo(f).Length<148000) break; } } }
}
'@
$all = 'feria','circo','cine','vermut','vacuna','toros','ballet','tren','balneario','alcalde','aereo','naranjas','tanca_mar','tanca_vermut'
foreach ($n in $(if ($args.Count) { $args } else { $all })) { [Cartell]::Make($n, $out) }
Get-ChildItem $out -Filter 'cartell_*.jpg' | ForEach-Object { '{0} {1} KB' -f $_.Name, [int]($_.Length / 1KB) }
