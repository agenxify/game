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
# The old town chart is the basis for the new dual-island highway network.
def expand(p):
 return np.asarray(p)*2-[0,558]
hubs=expand(hubs)
airports=[(-2800,-1258),(2580,-1718)]
hubs[3],hubs[7]=airports[1],airports[0]
hubs[0]=[0,450]
hubs[4]=[-2400,-4038]
hubs[6]=[-1440,-5458]
hubs[8]=[3020,172]
z,x=np.mgrid[-7134:1059:4,-4096:4097:4]
def noise(n):
 return zoom(rng.normal(size=(n,n)),2049/n)
def smooth(t):
 t=np.clip(t,0,1)
 return t*t*(3-2*t)
def shape(cx,cz,w,d):
 a,b=(x-cx)/w,(z-cz)/d
 phase=np.arctan2(b,a)
 return (1-np.hypot(a,b)+.055*np.sin(phase*5)+.034*np.cos(phase*9))*min(w,d)
def rect(cx,cz,w,d):return np.minimum(w-abs(x-cx),d-abs(z-cz))
main=shape(-1440,-2998,2240,3520)
east=shape(2540,-2958,1220,2420)
atoll=shape(3020,172,478,410)
margin=np.maximum.reduce([main,east,atoll,shape(-244,-174,796,536),shape(-852,-550,937,1110)])
margin+=noise(57)*14+noise(154)*4
margin=np.maximum(margin,rect(-235,-378,650,768))
# A long crescent of low sand around the southern promenade.
shore=558-0.00021*x**2+39*np.sin(x/246)**2
beach=(1-smooth((abs(x)-480)/420))*smooth((z+120)/370)
margin=margin*(1-beach)+(shore-z)*beach
for ax,az in airports:
 margin=np.maximum(margin,gaussian_filter(rect(ax,az,412,1120).astype(float),16)+56)
margin=np.maximum(margin,shape(2230,-960,432,572))
margin=np.maximum(margin,shape(3040,-1350,530,967))
margin=np.maximum(margin,rect(-2400,-4038,300,300))
margin=gaussian_filter(margin,3)
for bz in [-1758,-3678]:
 for cx in [-500,2440]:margin=np.maximum(margin,rect(cx,bz,750,260))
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
 (0,[(-960,-390),(-1120,-300),(-1125,-136),(-1280,-90)]),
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

# Reserve airside roads for airport vehicles. Access the terminal from the east.
lines[1]=(0,[(-1190,-600),(1100,-600)])
lines[3]=(0,[(-1170,-600),(-1100,-1020),(-1240,-1310),(-1200,-1560),(-1200,-1710),(-1200,-1880),(-950,-2120),(-720,-2450),(-350,-2320),(-240,-1940),(-240,-1560)])
lines[8]=(0,[(960,-600),(960,-1560),(1140,-1900),(1270,-2040),(1460,-1730),(1500,-1560),(1600,-1100),(1570,-600),(1520,-155),(1300,-69),(1080,-91),(960,-600)])
lines[10]=(0,[(1080,-600),(1080,-1560)])
lines[17]=(0,[(-960,-390),(-1120,-300),(-1125,-136),(-1180,65),(-1350,212)])
lines[18]=(0,[(-1410,-1560),(-1580,-1310),(-1650,-971),(-1450,-945),(-1170,-930),(-1100,-1020)])
lines.extend([
 (0,[(-1160,-1080),(-1290,-1200),(-1450,-1200),(-1580,-1310)]),
 (0,[(-960,-600),(-950,-760),(-727,-767),(-584,-780),(-360,-600)]),
 (0,[(1500,-1560),(1390,-1250),(1360,-1080)]),
 (0,[(-960,-390),(-1020,-110),(-886,31),(-690,145),(-515,211)]),
 (0,[(0,240),(-165,221),(-318,309),(-517,300),(-690,145)]),
 (0,[(0,426),(-126,422),(-257,376),(-318,309)]),
 (0,[(0,426),(97,381),(113,283),(120,120)]),
 (0,[(-240,-1560),(-640,-1720),(-909,-1754),(-994,-1550),(-960,-1080)]),
 (2,[(-350,-2320),(-570,-2170),(-811,-2276),(-1050,-2380),(-1240,-2100),(-1200,-1880)]),
 (2,[(1500,-1560),(1643,-1510),(1690,-1290),(1600,-1100)]),
 (0,[(960,-1080),(1080,-1080),(1080,-1300),(1340,-1300),(1500,-1560)])])
