"""Bake branch cutouts and matching distant silhouettes, rooted at bottom center."""
from PIL import Image,ImageDraw
from math import sin,cos,pi
from random import Random
from pathlib import Path
r=Random(431)
u=r.uniform
out=Path(__file__).resolve().parents[1]/'art'
def new():
 global pic,pen
 pic=Image.new('RGBA',(1024,1024))
 pen=ImageDraw.Draw(pic)
def save(name):
 pic.save(out/(name+'.png'))
def tone(col,f):
 return tuple(min(255,int(x*f)) for x in col)
def twig(a,b,w):
 pen.line([a,b],(93,69,44),max(1,int(w)))
def blade(x,y,dx,dy,w,col):
 t=w/max(.01,(dx*dx+dy*dy)**.5)
 a=(x+dx*.42+dy*t,y+dy*.42-dx*t)
 b=(x+dx*.46-dy*t,y+dy*.46+dx*t)
 end=(x+dx,y+dy)
 pen.polygon([(x,y),a,end,b],col)
 pen.polygon([(x,y),a,end],tone(col,1.18))
def spray(x,y,dx,dy,n,col):
 for k in range(n):
  t=k/n
  a=x+dx*t
  b=y+dy*t
  for s in [-1,1]:
   blade(a,b,(dx+dy*s*1.6)*.13,(dy-dx*s*1.6)*.13,1.35,tone(col,u(.6,1.4)))
for mode in ['fir','fern','frond']:
 new()
 for i in range(95):
  t=i/95
  x=511+8*sin(7*t)
  y=994-940*t
  twig((x,y+11),(x,y-10),14-11*t)
  for side in [-1,1]:
   length=(sin(pi*t)**.52)*(465-100*t)*u(.68,1.)
   dx=length*side
   dy=-length*(.24+.62*t)+u(-16,16)
   c=tone({'fir':(55,99,72),'fern':(98,142,45),'frond':(88,123,43)}[mode],u(.68,1.26)*(.83+.26*t))
   if mode=='frond':
    if i%2:continue
    blade(x,y,dx,dy,u(7,15),c)
   elif mode=='fern':
    if i%4:continue
    twig((x,y),(x+dx,y+dy),3)
    for j in range(21):
     f=j/21
     for s in [-1,1]:
      blade(x+dx*f,y+dy*f,(dx+dy*s)*.104,(dy-dx*s)*.104,7*(1-f*.6),tone(c,u(.85,1.13)))
   elif i%6==0:
    twig((x,y),(x+dx,y+dy),5)
    for j in range(10):
     f=j/10
     for s in [-1,1]:
      spray(x+dx*f,y+dy*f,(dx+dy*s)*u(.09,.2),(dy-dx*s)*u(.09,.2),12,tone(c,u(.7,1.2)))
 save(mode)
new()
for i in range(24):
 t=i/24
 x=510+u(-14,14)
 y=984-t*854
 twig((x,y+45),(512,y-41),15-11*t)
 dx=(-1)**i*u(180,395)*(1-t*.48)
 dy=-u(80,220)*(1-t*.54)
 twig((x,y),(x+dx,y+dy),5)
 for j in range(9):
  a=x+dx*j/9
  b=y+dy*j/9
  m=a+u(-60,60)
  n=b+u(-90,70)
  twig((a,b),(m,n),2)
  for k in range(6):
   angle=u(0,6.28)
   d=u(24,54)
   blade(m,n,sin(angle)*d,cos(angle)*d,d*.29,tone((97,135,54),u(.46,1.32)*(.78+.35*t)))
save("aspen")
for pine in (True,False):
 new()
 twig((512,1024),(512,75 if pine else 380),26)
 for j in range(240):
  t=j/240
  x=512
  y=825-745*t if pine else 580-400*t
  dx=sin(j*2.4)*u(.38,1.)*((1-t)*394+22 if pine else 386-120*t)
  dy=70-120*t if pine else -u(44,122)
  twig((x,y),(x+dx,y+dy),6)
  for k in range(100):
   f=u(.11,1.)
   a=x+dx*f+u(-29,29)
   b=y+dy*f+u(-32,31)
   c=tone((44,83,62) if pine else (87,121,43),u(.52,1.34)*(.78+.35*t))
   blade(a,b,u(-36,36),u(-43,48),u(5,17),c)
 save('ridge_fir' if pine else 'ridge_aspen')
# Broad, veined garden leaves with scattered flowers.
new()
for i in range(170):
 x=u(90,930)
 y=u(126,820)
 twig((512,1005),(x,y),6)
 for j in range(6):
  a=u(0,2*pi)
  blade(x,y,70*sin(a),94*cos(a),25,tone((67,118,39),u(.53,1.18)))
 if i%4==0:
  for j in range(5):
   a=j*2*pi/5
   blade(x,y,39*sin(a),39*cos(a),15, (249,98,58) if i%3 else (255,217,125))
  pen.ellipse((x-7,y-7,x+7,y+7),fill=(254,177,40))
save("blossom")
