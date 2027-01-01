extends RefCounted
const BLOCK=preload("res://geometry.gd")
const TITLES=["Cottage","Farmhouse","Boatworks","Market hall","Harbor café","Bayview Mall","Ranch","Outfitters"]
const WALLS=["c99862","91a899","bb6545","e1ce9e","588993","b1bab4","964934","517080"]
var material=ShaderMaterial.new()
var mask
var grid={}
var rooms={}
var plans={}
var lamps=[]
var elapsed=1.
var indoor=false
var lots=[]
var residents=[]
var w

func build(world):
 w=world
 material.shader=preload("res://town.gdshader")
 material.set_shader_parameter("stone",preload("res://art/surfaces.png"))
 var image=Image.create(1024,1024,false,Image.FORMAT_R8)
 for i in world.atlas.lots.size():
  var spec=world.atlas.lots[i]
  var k=int(spec[2])
  var lot={"q":Vector2(spec[0],spec[1]),"angle":spec[3],"half":Vector2(spec[4],spec[5])*.5,"type":k,"number":i}
  lots.append(lot)
  image.fill_rect(Rect2i(Vector2i((lot.q-world.MID)/4)+Vector2i(509,509),Vector2i(8,8)),Color.WHITE)
  var key=Vector2i((lot.q/40).floor())
  for dx in range(-1,2):
   for dz in range(-1,2):
    var id=key+Vector2i(dx,dz)
    if not grid.has(id):grid[id]=[]
    grid[id].append(lot)
  var design=k*4+i%4
  if not plans.has(design):plans[design]=make_house(k,lot.half,i%4)
  var house=MeshInstance3D.new()
  house.mesh=plans[design]
  world.harbor.add_child(house)
  house.position=w.placement(lot.q)
  house.rotation.y=lot.angle
  house.visibility_range_end=780
  lot.node=house
  if k in [2,3,4,5,7]:
   var signboard=Label3D.new()
   signboard.text=TITLES[k].to_upper()
   signboard.position=Vector3(0,3.18,lot.half.y+.26)
   signboard.font_size=58
   signboard.pixel_size=.009
   signboard.modulate=Color("ffebbc")
   signboard.outline_size=4
   signboard.visibility_range_end=85
   house.add_child(signboard)
  if not rooms.has(k):rooms[k]=furnish(k,lot.half)
  var interior=MeshInstance3D.new()
  house.add_child(interior)
  interior.mesh=rooms[k].mesh
  interior.visibility_range_end=58
  if i%27==0:
   var title=["Rowan","Ada","Beau","Kim","Ari","Riley","Sunny","Dale","Alma","Lee","Olive","Mateo","Rosa","Jay","Hana","Bess","Blair","Tao","Rae","Isa","Nina","Pablo","Maya","Leo"][(i/27)%24]
   var person=w.resident(front_door(lot,2.3),i/27+1,title)
   residents.append([lot,person])
 mask=ImageTexture.create_from_image(image)
 for i in 8:
  var light=OmniLight3D.new()
  world.harbor.add_child(light)
  light.light_color=Color("ffd493")
  light.omni_range=8
  light.visible=false
  lamps.append(light)

