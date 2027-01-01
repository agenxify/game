extends RefCounted

const B=preload("res://geometry.gd")
const AIRFIELDS=[Vector2(-1400,-350),Vector2(1280,-580)]
const BASE=Vector2(-1200,-1740)
const SPANS=[-600,-1560]
var signals=[]
var world
var lamps=[]
var walls=[]
var palm_material=ShaderMaterial.new()
var light_materials=[]
var birds=[]
var fauna=[]
var parked=[]
var lampposts=[]
var towers={}
var t=0.

func bridge(q):
 return q.x>=76 and q.x<=934 and minf(abs(q.y+600),abs(q.y+1560))<6.1

func reserve(q):
 for a in AIRFIELDS:
  if abs(q.x-a.x)<129 and abs(q.y-a.y)<340:return true
 return (q-BASE).abs().x<162 and abs(q.y-BASE.y)<178 or bridge(q)

func solid(q):
 for wall in walls:
  if wall.has_point(q):return true
 return false

func put(mesh,position,distance=950):
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.position=position
 world.harbor.add_child(n)
 n.visibility_range_end=distance
 return n

func sign_at(text,pos,size=.014,yaw=0.):
 var label=Label3D.new()
 label.text=text
 label.font_size=48
 label.pixel_size=size
 label.position=pos
 label.rotation.y=yaw
 label.outline_size=6
 label.visibility_range_end=165
 label.modulate=Color("ffead1")
 world.harbor.add_child(label)

func barrier(origin,x,z,w,d):
 walls.append(Rect2(origin.x+x-w*.5,origin.y+z-d*.5,w,d))

func build(w):
 world=w
 var mat=w.buildings.material
 for z in SPANS:
  var b=B.new()
  b.box(Vector3(505,-.69,0),Vector3(858,1.42,12.6),"4c5762",Vector3.ZERO,.81)
  for x in range(90,931,10):
   b.box(Vector3(x,.03,0),Vector3(5,.03,.19),"ffbe45")
  for s in [-1,1]:
   b.box(Vector3(505,.038,s*4.7),Vector3(858,.03,.2),"fff5e2")
   b.box(Vector3(505,.45,s*6),Vector3(858,.96,.36),"9aa8aa")
   for x in range(112,920,48):
    b.box(Vector3(x,-19,s*4),Vector3(2.6,37,2.1),"637779")
    b.box(Vector3(x,1,s*6),Vector3(1.8,.08,.38),"5edce1",Vector3.ZERO,.2)
   for x in [400,640]:
    b.box(Vector3(x,16,s*5.8),Vector3(2,68,1.7),"e9e1ce")
    for side in [-1,1]:
     for j in range(1,9):
      var dx=side*j*14.
      var dy=46-j*1.5
      b.box(Vector3(x+dx*.5,1+dy*.5,s*5.8),Vector3(.14,Vector2(dx,dy).length(),.14),"fffaf2",Vector3(0,0,atan2(dx,dy)))
  put(b.finish(mat),Vector3(0,12,z),2100)
  sign_at("SOLANA    /    EASTBOUND",Vector3(400,18,z),.024,-PI/2)
 for a in AIRFIELDS:airport(a)
 base()
 for i in 2:
  var material=StandardMaterial3D.new()
  material.emission_enabled=true
  light_materials.append(material)
 for pair in w.atlas.signals:
  var q=Vector2(pair[0],pair[1])
  signals.append(q)
  for axis in 2:
   var post=B.new()
   post.box(Vector3(0,2,0),Vector3(.12,4,.12),"293541")
   post.box(Vector3(0,4.1,0),Vector3(.54,1.37,.38),"142132")
   var node=put(post.finish(mat),w.placement(q+Vector2(6.1,6.1 if axis else -6.1)),235)
   var lamp=SphereMesh.new()
   lamp.radius=.19
   lamp.height=.38
   lamp.material=light_materials[axis]
   var bulb=MeshInstance3D.new()
   bulb.mesh=lamp
   bulb.position=Vector3(0,4.1,0)
   bulb.scale=Vector3(1.6,1,1.6)
   node.add_child(bulb)
 for i in w.buildings.lots.size():
  var lot=w.buildings.lots[i]
  var q=lot.q
  if i<3:
   var signboard=lot.node.get_child(0)
   signboard.text=["MIRAGE   MOTORS","PACIFIC   ARMS","SOLANA   POLICE"][i]
  if (q.x>-775 and q.x<190 and q.y>-660 and q.y<470) or q.distance_to(Vector2(1230,-1540))<340:
   skyline(lot)
  elif lot.type in [1,6]:villa(lot)
  if i%5==0:
   var bay=w.buildings.front_door(lot,5.)+Vector2.RIGHT.rotated(-lot.angle)*3.7
   if w.road(bay)>6.6 and w.allowed(bay,false,true):parked.append([bay,lot.angle+PI/2,(i*17+31)%120])
 streetlights()
 beach()
 wildlife()

