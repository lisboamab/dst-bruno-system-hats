"""Arte original: caveira com chapéu de minerador. Uso: gerar_icone.py <pasta do mod> <pasta workshop>"""
import sys, io, struct, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
MOD, WS = sys.argv[1:3]; random.seed(3)
INK=(24,20,18); OSSO=(238,232,216); N=1024
def tremido(p,a=5,passo=16):
    o=[]
    for (x0,y0),(x1,y1) in zip(p,p[1:]+p[:1]):
        n=max(1,int(math.hypot(x1-x0,y1-y0)/passo)); o+=[(x0+(x1-x0)*i/n+random.uniform(-a,a),y0+(y1-y0)*i/n+random.uniform(-a,a)) for i in range(n)]
    return o
def forma(d,p,cor,l=16,a=5):
    q=tremido(p,a); d.polygon(q,fill=cor); d.line(q+q[:2],fill=INK,width=l,joint="curve")
def elipse(cx,cy,rx,ry,g=0,n=40):
    g=math.radians(g); return [(cx+rx*math.cos(t)*math.cos(g)-ry*math.sin(t)*math.sin(g),cy+rx*math.cos(t)*math.sin(g)+ry*math.sin(t)*math.cos(g)) for t in (2*math.pi*i/n for i in range(n))]
def cena(texto):
    im=Image.new("RGBA",(N,N),(58,66,56,255)); br=Image.new("RGBA",(N,N)); b=ImageDraw.Draw(br)
    b.ellipse([232,-60,792,500],fill=(236,240,150,190)); im.alpha_composite(br.filter(ImageFilter.GaussianBlur(90)))
    c=Image.new("RGBA",(N,N)); d=ImageDraw.Draw(c)
    forma(d,[(290,360),(734,360),(770,560),(700,690),(660,700),(650,800),(374,800),(364,700),(324,690),(254,560)],OSSO)
    forma(d,elipse(405,570,72,88,12),INK,8); forma(d,elipse(619,570,72,88,-12),INK,8)
    forma(d,[(512,640),(545,700),(479,700)],INK,6,3)
    for x in range(420,640,46): d.line([(x,735),(x+random.uniform(-5,5),795)],fill=INK,width=12)
    forma(d,[(290,400),(310,235),(420,150),(604,150),(714,235),(734,400)],(176,140,66))
    forma(d,[(190,400),(834,400),(880,455),(144,455)],(140,104,48))
    forma(d,elipse(512,280,92,92),(90,72,50)); forma(d,elipse(512,280,60,60),(250,252,196),8,3)
    if texto:
        c=c.resize((800,800),Image.LANCZOS); im.alpha_composite(c,(112,-60)); d=ImageDraw.Draw(im); F="/mnt/c/Windows/Fonts/georgiab.ttf"
        for t,y,s in (("Morreu, mas",690,118),("Passa Bem",810,132),("Bruno System Hats",930,74)):
            d.text((512,y),t,font=ImageFont.truetype(F,s),fill=OSSO,anchor="mm",stroke_width=8,stroke_fill=INK)
    else: im.alpha_composite(c,(0,40))
    return im.convert("RGB").resize((512,512),Image.LANCZOS)
cena(True).save(WS+"/preview.jpg",quality=90)
ic=cena(False); ic.save(WS+"/icone.png"); base=ic.convert("RGBA").transpose(Image.FLIP_TOP_BOTTOM); mips=[]
for i in range(8):
    n=128>>i; b=io.BytesIO(); base.resize((max(n,4),)*2,Image.LANCZOS).save(b,"DDS",pixel_format="DXT5"); mips.append((n,b.getvalue()[128:]))
with open(MOD+"/modicon.tex","wb") as f:
    f.write(b"KTEX"+struct.pack("<I",0xFFF10220))
    for n,x in mips: f.write(struct.pack("<HHHI",n,n,0,len(x)))
    for _,x in mips: f.write(x)
open(MOD+"/modicon.xml","w").write('<Atlas><Texture filename="modicon.tex" /><Elements><Element name="modicon.tex" u1="0.00390625" u2="0.99609375" v1="0.00390625" v2="0.99609375" /></Elements></Atlas>\n')