func make_house(k,r,variant):
 var b=BLOCK.new()
 var x=r.x
 var z=r.y
 var shop=k in [2,3,4,5,7]
 var h=4.15 if shop else 3.18
 var color=["e1ece7","efd5bd","e0e2dc","9bb7b6"][variant]
 var trim="f0dec3"
 var wood="5e4533"
 var roof=["394345","72412f","41585c","534339"][variant]
 b.box(Vector3(0,-.49,0),Vector3(2*x,1.14,2*z),wood)
 b.box(Vector3(0,h*.5,-z),Vector3(2*x,h,.25),color)
 b.box(Vector3(0,(h+2.45)*.5,z),Vector3(2*x,h-2.45,.24),color)
 for s in [-1,1]:
  b.box(Vector3(s*x,h*.5,0),Vector3(.24,h,2*z),color)
  b.box(Vector3(s*(x+1.21)*.5,1.225,z),Vector3(x-1.21,2.45,.24),color)
  b.box(Vector3(s*1.22,1.2,z),Vector3(.17,2.48,.43),trim)
  for t in [-1,1]:
   b.box(Vector3(s*x,h*.5,t*z),Vector3(.33,h,.34),trim)
   var pane_width=2.6 if shop else 1.53
   var center=Vector3(s*(x+1)*.5,1.64,t*(z+.14))
   b.box(center,Vector3(pane_width+.22,1.69,.08),trim)
   b.box(center+Vector3(0,0,t*.065),Vector3(pane_width,1.45,.07),"39566b",Vector3.ZERO,.25)
   b.box(center+Vector3(0,0,t*.105),Vector3(.072,1.51,.055),trim)
   b.box(center+Vector3(0,.26,t*.106),Vector3(pane_width,.072,.055),trim)
   b.box(Vector3(s*(x+.135),1.57,t*z*.48),Vector3(.09,1.43,1.79),"416070",Vector3.ZERO,.25)
  if not shop:
   b.box(Vector3(s*(x*.5+.14),h+.61,0),Vector3(x+.75,.24,z*2+1.03),roof,Vector3(0,0,-s*atan(1.22/x)),.6)
 b.box(Vector3(0,h,0),Vector3(x*2+.9,.24,z*2+.97),roof,Vector3.ZERO,.6)
 if not shop:
  for i in 7:
   b.box(Vector3(0,h+.1+i*.16,0),Vector3(x*2*(1.-float(i)/7),.192,z*2),color)
  b.box(Vector3(x*.49,h+.69,-z*.4),Vector3(.79,2.11,.89),"764f43")
 else:
  b.box(Vector3(0,3.18,z+.14),Vector3(6.,.78,.2),"213944")
  for i in 13:
   b.box(Vector3((i-6)*.45,2.58,z+.61),Vector3(.452,.12,1.28),trim if i%2 else roof,Vector3(.12,0,0),.6)
 b.box(Vector3(0,h-.17,0),Vector3(.84,.12,.44),"fef5dd",Vector3.ZERO,.25)
 return b.finish(material)

func furnish(k,r):
 var b=BLOCK.new()
 var collision=[]
 var wood="774f39"
 var cream="eddbb3"
 if k in [0,1,6]:
  # Bed, quilt, table, dining bench, cabinets and a divider.
  var p=Vector3(-r.x+1.4,.36,-r.y+1.67)
  b.box(p,Vector3(2,.6,2.54),wood)
  b.box(p+Vector3.UP*.39,Vector3(2.06,.21,2.58),"779698")
  b.box(p+Vector3(0,.57,-.86),Vector3(1.61,.18,.55),cream)
  collision.append(Rect2(p.x-1.2,p.z-1.45,2.4,2.9))
  b.box(Vector3(-r.x+1.6,1.5,.39),Vector3(3.25,3,.14),cream)
  collision.append(Rect2(-r.x,.15,3.4,.5))
  b.box(Vector3(r.x-1.43,.78,0),Vector3(1.52,.15,2.3),wood)
  for side in [-1,1]:
   for end in [-1,1]:
    b.box(Vector3(r.x-1.43+.59*side,.4,end*.9),Vector3(.1,.77,.1),wood)
  b.box(Vector3(r.x-2.57,.3,0),Vector3(.55,.47,1.77),"5b746e")
  collision.append(Rect2(r.x-3,-1.3,2.56,2.6))
  b.box(Vector3(0,.09,1.65),Vector3(2.14,.035,1.55),"a65433")
 else:
  for side in [-1,1]:
   for j in (3 if k in [3,5] else 2):
    var px=side*(r.x*.54)
    var pz=(j-1)*3.52
    b.box(Vector3(px,.52,pz),Vector3(r.x*.58,.9,1.21),wood)
    b.box(Vector3(px,1.,pz),Vector3(r.x*.62,.12,1.24),cream)
    collision.append(Rect2(px-r.x*.31-.16,pz-.8,r.x*.62+.32,1.6))
    for i in 5:
     var goods=["bf6047","678f6e","c29a68","6896a1"]
     b.box(Vector3(px+(i-2)*.54,1.24,pz),Vector3(.36,.36+.13*sin(i*4.),.47),goods[(i+k+j)%4])
   if k==5:
    b.box(Vector3(side*2.1,2,-2),Vector3(.41,4,.41),cream)
    collision.append(Rect2(side*2.1-.36,-2.36,.72,.72))
 b.box(Vector3(0,1.37,-r.y+.6),Vector3(4.85,2.6,.85),wood)
 for i in 4:
  b.box(Vector3(0,.67+i*.51,-r.y+1.08),Vector3(4.71,.09,.34),cream)
  for j in 12:
   b.box(Vector3(-1.95+j*.34,.91+i*.51,-r.y+1.07),Vector3(.23,.36,.29),WALLS[(j*i+k+j)%8])
 collision.append(Rect2(-2.61,-r.y,5.22,1.44))
 return {"mesh":b.finish(material),"boxes":collision}