func streetlights():
 var b=B.new()
 b.box(Vector3(0,3,0),Vector3(.117,6,.117),"344153")
 b.box(Vector3(.62,6,0),Vector3(1.34,.12,.16),"374458")
 b.box(Vector3(1.34,5.94,0),Vector3(.82,.16,.38),"ffe5b7",Vector3.ZERO,.14)
 var lamp=b.finish(world.buildings.material)
 for u in range(-720,121,120):
  for v in range(-570,421,60):
   var q=Vector2(u-6.45,v)
   if world.road(q)<5 or world.road(q)>7 or world.level(q)<1. or world.buildings.near_lot(q,1):continue
   var pos=world.placement(q)
   put(lamp,pos,546)
   lampposts.append(pos+Vector3(1.3,5.78,0))
   world.streets.block(q,.21)
 for i in 10:
  var bulb=OmniLight3D.new()
  bulb.light_color=Color("ffce8d")
  bulb.omni_range=15
  bulb.light_energy=6
  bulb.visible=false
  world.harbor.add_child(bulb)
  lamps.append(bulb)

func skyline(lot):
 var q=lot.q
 var office=q.x< -295
 var tag=lot.number%6
 var floors=3+lot.number%8
 if office:floors+=8+(lot.number*7)%21
 elif q.y<100:floors+=6
 if lot.number==2:floors=2
 var key=[lot.type,floors,tag]
 var x=lot.half.x
 var z=lot.half.y
 if not towers.has(key):
  var b=B.new()
  var glass=["244557","426377","346078","264963","355764","54687a"][tag]
  var trim=["faf3dd","b6b7aa","79b3b5","ece8d5","f7bca3","aba7a1"][tag]
  var ht=floors*3.24
  b.box(Vector3(0,ht/2,0),Vector3(x*2,ht,z*2),glass,Vector3.ZERO,.46)
  for j in floors:
   var wide=.24 if office else .86
   b.box(Vector3(0,j*3.24,0),Vector3(2*x+wide,.29,2*z+wide),trim)
   if not office:
    b.box(Vector3(0,j*3.24+.74,z+.39),Vector3(2*x,.96,.09),"57939d",Vector3.ZERO,.46)
  for s in [-1,1]:
   for k in [-1,1]:
    b.box(Vector3(s*x,ht*.5,k*z),Vector3(.49,ht,.49),trim)
   b.box(Vector3(x*s,ht*.5,0),Vector3(.22,ht,.3),"58dce6" if tag%2 else "ff7d67",Vector3.ZERO,.18)
  b.box(Vector3(0,ht,0),Vector3(2*x+.75,.54,2*z+.75),trim)
  b.box(Vector3(0,ht+1,0),Vector3(x,2,z),"647983")
  if office:b.box(Vector3(0,ht+6,0),Vector3(.22,11,.22),"ebf6ed")
  towers[key]=b.finish(world.buildings.material)
 var node=put(towers[key],lot.node.position+Vector3.UP*4.23,1850)
 node.rotation.y=lot.angle
 lot.height=7+floors*3.24
 if lot.number>2 and lot.type in [2,3,4,5,7]:
  lot.node.get_child(0).text=(["AXIS CAPITAL","CIVIC PLAZA","ORBIT","CORAL BANK","ATLAS","NORTHSTAR"] if office else ["HOTEL AZUL","MIRAGE CASINO","BELLE SUITES","COVE RESORT","MARINA CLUB","PALMS"])[tag]

  decorate(lot,0 if office else (1 if tag==1 else 2))

