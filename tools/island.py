"""Bake the connected shore, graded carriageways, lots and the common height field."""
import json, numpy as np
from scipy.interpolate import CubicSpline
from scipy.ndimage import distance_transform_edt,zoom,label
from scipy.spatial import cKDTree
rng=np.random.default_rng(8510)
hubs=np.array([(0,500),(-1080,-2190),(-210,-2690),(885,-2200),(-1380,-1100),(1160,-940),(-720,-390),(-270,-1330),(720,-180)])
coast=[(0,558),(-145,562),(-303,420),(-276,225),(-453,93),(-680,17),(-840,-183),(-1165,-85),(-1270,-181),(-1160,-456),(-1475,-683),(-1780,-713),(-1885,-906),(-1700,-1240),(-1728,-1657),(-1450,-1882),(-1590,-2160),(-1492,-2440),(-1167,-2580),(-980,-2510),(-765,-2888),(-394,-3080),(0,-3090),(217,-2970),(362,-2720),(772,-2630),(959,-2794),(1248,-2698),(1155,-2424),(1430,-2242),(1497,-2011),(1333,-1883),(1553,-1698),(1832,-1673),(1670,-1240),(1734,-856),(1430,-550),(1301,-731),(1060,-472),(1175,-326),(1006,-40),(892,214),(582,249),(357,59),(236,136),(240,356),(122,540),(0,558)]
def curve(points,step,loop=False):
 a=np.array(points)
 d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(a,axis=0),axis=1))]
 c=CubicSpline(d,a,bc_type='periodic' if loop else 'natural')
 return c(np.linspace(0,d[-1],int(d[-1]/step)+1))
shore=curve(coast,.55,True)
z,x=np.mgrid[-3288:809:4,-2048:2049:4]
inside=np.zeros_like(x,dtype=bool)
for i,y in enumerate(z[:,0]):
 a,b=shore[:-1],shore[1:]
 mask=(a[:,1]>y)!=(b[:,1]>y)
 edge=np.sort(a[mask,0]+(y-a[mask,1])*(b[mask,0]-a[mask,0])/(b[mask,1]-a[mask,1]))
 inside[i]=np.searchsorted(edge,x[i])%2
def noise(n):
 return zoom(rng.normal(size=(n,n)),1025/n)
margin=(distance_transform_edt(inside)-distance_transform_edt(~inside))*4
flat=np.exp(-((x/123)**4+((z-535)/145)**4))
margin=(margin+noise(50)*15+noise(112)*4)*(1-flat)+flat*(558-z)
marks,n=label(margin>=0)
margin[marks!=marks[512,512]]=-np.maximum(abs(margin[marks!=marks[512,512]]),1)
lines=[(0,[0,(0,426),(27,314),(-122,120),(-286,66),(-392,-146),(-590,-218),6,(-983,-561),(-994,-730),(-1162,-861),4,(-1446,-1348),(-1310,-1510),(-1332,-1840),1,(-922,-2287),(-678,-2330),(-523,-2530),2,(139,-2506),(416,-2520),(651,-2284),3,(984,-1950),(1202,-1887),(1266,-1653),(1104,-1319),5,(1060,-784),(829,-612),(863,-371),8,(539,-194),(384,-312),(236,-287),(45,-23),(-78,153)]),
(1,[1,(-810,-1981),(-772,-1710),(-584,-1620),7,(-88,-1126),(154,-1204),(287,-924),(589,-781),(846,-808),5]),
(2,[6,(-414,-550),(-513,-766),(-386,-910),(-441,-1155),7,(-119,-1660),(214,-1791),(249,-2072),(489,-2220),3]),
(3,[4,(-1132,-1164),(-914,-1336),(-655,-1274),7,(-336,-1662),(-258,-1926),(-392,-2266),2]),
(4,[0,(0,549)]),
(1,[(58,-185),(-83,-429),(-163,-620),(-386,-910)]),
(2,[8,(495,-353),(484,-564),(589,-781)]),
(4,[4,(-1503,-1161),(-1615,-1128),(-1684,-1240)]),
(0,[5,(1371,-1085),(1454,-1230),(1649,-1240)]),
(2,[2,(-111,-2856),(15,-2927),(0,-3066)])]
# Join the valley track to the coast loop, then terminate every pier approach at the shore.
lines[5][1][0]=(236,-287)
lines[0][1][-1]=(-122,120)
for i in [7,8,9]:
 axis=1 if i==9 else 0
 j=128 if i==9 else 512
 v=margin[:,512] if i==9 else margin[512]
 idx=np.where(v>3)[0][-1 if i==8 else 0]
 lines[i][1][-1]=[(idx*4-2048,-1240),(0,idx*4-3288)][axis]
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
def smooth(t):
 t=np.clip(t,0,1)
 return t*t*(3-2*t)
