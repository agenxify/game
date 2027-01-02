extends RefCounted

const B=preload("res://geometry.gd")
const AIRFIELDS=[Vector2(-2800,-1258),Vector2(2580,-1718)]
const BASE=Vector2(-2400,-4038)
const SPANS=[-1758,-3678]
var wharves=[]
var signals={}
var world
var lamps=[]
var walls={}
var palm_material=ShaderMaterial.new()
var light_materials=[]
var birds=[]
var fauna=[]
var parked=[]
var lampposts=[]
var airports=preload("res://airports.gd").new()
var t=0.
var signal_states=[-1,-1]

func bridge(q):
 return q.x>=110 and q.x<=1870 and minf(abs(q.y+1758),abs(q.y+3678))<6.1

func reserve(q):
 for a in AIRFIELDS:
  if abs(q.x-a.x)<345 and abs(q.y-a.y)<1010:return true
 for dock in wharves:
  if dock.grow(6.).has_point(q):return true
 return (q-BASE).abs().x<162 and abs(q.y-BASE.y)<178 or bridge(q)

func solid(q):
 for wall in walls.get(Vector2i((q/64.).floor()),[]):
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
 var r=Rect2(origin.x+x-w*.5,origin.y+z-d*.5,w,d)
 var start=Vector2i((r.position/64.).floor())
 var end=Vector2i((r.end/64.).floor())
 for i in range(start.x,end.x+1):
  for j in range(start.y,end.y+1):
   var key=Vector2i(i,j)
   if not walls.has(key):walls[key]=[]
   walls[key].append(r)

func build(w):
 world=w
 var mat=w.buildings.material
 for z in SPANS:
  var b=B.new()
  b.box(Vector3(990,-.69,0),Vector3(1760,1.42,12.6),"434d57",Vector3.ZERO,.81)
  for x in range(114,1869,10):
   b.box(Vector3(x,.043,0),Vector3(5,.03,.19),"ffbe45")
  for s in [-1,1]:
   b.box(Vector3(990,.05,s*4.7),Vector3(1760,.03,.19),"fff5e2")
   b.box(Vector3(990,.31,s*6),Vector3(1760,.62,.36),"a4a9a9")
   b.box(Vector3(990,1.12,s*6),Vector3(1760,.1,.14),"404e58")
   b.box(Vector3(990,-1.35,s*6),Vector3(1760,.28,.4),"32777b" if z==SPANS[0] else "bc6739")
   for x in range(112,1870,6):
    b.box(Vector3(x,.88,s*6),Vector3(.09,.52,.1),"596a74")
   for x in range(128,1857,48):
    b.box(Vector3(x,-31,s*4),Vector3(3.2,61,2.7),"728687")
    b.box(Vector3(x,-3,s*4),Vector3(4.8,4,3),"879797")
    b.box(Vector3(x,.99,s*6),Vector3(1.8,.12,.38),"88f7ff",Vector3.ZERO,.14)
    if s==1:
     b.box(Vector3(x,4.3,5.76),Vector3(.14,8,.14),"425363")
     b.box(Vector3(x,8.3,4.29),Vector3(.14,.14,3.1),"425363")
     b.box(Vector3(x,8.2,2.68),Vector3(.63,.19,1.01),"ffd6ac",Vector3.ZERO,.14)
     lampposts.append(Vector3(x,26.,z+2.68))
   for x in [650,990,1330]:
    var rise=86 if x==990 else 68
    b.box(Vector3(x,.5*rise-30,s*7.2),Vector3(4.8,rise+60,3.16),"e5dfd7")
    b.box(Vector3(x,rise+.46,s*7.2),Vector3(1.1,1,.98),"ff392f",Vector3.ZERO,.14)
    if s==1:
     for y in [14,rise-8]:
      b.box(Vector3(x,y,0),Vector3(4,3,13),"e3e1dc")
    for side in [-1,1]:
     for j in range(1,12):
      var dx=side*j*14.
      var dy=rise-4-j*1.7
      b.box(Vector3(x+dx*.5,1+dy*.5,s*6.36),Vector3(.18,Vector2(dx,dy).length(),.18),"eee6ce",Vector3(0,0,atan2(dx,dy)))
  put(b.finish(mat),Vector3(0,18,z),3900)
  sign_at("SOLANA    /    EASTBOUND",Vector3(647.9,32,z),.019,-PI/2)
  sign_at("WEST    /    CITY CENTRE",Vector3(1332.1,32,z),.019,PI/2)
 airports.init(self)
 base()
 docks()
 intersections(w)
 for i in w.buildings.lots.size():
  var lot=w.buildings.lots[i]
  var q=lot.q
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
 for u in range(-2160,2521,120):
  for v in range(-3558,421,30):
   var side=1 if int((v+3558)/30)%2 else -1
   var q=Vector2(u+6.45*side,v)
   if reserve(q) or world.road(q)<5 or world.road(q)>7 or world.level(q)<1. or world.buildings.near_lot(q,1):continue
   var pos=world.placement(q)
   put(lamp,pos,546).rotation.y=PI if side>0 else 0.
   lampposts.append(pos+Vector3(-1.3*side,5.78,0))
   world.streets.block(q,.21)
 for i in 10:
  var bulb=OmniLight3D.new()
  bulb.light_color=Color("ffce8d")
  bulb.omni_range=20
  bulb.omni_attenuation=1.14
  bulb.light_energy=6
  bulb.visible=false
  world.harbor.add_child(bulb)
  lamps.append(bulb)

