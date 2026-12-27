from PIL import Image, ImageDraw
import math
S=2048
def hexc(h):h=h.lstrip('#');return tuple(int(h[i:i+2],16) for i in (0,2,4))
CREAM=hexc('#fbf1e2');MUST=hexc('#e3b25a')
def bg():
    w=256;img=Image.new('RGB',(w,w));px=img.load();c1,c2=hexc('#2c221c'),hexc('#0e0b09')
    for y in range(w):
        for x in range(w):
            d=min(1,math.hypot(x/w-.3,y/w-.25)/1.1);px[x,y]=tuple(int(c1[i]+(c2[i]-c1[i])*d) for i in range(3))
    return img.resize((S,S),Image.BICUBIC)
def mark(img,scale):
    d=ImageDraw.Draw(img)
    # geometry in unit coords (relative to mark box), then center
    R=640;W=230;cx,cy=-60,-40
    pts=[(40,330),(330,620),(880,20)];hw=115
    xs=[cx-R-W/2,cx+R+W/2]+[p[0]-hw for p in pts]+[p[0]+hw for p in pts]
    ys=[cy-R-W/2,cy+R+W/2]+[p[1]-hw for p in pts]+[p[1]+hw for p in pts]
    bw=max(xs)-min(xs);bh=max(ys)-min(ys);ox=-(min(xs)+bw/2);oy=-(min(ys)+bh/2)
    k=scale*S/max(bw,bh);T=lambda x,y:(S/2+(x+ox)*k,S/2+(y+oy)*k)
    x0,y0=T(cx-R,cy-R);x1,y1=T(cx+R,cy+R);d.ellipse((x0,y0,x1,y1),outline=CREAM,width=int(W*k))
    P=[T(*p) for p in pts];d.line(P,fill=MUST,width=int(2*hw*k),joint='curve')
    for p in (P[0],P[-1]):d.ellipse((p[0]-hw*k,p[1]-hw*k,p[0]+hw*k,p[1]+hw*k),fill=MUST)
    return img
std=mark(bg(),0.78); mask=mark(bg(),0.60)
for n,sz,src in [('icon-512.png',512,std),('icon-192.png',192,std),('apple-touch-icon.png',180,std),('icon-maskable-512.png',512,mask),('favicon-32.png',32,std),('logo-96.png',96,std)]:
    src.resize((sz,sz),Image.LANCZOS).save(n)
# preview
pv=Image.new('RGB',(900,420),'#101014');d=ImageDraw.Draw(pv)
for i,(n,s) in enumerate([('icon-512.png',300),('icon-maskable-512.png',300)]):
    im=Image.open(n).resize((s,s),Image.LANCZOS);m=Image.new('L',(s,s),0)
    (ImageDraw.Draw(m).rounded_rectangle((0,0,s-1,s-1),radius=int(s*.225),fill=255) if i==0 else ImageDraw.Draw(m).ellipse((0,0,s-1,s-1),fill=255))
    pv.paste(im,(80+i*420,60),m)
pv.save('preview.png')