h=17+5*np.sin(x/151)*np.cos(z/211)+4*np.sin((x+z)/99)
ridge=np.maximum(0,1-np.abs(noise(11)*.45+noise(26)*.22+noise(55)*.08))
h+=smooth((dist-16)/26)*(3*noise(70)+noise(145)+smooth((distance_transform_edt(dist>35)*4)/192)*((44+138*smooth(-z/2420))*ridge**2+7*noise(23)))
h=np.maximum(4,h)
h=np.minimum(h,margin*.26)
h=h*(1-flat)+flat*np.minimum(1.2,(558-z)*.2)
h=np.maximum(h,-34)
lots=[]
def lot(pos,kind,angle,home=False):
 px,pz=pos
 width=[9,12,16,20,13,22,11,12][kind]
 depth=[8,9,11,13,10,15,9,10][kind]
 radius=np.hypot(width,depth)/2
 if tree.query(pos)[0]<radius+6:return
 if any((px-a)**2+(pz-b)**2<(radius+r+4)**2 for a,b,_,_,_,_,r in lots):return
 if -14<px<14 and 468<pz<550:return
 ix,iz=round((px+2048)/4),round((pz+3288)/4)
 sl=np.s_[iz-7:iz+8,ix-7:ix+8]
 if margin[sl].min()<3 or h[iz,ix]<1:return
 weight=1-smooth((np.hypot(x[sl]-px,z[sl]-pz)-radius-2)/7)
 weight[dist[sl]<6]=0
 h[sl]=h[sl]*(1-weight)+weight*h[iz,ix]
 lots.append((round(px,2),round(pz,2),kind,round(angle,4),width,depth,round(radius,2)))
for a in [(-20,530,0,1.57),(21,519,4,-1.57),(23,489,2,-1.57),(-25,490,5,1.57),(-22,454,1,1.57)]:lot(a[:2],*a[2:])
for i,(t,p) in enumerate(paths):
 p=np.array(p)
 for j in range(2,len(p)-1,4):
  near=np.min(np.linalg.norm(hubs-p[j],axis=1))<182
  for side in [-1,1]:
   if rng.random()>(.85 if near else .22):continue
   k=int(rng.choice([0,0,0,1,1,2,3,4,5,6,7] if near else [0,0,0,1,6]))
   n=p[j+1]-p[j-1];n=side*np.array([n[1],-n[0]])/np.linalg.norm(n)
   pos=p[j]+n*rng.uniform(18 if k!=5 else 23,34)
   lot(pos,k,np.arctan2(-n[0],-n[1]))
h.astype('<f4').tofile('terrain/island.bin')
print('Connected land masses',label(h>=0)[1],'buildings',len(lots),np.bincount([l[2] for l in lots]))
for i,p in enumerate(samples):
 g=h[np.rint((p[:,1]+3288)/4).astype(int),np.rint((p[:,0]+2048)/4).astype(int)]
 print(i,'min height',g.min(),p[g.argmin()])
json.dump(dict(hubs=hubs.tolist(),routes=paths,lots=lots),open('terrain/atlas.json','w'),separators=(',',':'))