func base():
 var b=B.new()
 for s in [-1,1]:
  b.box(Vector3(s*136,2,0),Vector3(.65,4,270),"70776c")
  barrier(BASE,s*136,0,1.2,270)
  for k in [-1,1]:
   b.box(Vector3(k*80,2,s*135),Vector3(112,4,.7),"73796d")
   barrier(BASE,k*80,s*135,112,1.3)
   b.box(Vector3(k*128,8,s*128),Vector3(6,16,6),"61716a")
   b.box(Vector3(k*128,17,s*128),Vector3(9,4,9),"526861",Vector3.ZERO,.46)
   barrier(BASE,k*128,s*128,7,7)
   b.box(Vector3(k*80,5,s*60),Vector3(48,10,38),"566154")
   barrier(BASE,k*80,s*60,49,39)
 put(b.finish(world.buildings.material),Vector3(BASE.x,7,BASE.y))
 sign_at("RESTRICTED    /    FORT CAY",Vector3(-2425,12,-3902),.032)
 parked.append([BASE+Vector2(9,104),0.,121])
 parked.append([Vector2(-8,387),0.,120])

func red(axis):
 return (int(t/9.)%2==axis or fmod(t,9.)>8.)

func stop(q,f):
 for point in signals.get(Vector2i((q/64.).floor()),[]):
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
 for j in 21400:
  var q=Vector2(rng.randf_range(-3550,3590),rng.randf_range(-4300,626))
  if j<1140:q=Vector2(3020,172)+Vector2.from_angle(j)*rng.randf_range(8,205)
  if j>=1140 and j<1430:q=Vector2(rng.randf_range(-490,490),rng.randf_range(451,535))
  if j<24:q=Vector2(9 if j%2 else -9,540-11*(j/2))
  if reserve(q) or world.level(q)<.6 or world.road(q)<7 or world.buildings.near_lot(q,8.4):continue
  var pos=world.placement(q)
  if j%3==0:
   flowers.append(Transform3D(Basis(Vector3.UP,j),pos))
  if pos.y>22:continue
  trees.append(Transform3D(Basis(Vector3.UP,j).scaled(Vector3.ONE*rng.randf_range(.73,1.65)),pos))
  world.streets.block(q,.43)
 # Street trees track the road tangents, leaving doors and paving clear.
 for route in world.routes:
  if route[0]!=0:continue
  for j in range(1,route[1].size(),5):
   var mid=route[1][j]
   if mid.y< -2180 or mid.y>430:continue
   var along=(mid-route[1][j-1]).normalized()
   for side in [-1,1]:
    var q=mid+along.orthogonal()*side*11.6
    if reserve(q) or world.road(q)<10 or world.buildings.near_lot(q,9.) or not world.allowed(q) or world.level(q)>38:continue
    var keep=true
    for lot in world.buildings.grid.get(Vector2i((q/40).floor()),[]):
     var v=world.buildings.local(lot,q)
     if abs(v.x)<3.1 and v.y>0:keep=false
    if not keep:continue
    var pos=world.placement(q)
    trees.append(Transform3D(Basis(Vector3.UP,j*.71).scaled(Vector3.ONE*rng.randf_range(.94,1.46)),pos))
    world.streets.block(q,.42)
 world.batches(palm,trees,430)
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
 for i in 110:
  var q=Vector2((19+8*(i/2))*(1 if i%2 else -1),543+6*sin(i))
  if world.level(q)>.2:put(shade,world.placement(q),335)

 lifeguards()

