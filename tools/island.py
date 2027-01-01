"""Bake Solana Coast. Coordinates are metres east and south."""
import json, numpy as np
from scipy.interpolate import CubicSpline
from scipy.ndimage import gaussian_filter,zoom,label
from scipy.spatial import cKDTree
rng=np.random.default_rng(8510)
def curve(points,step,loop=False):
 a=np.array(points)
 d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(a,axis=0),axis=1))]
 c=CubicSpline(d,a,bc_type='periodic' if loop else 'natural')
 return c(np.linspace(0,d[-1],int(d[-1]/step)+1))

hubs=np.array([(0,500),(-480,-430),(-940,-1060),(1280,-580),(-1180,-1700),(1230,-1540),(-720,-2450),(-1400,-350),(1510,360)])
z,x=np.mgrid[-3288:809:4,-2048:2049:4]
def noise(n):
 return zoom(rng.normal(size=(n,n)),1025/n)
def smooth(t):
 t=np.clip(t,0,1)
 return t*t*(3-2*t)
def shape(cx,cz,w,d):
 a,b=(x-cx)/w,(z-cz)/d
 phase=np.arctan2(b,a)
 return (1-np.hypot(a,b)+.055*np.sin(phase*5)+.034*np.cos(phase*9))*min(w,d)
main=shape(-720,-1220,1120,1760)
east=shape(1270,-1200,610,1210)
atoll=shape(1510,365,239,205)
margin=np.maximum.reduce([main,east,atoll])+noise(46)*7
flat=1-smooth((np.abs(x)-74)/150)
margin=margin*(1-flat*smooth((z-180)/240))+(558-z)*.36*flat*smooth((z-180)/240)
# Stabilize coast at ports, bridge footings and runway ends.
def rect(cx,cz,w,d):return np.minimum(w-abs(x-cx),d-abs(z-cz))
for r in [(-1400,-350,145,375),(1280,-580,164,370),(-1180,-1700,200,200),(-120,40,300,248)]:
 margin=np.maximum(margin,gaussian_filter(rect(*r).astype(float),10)+27)
margin=np.maximum(margin,shape(-122,192,398,268))
margin=gaussian_filter(margin,4)
for bz in [-600,-1560]:
 for cx in [-250,1220]:margin=np.maximum(margin,rect(cx,bz,350,130))
lines=[
(0,[(0,542),(0,-600)]),
(0,[(-1290,-600),(1230,-600)]),(0,[(-1410,-1560),(1500,-1560)]),
(0,[(-1200,-600),(-1100,-1020),(-1240,-1310),(-1200,-1560),(-1200,-1880),(-950,-2120),(-720,-2450),(-350,-2320),(-240,-1940),(-240,-1560)]),
(0,[(-960,-600),(-960,-1560)]),(0,[(-240,-600),(-240,-1560)]),
(0,[(-1160,-1080),(0,-1080)]),(0,[(0,-600),(0,-1560)]),
(0,[(960,-600),(960,-1560),(1140,-1900),(1270,-2040),(1460,-1730),(1500,-1560),(1570,-1070),(1530,-600),(1410,-235),(1050,-224),(960,-600)]),
(0,[(960,-1080),(1570,-1080)]),(0,[(1200,-600),(1200,-1560)]),
(1,[(-960,-1080),(-650,-1170),(-535,-1430),(-480,-1560),(-430,-1780),(-700,-1990),(-950,-2120)]),
(2,[(-960,-600),(-970,-390),(-711,-168),(-480,-120)]),
(3,[(0,360),(-212,348),(-240,120)]),
(4,[(0,542),(0,550)]),
(1,[(1430,475),(1560,395),(1635,320),(1510,266),(1360,335),(1430,475)])]
lines.extend([
 (0,[(-720,-120),(-687,77),(-515,211),(-325,211),(-240,120)]),
 (0,[(-960,-390),(-1120,-300),(-1185,-136),(-1280,-90)]),
 (0,[(-1410,-1560),(-1580,-1310),(-1580,-971),(-1500,-747),(-1290,-600)]),
 (0,[(-240,120),(-106,214),(0,240),(108,181),(120,120)]),
 (0,[(960,-1080),(884,-1240),(960,-1560)]),
 (2,[(-960,-1080),(-856,-928),(-601,-900),(-440,-822),(-360,-600)])])
for u in [-720,-600,-480,-360,-240,-120,120]:
 lines.append((0,[(u,-600),(u,120 if u>=-240 else -120)]))
for v in [-480,-360,-240,-120,0,120]:
 lines.append((0,[(-720 if v<0 else -240,v),(120,v)]))
signals=[[u,v] for u in range(-720,121,120) for v in range(-600,121,120) if u>=-240 or v<0]
signals.extend([[u,v] for u in [-960,-240,0,960,1200] for v in [-1080,-1560]])
paths=[];samples=[];types=[]
for m,line in lines:
 p=curve([hubs[a] if isinstance(a,int) else a for a in line],.32)
 samples.append(p)
 types.extend([m]*len(p))
 paths.append([m,np.vstack([p[:-1:16],p[-1]]).round(3).tolist()])