func decorate(lot,theme):
 # Fit props to the existing shop counters to keep the entrance unobstructed.
 var key=1000+lot.type*3+theme
 if not towers.has(key):
  var b=B.new()
  var x=lot.half.x*.54
  var z=lot.half.y
  var trim=["5cddd9","ffc866","e9c791"][theme]
  b.box(Vector3(0,.096,0),Vector3(2.1,.033,z*2-.25),["3c6674","922e4b","216569"][theme])
  for s in [-1,1]:
   b.box(Vector3(1.035*s,.119,0),Vector3(.032,.014,z*2-.25),trim)
   for j in [-1,0]:
    var p=Vector3(s*x,1.56,j*3.52)
    if theme==0:
     b.box(p,Vector3(1.61,.95,.16),"1a2d40")
     b.box(p+Vector3(0,0,.09),Vector3(1.49,.83,.06),"165979",Vector3.ZERO,.18)
     for i in 7:b.box(p+Vector3(-.6+.19*i,.18*sin(i),.14),Vector3(.11,.21,.022),"c2fbfa")
    elif theme==1:
     for i in [-1,0,1]:
      var at=p+Vector3(.96*i,.33,0)
      b.box(at,Vector3(.91,1.77,.78),"551b36")
      b.box(at+Vector3(0,.16,.4),Vector3(.79,.86,.05),"b8425d",Vector3.ZERO,.16)
      for k in [-1,0,1]:
       b.box(at+Vector3(.24*k,.16,.44),Vector3(.2,.34,.041),"ffcc62")
      b.box(at+Vector3(0,-.44,.47),Vector3(.82,.09,.24),trim)
    else:
     b.box(p+Vector3(.0,.64,0),Vector3(.07,1.91,.07),trim)
     b.box(p+Vector3(.0,1.39,0),Vector3(.86,.42,.72),"ffbd68",Vector3.ZERO,.19)
     for i in range(-2,3):
      b.box(p+Vector3(.56*i,.15,0),Vector3(.39,.87,.26),"905e44" if i%2 else "556571")
  towers[key]=b.finish(world.buildings.material)
 var node=put(towers[key],lot.node.position,52)
 node.rotation.y=lot.angle

func villa(lot):
 var b=B.new()
 var x=lot.half.x
 b.box(Vector3(0,4.6,0),Vector3(x*1.8,2.55,7.6),"42657a",Vector3.ZERO,.46)
 for s in [-1,1]:
  b.box(Vector3(0,4.59+s*1.38,0),Vector3(x*2+.97,.32,10.4),"fff3de")
  b.box(Vector3(s*x*.91,4.6,3.78),Vector3(.34,2.85,.38),"debfa4")
 put(b.finish(world.buildings.material),lot.node.position,620).rotation.y=lot.angle

func airport(a):
 var b=B.new()
 var origin=Vector3(a.x,7.04,a.y)
 b.box(Vector3.ZERO,Vector3(46,.08,600),"3c4653",Vector3.ZERO,.81)
 for i in range(-284,289,16):
  b.box(Vector3(0,.05,i),Vector3(.54,.025,9),"fff8e0")
  for s in [-1,1]:
   b.box(Vector3(s*21,.11,i),Vector3(.35,.18,.35),"85eaff",Vector3.ZERO,.19)
 for s in [-1,1]:
  for i in range(-8,9):
   b.box(Vector3(i*2,.055,s*277),Vector3(1.2,.03,18),"fcf6de")
 b.box(Vector3(51,0,38),Vector3(57,.09,228),"7a8281",Vector3.ZERO,.81)
 b.box(Vector3(82,10,0),Vector3(44,1,99),"f1f3eb")
 for i in range(-4,5):
  for x in [66,98]:
   b.box(Vector3(x,5,i*10),Vector3(1,10,1),"c8d8d7")
   barrier(a,x,i*10,1.6,1.6)
  for j in 6:
   b.box(Vector3(73+j*1.15,.6,i*9),Vector3(1,.24,.77),"235566")
   b.box(Vector3(73+j*1.15,1,i*9+.34),Vector3(1,.9,.12),"27556a")
  b.box(Vector3(92,1,i*10),Vector3(3,2,5),"768597")
  barrier(a,76,i*9,7,1.2)
  barrier(a,92,i*10,3.4,5.4)
 for k in [-154,144]:
  b.box(Vector3(77,14,k),Vector3(48,.8,50),"bfbfb7")
  b.box(Vector3(100,7,k),Vector3(1,14,50),"6e8290")
  barrier(a,100,k,1.6,50)
  for s in [-1,1]:
   b.box(Vector3(77,7,k+s*24),Vector3(47,14,1),"62767b")
   barrier(a,77,k+s*24,48,1.6)
 b.box(Vector3(51,19,-87),Vector3(8,38,8),"fcf2dd")
 b.box(Vector3(51,39,-87),Vector3(15,5,15),"396087",Vector3.ZERO,.46)
 b.box(Vector3(51,42,-87),Vector3(16,1,16),"f6f5de")
 barrier(a,51,-87,8.6,8.6)
 put(b.finish(world.buildings.material),origin,1700)
 sign_at("SOLANA AIR    /    DEPARTURES",origin+Vector3(82,9,50),.033)
 sign_at("AERO  SALES",origin+Vector3(77,12,169),.029)