func lifeguards():
 for i in 8:
  var b=B.new()
  var color=["e26844","219497","ce586c","f4ac44"][i%4]
  var trim="f6eedb"
  var q=Vector2(-412+i*117,493+sin(i*12.57+1.14*i)*9)
  if world.level(q)<.2 or world.road(q)<10:continue
  b.box(Vector3(0,2.12,0),Vector3(6.5,.31,6.4),trim)
  b.box(Vector3(0,2.93,-.78),Vector3(4.71,1.39,3.73),color)
  b.box(Vector3(0,4.16,-.78),Vector3(4.55,1.12,3.67),"295065",Vector3.ZERO,.55)
  b.box(Vector3(0,4.89,-.78),Vector3(6.61,.33,5.24),trim,Vector3(-.08,0,0))
  b.box(Vector3(-2.1,6.1,-1),Vector3(.063,2.82,.063),"e4ddd4")
  b.box(Vector3(-1.19,7.27,-1),Vector3(1.8,.74,.058),"f13d31" if i%2 else "f1bc3d")
  for side in [-1,1]:
   for j in [-1,1]:
    b.box(Vector3(side*2.45,.76,j*2.41),Vector3(.28,3.4,.28),"a27c58")
    b.box(Vector3(side*2.22,4.12,-.78+1.77*j),Vector3(.19,1.49,.19),trim)
    b.box(Vector3(side*3,2.76,j*3),Vector3(.14,1.18,.14),trim)
   b.box(Vector3(side*3,3.34,0),Vector3(.15,.15,6.21),color)
   b.box(Vector3(side*2.24,3.34,3),Vector3(1.65,.15,.15),color)
   b.box(Vector3(side*.91,1.15,4.86),Vector3(.12,.16,4.6),"765744",Vector3(.51,0,0))
   b.box(Vector3(side*3,1.11,0),Vector3(.16,.19,5.52),"987055",Vector3(side*.39,0,0))
  for j in 11:b.box(Vector3(0,2.18-j*.2,3.22+j*.35),Vector3(2.28,.11,.39),trim)
  put(b.finish(world.buildings.material),world.placement(q),580)
  sign_at("RESCUE    /   0"+str(i+1),world.placement(q)+Vector3(0,2.96,1.12),.011)
  barrier(q,0,0,6.65,6.55)
  barrier(q,0,5,2.46,4.1)
 for x in [-243,-133,183,352]:
  var q=Vector2(x,509)
  var b=B.new()
  for s in [-1,1]:
   b.box(Vector3(s*4.7,1.04,0),Vector3(.14,3.13,.14),"ffc24e")
   b.box(Vector3(s*4.55,.064,0),Vector3(.094,.026,17.7),"fdf4cf")
   b.box(Vector3(0,.064,s*8.85),Vector3(9.14,.025,.1),"fdf4cf")
   world.streets.block(q+Vector2(4.7*s,0),.18)
  for j in 9:b.box(Vector3(0,1.48+j*.122,0),Vector3(9.4,.022 if j!=8 else .073,.02), "f9f4e7")
  for j in range(-25,26):b.box(Vector3(j*.18,1.97,0),Vector3(.015,.98,.021),"d6dad8")
  put(b.finish(world.buildings.material),world.placement(q),229)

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
 for i in 17:fauna.append(put(boar,world.placement(Vector2(3020,172)+Vector2.from_angle(i)*(14+i*6)),240))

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
    lamp.light_energy=10.5*g.climate.night
    lamp.reset_physics_interpolation()
    active+=1
    if active==lamps.size():break
  for j in range(active,lamps.size()):lamps[j].visible=false
 palm_material.set_shader_parameter("wind",g.climate.wind)
 for i in 2:
  var state=0 if red(i) else (1 if fmod(t,9.)>6.9 else 2)
  if signal_states[i]==state:continue
  signal_states[i]=state
  for j in 3:
   var c=Color(["ff351b","ffb612","21ee7b"][j])
   var m=light_materials[i*3+j]
   m.albedo_color=c if j==state else c*.065
   m.emission=c*2.7 if j==state else Color.BLACK
 const ROOSTS=[Vector2(0,542),Vector2(3020,172),Vector2(-1340,-5418),Vector2(2200,-1750)]
 for i in birds.size():
  var node=birds[i]
  var close=g.p.distance_squared_to(ROOSTS[i%4])<580.*580.
  if node.visible!=close:node.visible=close
  if not close:continue
  var angle=t*.134+i
  var q=Vector2.from_angle(angle)*(25+i%7*9)+ROOSTS[i%4]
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