lines=[(m,expand(line).tolist()) for m,line in lines]
lines[0][1][0]=[0,542]
lines[14][1][:]=[[0,542],[0,550]]
lines[1][1][0]=[-2380,-1758]
lines[8]=(0,[(1920,-1758),(1920,-3678),(2280,-4358),(2540,-4638),(2920,-4018),(3000,-3678),(3200,-2758),(3140,-1758),(3140,-800),(2920,-515),(2450,-507),(2080,-661),(1920,-1758)])
lines[9]=(0,[(1920,-2900),(3140,-2900)])
# Airport landside loops and resort boulevards.
for ax,az in airports:
 lines.extend([(0,[(ax+420,az-455),(ax+324,az-310),(ax+266,az),(ax+316,az+310),(ax+420,az+455)]),
               (0,[(ax+266,az),(ax+490,az),(ax+608,az-22)])])
for v in [-1638,-1398,-1158,-918,-678]:
 lines.append((0,[(-1440,v),(240,v)]))
for u in [-1320,-1080,-840,-600,-360,-120,120]:
 lines.append((0,[(u,-1758),(u,-798 if u<-480 else -318)]))
for u in [-1230]:
 lines.append((0,[(u,-798),(u,-1758)]))
signals=expand(signals).tolist()
signals.extend([[u,v] for u in range(-1440,241,120) for v in range(-1758,-557,120) if (u%240!=0 or (v+1758)%240!=0) and (u>=-480 or v<=-798)])
# Build one-metre road fields in strips. Restrict distance queries to the road corridor.
lines.extend([
 (0,[(-384,-2718),(-570,-3080),(-986,-3250),(-1440,-3350),(-1920,-3290)]),
 (0,[(-480,-1758),(-760,-2030),(-1130,-2130),(-1500,-2040),(-1920,-1758)]),
 (0,[(0,-2718),(-480,-2510),(-920,-2440),(-1440,-2570),(-1920,-2718)]),
 (1,[(-2160,-2718),(-2740,-2880),(-3140,-3240),(-2820,-3678)]),
 (2,[(2100,-2650),(1860,-3120),(2100,-3450),(2620,-3580),(3000,-3678)]),
 (0,[(-1920,-1338),(-1440,-1398)]),
 (0,[(-1180,-80),(-1290,201),(-913,321),(-634,212)]),
 (0,[(-700,-318),(-800,-120),(-1000,135),(-1200,178)]),
 (0,[(-1980,-780),(-1705,-482),(-1374,-404)]),
 (0,[(3080,-1718),(3370,-1860),(3370,-2260),(3150,-2600)]),
 (0,[(-1920,-2718),(-1560,-2900),(-1030,-2840),(-480,-2718)]),
 (0,[(-480,-2718),(-230,-3100),(0,-3440)])])
paths=[];samples=[];types=[]
for m,line in lines:
 p=curve(line,.46)
 samples.append(p)
 types.extend([m]*len(p))
 paths.append([m,np.vstack([p[:-1:11],p[-1]]).round(3).tolist()])