func base():
 var b=B.new()
 for s in [-1,1]:
  b.box(Vector3(s*136,2,0),Vector3(.65,4,270),"70776c")
  barrier(BASE,s*136,0,1.2,270)
  for k in [-1,1]:
   b.box(Vector3(k*74,2,s*135),Vector3(124,4,.7),"73796d")
   barrier(BASE,k*74,s*135,124,1.3)
   b.box(Vector3(k*128,8,s*128),Vector3(6,16,6),"61716a")
   b.box(Vector3(k*128,17,s*128),Vector3(9,4,9),"526861",Vector3.ZERO,.46)
   barrier(BASE,k*128,s*128,7,7)
   b.box(Vector3(k*80,5,s*60),Vector3(48,10,38),"566154")
   barrier(BASE,k*80,s*60,49,39)
 put(b.finish(world.buildings.material),Vector3(BASE.x,7,BASE.y))
 sign_at("RESTRICTED    /    FORT CAY",Vector3(-1225,12,-1604),.032)
 parked.append([BASE+Vector2(9,104),0.,121])
 parked.append([Vector2(-8,387),0.,120])

func red(axis):
 return (int(t/9.)%2==axis or fmod(t,9.)>8.)

func stop(q,f):
 for point in signals:
  var d=point-q
  if d.length_squared()<324 and abs(d.cross(f))<4 and d.dot(f)>6. and red(0 if abs(f.x)>.7 else 1):return true
 return false

func beach():
 var b=B.new()
 for j in 21:
  var w=.32-.006*j+.015*sin(j)
  for axis in [0.,PI/4.]:
   b.box(Vector3(.48*sin(j*.14),j*.37+.18,0),Vector3(w,.41,w),"96765a" if j%2 else "72553e",Vector3(0,axis,-.18*cos(j*.14)))
 for j in 17:
  var a=j*2.4
  var length=2.4+1.18*sin(j*1.76)
  var slope=.8+sin(j*3.2)*1.4
  for side in [-1,1]:
   for k in 16:
    var u=k/16.
    var v=(k+1)/16.
    var base=Vector3(.16,7.69,0)
    var root=base+Vector3(0,slope*u+3*u-4*u*u,length*u).rotated(Vector3.UP,a)
    var end=base+Vector3(0,slope*v+3*v-4*v*v,length*v).rotated(Vector3.UP,a)
    var spread=.12+.48*sin(u*PI)
    var tip=root+Vector3(side*spread,-.29-.18*u,.42).rotated(Vector3.UP,a)
    for pos in [root,end,tip,root,tip,tip+(end-root)*.68]:
     b.st.set_normal(Vector3(side*.3,1,0).rotated(Vector3.UP,a).normalized())
     b.st.set_color(Color(["26814b","8caa3f","46752c","689944"][(k/3+j)%4]))
     b.st.add_vertex(pos)
 palm_material.shader=preload("res://palms.gdshader")
 var palm=b.finish(palm_material)
 var rng=RandomNumberGenerator.new()
 rng.seed=372
 var trees=[]
 var flowers=[]
 for j in 4800:
  var q=Vector2(rng.randf_range(-1770,1810),rng.randf_range(-1940,555))
  if j<380:q=Vector2(1510,365)+Vector2.from_angle(j)*rng.randf_range(8,205)
  if j<24:q=Vector2(9 if j%2 else -9,540-11*(j/2))
  if reserve(q) or world.level(q)<.6 or world.road(q)<7 or world.buildings.near_lot(q,4):continue
  var pos=world.placement(q)
  if j%3==0:
   flowers.append(Transform3D(Basis(Vector3.UP,j),pos))
  if pos.y>22:continue
  trees.append(Transform3D(Basis(Vector3.UP,j).scaled(Vector3.ONE*rng.randf_range(.73,1.65)),pos))
  world.streets.block(q,.43)
 world.batches(palm,trees,380)
 b=B.new()
 for i in 18:
  var p=Vector3(cos(i*7.4),.18,sin(i*4.1))
  b.box(p,Vector3(.028,.42,.028),"496b21")
  for k in 4:
   b.box(p+Vector3(.057,.21,0).rotated(Vector3.UP,k*PI/2),Vector3(.09,.06,.09),"ff795c" if i%2 else "ffe9b9")
 world.batches(b.finish(world.buildings.material),flowers,90)
 b=B.new()
 for j in 10:
  var phi=TAU*j/10.
  b.box(Vector3(0,2.16,.66).rotated(Vector3.UP,phi),Vector3(.65,.075,1.44),"ff735e" if j%2 else "fff3e0",Vector3(.34,phi,0))
 b.box(Vector3(0,1,0),Vector3(.065,2.5,.065),"ead4a5")
 for s in [-1,1]:
  b.box(Vector3(s,.3,1),Vector3(.71,.19,2),"54babe")
  b.box(Vector3(s,.68,.18),Vector3(.71,.18,1),"fdf9ed",Vector3(.89,0,0))
 var shade=b.finish(world.buildings.material)
 for i in 26:
  var q=Vector2((18+8*(i/2))*(1 if i%2 else -1),545+4*sin(i))
  if world.level(q)>.2:put(shade,world.placement(q),335)