func docks():
 for i in [2,3]:
  var q=world.piers[i][0]
  var at=Vector3(q.x,1.2,q.y)
  wharves.append(Rect2(q-Vector2(108,9),Vector2(106,62)))
  var b=B.new()
  b.box(Vector3(-55,-.68,22),Vector3(106,1.36,62),"8b9193",Vector3.ZERO,.82)
  for x in range(-105,0,10):
   for z in [-7,21,51]:
    b.box(Vector3(x,-6,z),Vector3(1.5,12,1.5),"433c38")
   b.box(Vector3(x,.34,52),Vector3(.56,.7,.56),"e4ad42")
   b.box(Vector3(x,.68,52),Vector3(.9,.19,.9),"293540")
   b.box(Vector3(x,.024,26),Vector3(6.5,.042,.24),"fff0ab")
  for x in [-83,-28]:
   for dx in [-8,8]:
    for z in [33,47]:
     b.box(Vector3(x+dx,18,z),Vector3(1.34,36,1.34),"ba462f")
     barrier(q,x+dx,z,1.96,1.96)
     b.box(Vector3(x+dx,2,z),Vector3(2.35,4,2.9),"314653")
    b.box(Vector3(x+dx,36,48),Vector3(1.3,2.,68),"ffd675")
    b.box(Vector3(x+dx,45,40),Vector3(1.1,19,1.1),"ba462f")
    for reach in [-23,39]:
     b.box(Vector3(x+dx,45,40+reach*.5),Vector3(.21,Vector2(18,reach).length(),.21),"28394a",Vector3(atan2(-reach,18),0,0))
   for z in [33,47]:b.box(Vector3(x,28,z),Vector3(17,1.5,2),"cd4f32")
   b.box(Vector3(x,31,62),Vector3(13,4,7),"e8e4db")
   b.box(Vector3(x,31,62),Vector3(13.4,2,7.3),"243845",Vector3.ZERO,.56)
   for dx in [-4,4]:b.box(Vector3(x+dx,21,62),Vector3(.13,17,.13),"282427")
   b.box(Vector3(x,12,62),Vector3(12,.69,4),"f9c752")
  for row in 4:
   for j in 6:
    var x=-96+j*15
    var z=2+row*5
    if (row+j+i)%5==0:continue
    barrier(q,x,z,12.7,3.41)
    for k in 1+posmod(j*7+row*3+i,4):
     var pos=Vector3(x,k*2.83+1.41,z)
     var hue=["a74a34","c79c43","17787e","bcbeb1","395885"][posmod(k*7+row+j*3+i,5)]
     b.box(pos,Vector3(12.4,2.8,3.1),hue)
     for rib in 19:b.box(pos+Vector3(-5.87+rib*.65,0,0),Vector3(.14,2.5,3.2),hue)
     for side in [-1,1]:
      b.box(pos+Vector3(6.24,0,.77*side),Vector3(.11,2.7,.1),"242d32")
  put(b.finish(world.buildings.material),at,1750)
  sign_at("MARINA    /    BOATS",at+Vector3(-2,2.9,10),.009,PI)


func intersections(w):
 var post=B.new()
 post.box(Vector3(0,2.86,0),Vector3(.16,5.72,.16),"293541")
 post.box(Vector3(-2.22,5.67,0),Vector3(4.57,.17,.17),"313946")
 post.box(Vector3(-4.16,4.86,0),Vector3(.56,1.59,.36),"172636")
 for j in 3:
  post.box(Vector3(-4.16,5.57-j*.48,.29),Vector3(.55,.048,.32),"14202b")
 var pole=post.finish(w.buildings.material)
 var bulbs=[]
 for i in 6:
  var material=StandardMaterial3D.new()
  material.emission_enabled=true
  light_materials.append(material)
  var lens=SphereMesh.new()
  lens.radius=.185
  lens.height=.37
  lens.radial_segments=12
  lens.rings=6
  lens.material=material
  bulbs.append(lens)
 for pair in w.atlas.signals:
  var q=Vector2(pair[0],pair[1])
  if reserve(q) or w.road(q)>1.6 or w.level(q)<1:continue
  var key=Vector2i((q/64.).floor())
  for u in range(-1,2):
   for v in range(-1,2):
    var id=key+Vector2i(u,v)
    if not signals.has(id):signals[id]=[]
    signals[id].append(q)
  for i in 4:
   var yaw=i*PI*.5
   var axis=1-i%2
   var p=q+Vector2(6.3,-6.3).rotated(-yaw)
   var node=put(pole,w.placement(p),248)
   node.rotation.y=yaw
   for j in 3:
    var lens=MeshInstance3D.new()
    lens.mesh=bulbs[axis*3+j]
    lens.position=Vector3(-4.16,5.34-j*.48,.231)
    lens.scale.z=.62
    lens.visibility_range_end=186
    node.add_child(lens)
   var crosswalk=B.new()
   var foot=q+Vector2(0,7.3).rotated(-yaw)
   if w.road(foot)>1.5:continue
   var along=Vector2.DOWN.rotated(-yaw)
   for j in range(-4,5):
    var at=foot+Vector2.RIGHT.rotated(-yaw)*j
    var slope=(w.level(at+along)-w.level(at-along))*.5
    crosswalk.box(Vector3(j,w.level(at)-w.level(foot)+.056,0),Vector3(.52,.037,2.05),"dbd8cb",Vector3(-atan(slope),0,0))
   put(crosswalk.finish(w.buildings.material),w.placement(foot),154).rotation.y=yaw