points=np.vstack(samples)
tree=cKDTree(points)
types=np.array(types)
import zlib
from scipy.ndimage import maximum_filter, distance_transform_edt
mask=np.zeros((1024,1024),dtype=bool)
xi,zi=np.floor((points+[4096,7134])/8).astype(int).T
mask[zi,xi]=True
mask=maximum_filter(mask,size=13)
road=np.zeros((8192,8192,2),np.uint8)
road[:,:,0]=255
for j in range(0,8192,128):
 v,u=np.where(mask[j//8:j//8+16].repeat(8,0).repeat(8,1))
 if len(u)==0:continue
 v+=j
 d,idx=tree.query(np.stack([u-4096,v-7134],-1),distance_upper_bound=43,workers=4)
 road[v,u,0]=np.minimum(255,np.round(d*6)).astype('u1')
 road[v,u,1]=types[np.minimum(len(types)-1,idx)]*51
with open('terrain/roads.bin','wb') as output:output.write(zlib.compress(road,4))
dist=np.pad(road[::4,::4,0],((0,1),(0,1)),mode='edge')/6.
# Mountain spires, talus, ravines and foothills, with a separate graded road surface.
rolling=24+14*noise(21)+6*noise(45)+noise(89)*3
h=10+np.maximum(0,rolling)+12*np.sin(x/180)*np.cos(z/171)
h=np.maximum(8,h)
north=smooth((-z-3470)/1760)
upland=smooth((-z-2190)/1700)
h+=upland*(37+31*abs(noise(17)))
crest=np.zeros_like(h)
for cx,cz,alt,r in [(-2100,-5790,1090,751),(-1170,-6080,1200,900),(-610,-5690,968,750),(-2450,-5300,772,740),(-220,-5190,710,600),(2620,-4590,670,730),(-1550,-5260,752,498)]:
 cone=np.maximum(0,1-np.hypot(x-cx,z-cz)/r)
 crest=np.maximum(crest,alt*cone**1.09)
ridges=1-np.abs(noise(38)*.55+noise(82)*.26+noise(167)*.14+noise(312)*.063)
h+=north*(76+132*ridges+noise(27)*28+noise(159)*9)+crest*(.87+.25*ridges)
h+=upland*noise(389)*2.9
# East mesa and inland dune basin.
mesa=smooth((x-2480)/690)*smooth((-z-2120)/800)
h+=mesa*np.maximum(0,98+85*noise(16)+14*noise(64))
urban=smooth((x+2030)/570)*smooth((780-x)/480)*smooth((z+2430)/650)
h=h*(1-urban)+(7+2.4*np.sin(x/245)*np.cos(z/286))*urban
h=np.maximum(4,h)
h=np.minimum(h,margin*(.143+1.11*smooth((-z-3440)/1410)))
sand=np.minimum(5.,margin*.043)
h=h*(1-beach)+sand*beach
for ax,az in airports+[(-2400,-4038)]:
 w,d=(155,165) if az==-4038 else (325,996)
 a=smooth((rect(ax,az,w,d)+112)/112)
 h=h*(1-a)+a*7
for v in [-1758,-3678]:
 a=smooth((210-abs(z-v))/155)*smooth((x+300)/368)*smooth((2390-x)/420)
 h=h*(1-a)+a*np.minimum(18,margin*.45)
# Roads cross the mountain in a graded pass. Retain ridges beyond the shoulders.
road_height=gaussian_filter(h,22)
road_height=np.minimum(road_height,12+np.maximum(0,-z-2200)*.095)
road_height=np.where(z<-4280,np.minimum(road_height,278.+48*np.sin(x/445)),road_height)
road_height=np.minimum(np.maximum(road_height,4),margin*.16)
# Widen deep passes in proportion to the amount of rock removed.
# The 8-bit road mask saturates after 42.5 m, so extend it on the height grid.
shoulder=distance_transform_edt(dist>3)*4.+3.
cut=gaussian_filter(np.maximum(0,h-road_height),16)
radius=np.clip(45+cut*.88,48,519)
blend=(1-smooth((shoulder-11)/radius))*smooth((-z-2050)/820)
for ax,az in airports+[(-2400,-4038)]:
 w,d=(160,170) if az==-4038 else (325,996)
 blend*=smooth(-rect(ax,az,w,d)/110)
for v in [-1758,-3678]:
 blend*=1-smooth((190-abs(z-v))/135)*smooth((x+265)/291)*smooth((2350-x)/420)
h=h*(1-blend)+road_height*blend
# Limit grade changes where passes join the base, runway aprons and bridge ramps.
for ax,az in airports+[(-2400,-4038)]:
 w,d=(156,166) if az==-4038 else (325,996)
 limit=7+.245*np.hypot(np.maximum(0,abs(x-ax)-w),np.maximum(0,abs(z-az)-d))
 h=np.minimum(h,limit+np.maximum(0,limit-110)**2*.14)
for v in [-1758,-3678]:
 limit=18+.24*np.hypot(np.maximum(0,abs(x-990)-890),np.maximum(0,abs(z-v)-7))
 h=np.minimum(h,limit+np.maximum(0,limit-110)**2*.14)
# Irregular ridgelines rise above the road cuts.
plot_rng=rng
rng=np.random.default_rng(72)
relief=1.-np.abs(noise(155)*.51+noise(300)*.27+noise(593)*.15+noise(1104)*.05)
h+=north*(np.maximum(0,ridges-.26)*72+19*(relief-.55))*smooth((shoulder-14)/90)*smooth((margin-120)/265)
h+=north*np.maximum(0,crest-190)*.094*smooth((shoulder-90)/260)*(relief-.44)
# Sharp secondary summits stand back from the two mountain passes.
for cx,cz,top,r in [(-2328,-5730,1020,487),(-2020,-5820,893,421),(-810,-5730,945,506),(-180,-5190,781,399)]:
 cone=np.maximum(0,1-np.hypot((x-cx)*.91,z-cz)/r)
 peak=top*cone**.82*(.95+.081*ridges+.054*(relief-.5))
 h+=np.maximum(0,peak-h)*smooth((shoulder-75)/258)*smooth((margin-80)/154)
rng=plot_rng
# Keep tiny baked wave-height artifacts from turning into separate islands.
regions,_=label(h>0)
h[(regions>0) & (np.bincount(regions.ravel())[regions]<512)]=-0.5
h=np.maximum(-55,h)
# Harbor walkway descends into deeper water for the moored vessels.
harbor=(1-smooth((abs(x)-32)/200))*smooth((z-392)/77)
h=h*(1-harbor)+np.maximum(-55,np.minimum(1.2+np.maximum(0,520-z)*.039,(558-z)*.21))*harbor
lots=[]
blocks={}
def reserved(px,pz):
 return any(abs(px-a)<375 and abs(pz-b)<1040 for a,b in airports) or (abs(px+2400)<204 and abs(pz+4038)<222) or (0<px<1940 and min(abs(pz+1758),abs(pz+3678))<68)
def lot(pos,kind,angle,first=False):
 px,pz=pos
 if reserved(px,pz):return
 if not first and abs(px)<112 and pz>295:return
 tower=kind in [2,3,4,5,7]
 width=int(rng.choice([32,36,40,44,48] if tower else [24,28,32,36,40]))
 depth=int(rng.choice([22,24,26,28,30] if tower else [18,20,22,24]))
 if first:width,depth=32,22
 radius=np.hypot(width,depth)/2
 if tree.query(pos)[0]<radius+8:return
 grid=(int(px//90),int(pz//90))
 for k in range(grid[0]-1,grid[0]+2):
  for v in range(grid[1]-1,grid[1]+2):
   for a,b,r in blocks.get((k,v),[]):
    if (px-a)**2+(pz-b)**2<(radius+r+13)**2:return
 ix,iz=round((px+4096)/4),round((pz+7134)/4)
 sl=np.s_[iz-14:iz+15,ix-14:ix+15]
 if margin[iz,ix]<radius+11 or h[iz,ix]<1 or np.ptp(h[sl])>32:return
 weight=1-smooth((np.hypot(x[sl]-px,z[sl]-pz)-radius-6)/14)
 weight[dist[sl]<6]=0
 h[sl]=h[sl]*(1-weight)+weight*h[iz,ix]
 blocks.setdefault(grid,[]).append((px,pz,radius))
 lots.append((round(px,2),round(pz,2),kind,round(angle,4),width,depth,round(radius,2)))
for a in [(-36,445,5,np.pi/2),(36,445,7,-np.pi/2),(36,378,3,-np.pi/2),(-36,378,1,np.pi/2),(-36,262,4,np.pi/2),(36,262,2,-np.pi/2)]:
 lot(a[:2],*a[2:],True)
for i,(t,p) in enumerate(paths):
 if i in (14,15):continue
 p=np.array(p)
 for j in range(2,len(p)-1,6):
  x0,z0=p[j]
  city=(-1560<x0<375 and -1900<z0<365) or (1900<x0<3340 and -4030<z0<-2700)
  for side in [-1,1]:
   if not city and rng.random()>(.15 if t>0 or z0<-4320 else .65):continue
   k=int(rng.choice([2,3,4,5,7] if city else [0,1,1,6,0,3]))
   n=p[j+1]-p[j-1];n=side*np.array([n[1],-n[0]])/np.linalg.norm(n)
   pos=p[j]+n*rng.uniform(35,46)
   lot(pos,k,np.arctan2(-n[0],-n[1]))
h.astype('<f4').tofile('terrain/island.bin')
print('Land masses',label(h>=0)[1],'lots',len(lots),'summit',h.max(),lots[:6])
for i,p in enumerate(samples):
 a,b=p.T
 y=h[np.rint((b+7134)/4).astype(int),np.rint((a+4096)/4).astype(int)]
 y[(a>=110)&(a<=1870)&((abs(b+1758)<6)|(abs(b+3678)<6))]=18
 if min(y)<.1: print('Road below tide',i,min(y),p[np.argmin(y)])
json.dump(dict(hubs=hubs.tolist(),routes=paths,lots=lots,signals=signals),open('terrain/atlas.json','w'),separators=(',',':'))