func wildlife():
 var b=B.new()
 b.box(Vector3.ZERO,Vector3(.15,.13,.52),"e2d9cc")
 var body=b.finish(world.buildings.material)
 b=B.new()
 b.box(Vector3(.38,0,0),Vector3(.83,.04,.23),"dae6ec")
 b.box(Vector3(.84,0,.08),Vector3(.28,.035,.14),"394348")
 var wing=b.finish(world.buildings.material)
 for i in 52:
  var n=put(body,Vector3.ZERO,450)
  for s in [-1,1]:
   var tip=MeshInstance3D.new()
   tip.mesh=wing
   tip.scale.x=s
   n.add_child(tip)
  birds.append(n)
 b=B.new()
 b.box(Vector3(0,.48,0),Vector3(.48,.58,1.14),"765039")
 b.box(Vector3(0,.66,-.61),Vector3(.42,.46,.49),"70412e")
 for s in [-1,1]:
  b.box(Vector3(s*.18,.94,-.55),Vector3(.13,.22,.13),"35271e")
  for z in [-.38,.38]:b.box(Vector3(s*.19,.22,z),Vector3(.1,.47,.12),"452c26")
 var boar=b.finish(world.buildings.material)
 for i in 17:fauna.append(put(boar,world.placement(Vector2(1510,365)+Vector2.from_angle(i)*(14+i*6)),240))

func tick(g,dt):
 t+=dt
 if fmod(t,.4)<dt:
  var active=0
  if g.climate.night>.01:
   for pos in lampposts:
    if pos.distance_squared_to(g.cam.position)>8800:continue
    var lamp=lamps[active]
    lamp.visible=true
    lamp.position=pos
    lamp.light_energy=7*g.climate.night
    active+=1
    if active==lamps.size():break
  for j in range(active,lamps.size()):lamps[j].visible=false
 palm_material.set_shader_parameter("wind",g.climate.wind)
 for i in 2:
  var c=Color("ff2c14") if red(i) else Color("15ff86")
  light_materials[i].albedo_color=c
  light_materials[i].emission=c*2.
 for i in birds.size():
  var node=birds[i]
  var angle=t*.134+i
  var q=Vector2.from_angle(angle)*(25+i%7*9)+[Vector2(0,542),Vector2(1510,365),Vector2(-670,-2430),Vector2(1100,-590)][i%4]
  node.position=Vector3(q.x,24+maxf(world.level(q),0)+sin(t+i)*3,q.y)
  node.rotation.y=-angle+PI
  for j in 2:node.get_child(j).rotation.z=(1-2*j)*sin(5*t+i)*.55
 for i in fauna.size():
  var animal=fauna[i]
  var q=g.location(animal)
  if q.distance_to(g.p)>245:continue
  var fleeing=q.distance_to(g.p)<12
  var heading=(q-g.p).normalized() if fleeing else Vector2.from_angle(t*.18+i)
  var next=q+heading*dt*(5 if fleeing else 1.1)
  if world.allowed(next):
   animal.position=world.placement(next)+Vector3.UP*abs(sin(t*8+i))*.045
   animal.rotation.y=atan2(-heading.x,-heading.y)