func local(lot,q):
 return (q-lot.q).rotated(lot.angle)
func near_lot(q,pad):
 for lot in grid.get(Vector2i((q/40).floor()),[]):
  var d=local(lot,q).abs()-lot.half
  if max(d.x,d.y)<pad:return true
 return false
func front_door(lot,d):
 return lot.q+Vector2(0,lot.half.y+d).rotated(-lot.angle)
func nearest_home(q):
 var best=INF
 var result
 for lot in lots:
  if lot.type not in [0,1,6]:continue
  var d=q.distance_squared_to(lot.q)
  if d<best:
   best=d
   result=lot
 return result
func solid(q,vehicle):
 for lot in grid.get(Vector2i((q/40).floor()),[]):
  var v=local(lot,q)
  var d=v.abs()-lot.half
  if max(d.x,d.y)>.34:continue
  if vehicle:return true
  if max(d.x,d.y)>-.34 and not (v.y>0 and abs(v.x)<.94):return true
  for rect in rooms[lot.type].boxes:
   if rect.has_point(v):return true
 return false

func tick(q,dt,night):
 indoor=near_lot(q,-.12)
 elapsed+=dt
 if elapsed<.22:return
 elapsed=0.
 var i=0
 for lot in grid.get(Vector2i((q/40).floor()),[]):
  if lot.q.distance_to(q)>34:continue
  if i==lamps.size():break
  var lamp=lamps[i]
  lamp.position=lot.node.position+Vector3(0,2.61,0)
  lamp.light_energy=2.18+night*1.82
  lamp.visible=true
  i+=1
 for j in range(i,lamps.size()):lamps[j].visible=false

# Residents walk through the open entrances to shelter after dusk and during storms.
func routines(game,dt):
 for row in residents:
  var lot=row[0]
  var actor=row[1]
  if actor.get_meta("down",false) or actor.get_meta("fleeing",false):continue
  var p=game.location(actor)
  var distance=game.p.distance_to(p)
  if actor==w.crew and distance<5:continue
  var phase=game.clock*.15+lot.number
  var shelter=game.climate.night>.42 or game.climate.rain>.45
  var target=front_door(lot,-2.15 if shelter else (1.75+maxf(0.,sin(phase))*3.2))
  var walking=target.distance_to(p)>.06
  var q=p.move_toward(target,dt*1.29)
  if walking and w.allowed(q) and not game.traffic.blocked(q):
   actor.position=w.placement(q)
   actor.rotation.y=lerp_angle(actor.rotation.y,atan2(q.x-p.x,q.y-p.y),1.-exp(-dt*6))
  else:walking=false
  if distance>85:continue
  for leg in 2:
   var limb=actor.get_child(1+leg)
   var swing=sin(game.clock*7.6+leg*PI) if walking else 0.
   limb.rotation.x=.27*swing
   limb.position.z=-.93*sin(limb.rotation.x)
   limb.position.y=.93*(1.-cos(limb.rotation.x))
   actor.find_child("Arm%d"%leg,true,false).rotation.x=-.08-.22*swing