tree=cKDTree(np.vstack(samples))
types=np.array(types)
# One metre texels, densely sampled curve distances with enough range for placement.
road=np.empty((4097,4097,2),np.uint8)
for j in range(0,4097,128):
 v,u=np.mgrid[j:min(j+128,4097),:4097]
 d,id=tree.query(np.stack([u-2048,v-3288],-1),distance_upper_bound=43,workers=3)
 road[j:j+128,:,0]=np.minimum(255,np.round(d*6)).astype('u1')
 road[j:j+128,:,1]=types[np.minimum(len(types)-1,id)]*51
road.tofile('terrain/roads.bin')
dist=road[::4,::4,0]/6.

hill=10+noise(12)*3+noise(22)*2+noise(44)*.65
h=np.maximum(5,hill)+smooth((-z-1310)/940)*(94+noise(12)*28+noise(21)*8)
h+=np.exp(-((x+740)/490)**2-((z+2470)/390)**2)*165
h=np.maximum(h,6)
h=np.minimum(h,margin*(.175+.64*smooth((-z-1670)/560)))
city=smooth((x+1100)/380)*smooth((z+1030)/430)*smooth((525-x)/180)
h=h*(1-city)+np.minimum(5,margin*.22)*city
for cx,cz,w,d in [(-1400,-350,106,324),(1280,-580,116,315),(-1200,-1740,148,165)]:
 a=smooth((rect(cx,cz,w,d)+(220 if cz==-1740 else 42))/(220 if cz==-1740 else 42))
 h=h*(1-a)+a*7
for v in [-600,-1560]:
 a=smooth((150-abs(z-v))/108)*smooth((x+190)/165)*smooth((1190-x)/210)
 h=h*(1-a)+a*np.minimum(12,margin*.6)
# Ease steep road grades while keeping the bridge abutments level.
grade=gaussian_filter(h,10)
weight=(1-smooth((dist-8)/30))*smooth((-z-1620)/170)
h=h*(1-weight)+grade*weight
h=np.maximum(-35,h)
h=np.where((abs(x)<85)&(z>463),np.minimum(h,1.2+np.maximum(0,525-z)*.062),h)
h=np.where((abs(x)<85)&(z>542),np.maximum(-35,np.minimum(1.2,(558-z)*.2)),h)
lots=[]
def reserved(px,pz):
 return (abs(px+1400)<132 and abs(pz+350)<342) or (abs(px-1280)<126 and abs(pz+580)<342) or (abs(px+1200)<166 and abs(pz+1740)<173) or (30<px<940 and min(abs(pz+600),abs(pz+1560))<50)
def lot(pos,kind,angle,home=False):
 px,pz=pos
 if reserved(px,pz):return
 width=[9,12,16,20,13,22,11,12][kind]
 depth=[8,9,11,13,10,15,9,10][kind]
 radius=np.hypot(width,depth)/2
 if tree.query(pos)[0]<radius+6:return
 if any((px-a)**2+(pz-b)**2<(radius+r+4)**2 for a,b,_,_,_,_,r in lots):return
 if -14<px<14 and 468<pz<550:return
 ix,iz=round((px+2048)/4),round((pz+3288)/4)
 sl=np.s_[iz-7:iz+8,ix-7:ix+8]
 if margin[sl].min()<2 or h[iz,ix]<1 or np.ptp(h[sl])>17:return
 weight=1-smooth((np.hypot(x[sl]-px,z[sl]-pz)-radius-2)/7)
 weight[dist[sl]<6]=0
 h[sl]=h[sl]*(1-weight)+weight*h[iz,ix]
 lots.append((round(px,2),round(pz,2),kind,round(angle,4),width,depth,round(radius,2)))

for a in [(-23,496,5,1.5708),(23,496,7,-1.5708),(26,454,3,-1.5708),(-22,448,1,1.5708),(-23,403,4,1.5708),(24,404,2,-1.5708)]:
 lot(a[:2],*a[2:])
for i,(t,p) in enumerate(paths):
 if i in (14,15):continue
 p=np.array(p)
 for j in range(2,len(p)-1,5):
  x0,z0=p[j]
  city=-785<x0<200 and z0>-695
  for side in [-1,1]:
   if not city and rng.random()>.47:continue
   k=int(rng.choice([2,3,4,5,7] if city else [0,1,1,6,0,3]))
   n=p[j+1]-p[j-1];n=side*np.array([n[1],-n[0]])/np.linalg.norm(n)
   pos=p[j]+n*(24 if city else rng.uniform(20,31))
   lot(pos,k,np.arctan2(-n[0],-n[1]))
h.astype('<f4').tofile('terrain/island.bin')
print('Land masses',label(h>=0)[1],'lots',len(lots),lots[:6])
json.dump(dict(hubs=hubs.tolist(),routes=paths,lots=lots,signals=signals),open('terrain/atlas.json','w'),separators=(',',':'))
