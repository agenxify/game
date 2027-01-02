extends RefCounted
const BLOCK=preload("res://geometry.gd")
const TITLES=["Cottage","Farmhouse","Boatworks","Market hall","Harbor café","Bayview Mall","Ranch","Outfitters"]
const WALLS=["c99862","91a899","bb6545","e1ce9e","588993","b1bab4","964934","517080"]
var material=ShaderMaterial.new()
var mask
var grid={}
var rooms={}
var arch=preload("res://architecture.gd").new()
var lamps=[]
var marquees=[]
var elapsed=1.
var indoor=false
var lots=[]
var residents=[]
var w

func build(world):
 w=world
 material.shader=preload("res://town.gdshader")
 material.set_shader_parameter("stone",preload("res://art/surfaces.png"))
 var image=Image.create(2048,2048,false,Image.FORMAT_R8)
 for i in world.atlas.lots.size():
  var spec=world.atlas.lots[i]
  var k=int(spec[2])
  var lot={"q":Vector2(spec[0],spec[1]),"angle":spec[3],"half":Vector2(spec[4],spec[5])*.5,"type":k,"number":i}
  lots.append(lot)
  image.fill_rect(Rect2i(Vector2i((lot.q-world.MID)/4)+Vector2i(1017,1017),Vector2i(15,15)),Color.WHITE)
  var key=Vector2i((lot.q/40).floor())
  for dx in range(-1,2):
   for dz in range(-1,2):
    var id=key+Vector2i(dx,dz)
    if not grid.has(id):grid[id]=[]
    grid[id].append(lot)
  var house=MeshInstance3D.new()
  world.harbor.add_child(house)
  house.position=w.placement(lot.q)
  house.rotation.y=lot.angle
  lot.node=house
  arch.build(lot,w)
  var key_room=[k,lot.half,lot.office,lot.number if lot.number<3 else -1]
  if not rooms.has(key_room):rooms[key_room]=furnish(lot)
  lot.boxes=rooms[key_room].boxes
  arch.stamp(house,rooms[key_room].mesh,Vector3.ZERO,86)
  if i%16==3:
   var title=["Rowan","Ada","Beau","Kim","Ari","Riley","Sunny","Dale","Alma","Lee","Olive","Mateo","Rosa","Jay","Hana","Bess","Blair","Tao","Rae","Isa","Nina","Pablo","Maya","Leo"][(i/16)%24]
   var person=w.resident(front_door(lot,2.3),i/16+1,title)
   residents.append([lot,person])
 mask=ImageTexture.create_from_image(image)
 for i in 6:
  var bulb=OmniLight3D.new()
  world.harbor.add_child(bulb)
  bulb.omni_range=10.
  bulb.omni_attenuation=1.31
  bulb.visible=false
  marquees.append(bulb)
 for i in 8:
  var light=OmniLight3D.new()
  world.harbor.add_child(light)
  light.light_color=Color("ffd493")
  light.omni_range=8
  light.visible=false
  lamps.append(light)

func furnish(lot):
 var b=BLOCK.new()
 var r=lot.half
 var collision=[]
 for s in [-1,1]:
  var x=r.x*.52*s
  var wood="835535"
  var fabric=["396378","bc753f","065766","8f4940"][lot.type%4]
  var cream="efe3ca"
  if lot.house:
   # Dining pavilion and conversation pit on opposite sides of the entrance.
   b.box(Vector3(x,.093,0),Vector3(9,.04,9.5),fabric)
   for k in [-1,1]:
    b.box(Vector3(x,.51,3.1*k),Vector3(5.3,.72,1.27),cream)
    b.box(Vector3(x,.91,3.66*k),Vector3(5.3,1.1,.29),fabric)
    for j in [-1,0,1]:
     b.box(Vector3(x+1.6*j,.88,3.1*k),Vector3(1.47,.25,1.03),cream)
     b.box(Vector3(x+1.6*j,1.21,3.32*k),Vector3(.79,.64,.28),fabric,Vector3(-.18*k,.1,.11*j))
    collision.append(Rect2(x-2.87,k*3.1-.96,5.74,1.92))
   b.box(Vector3(x,.51,0),Vector3(3.71,.16,1.6),wood)
   for k in [-1,1]:b.box(Vector3(x+k*1.5,.32,0),Vector3(.16,.51,1.2),wood)
   collision.append(Rect2(x-2.1,-1,4.2,2))
   for k in 8:
    b.box(Vector3(x-3+k*.85,2.6,-r.y+.24),Vector3(.42,3.4+.72*sin(k),.2),wood)
   b.box(Vector3(x,2.4,-r.y+.43),Vector3(4.4,2.6,.19),"19313d")
  else:
   var w=r.x*.56
   b.box(Vector3(x,.56,0),Vector3(w,.99,1.4),wood)
   b.box(Vector3(x,1.09,0),Vector3(w+.13,.12,1.52),cream)
   collision.append(Rect2(x-w*.5-.23,-.94,w+.46,1.88))
   for j in 12:
    b.box(Vector3(x+(j-5.5)*w/12.,.55,.74),Vector3(.063,.93,.091),"c6975b")
   b.box(Vector3(x+1.36,1.42,0),Vector3(.67,.48,.19),"202e39",Vector3(-.18,0,0))
   b.box(Vector3(x+1.36,1.41,.107),Vector3(.58,.39,.04),"48928e",Vector3(-.18,0,0),.31)
   if lot.number<3:
    var paint=["9a6836","414955","21395d"][lot.number]
    b.box(Vector3(x,2.24,-r.y+.35),Vector3(w,3.06,.33),paint,Vector3.ZERO,.9)
    for j in range(-6,7):
     b.box(Vector3(x+j*.55,2.22,-r.y+.58),Vector3(.13,2.81,.13),"c2aa7c")
    b.box(Vector3(x,2.1,-r.y+.69),Vector3(w*.69,1.78,.13),"193346",Vector3.ZERO,.32)
    continue
   var rear=-r.y+1.48
   for j in 5:
    b.box(Vector3(x,.52+.59*j,rear),Vector3(w,.08,.7),wood)
    for k in 9:
     var at=Vector3(x+(k-4)*.7,.74+.59*j,rear)
     b.box(at,Vector3(.19,.36,.19),["2b6051","a55826","4b6741","cf8e2b"][(j+k)%4])
     b.box(at+Vector3.UP*.22,Vector3(.083,.13,.082),"9a724b")
     b.box(at+Vector3(0,0,.099),Vector3(.145,.16,.012),cream)
   collision.append(Rect2(x-w*.5-.22,rear-.6,w+.44,1.2))
   if lot.office:
    for j in [-1,1]:
     b.box(Vector3(x+1.9*j,2.7,-r.y+.23),Vector3(2.7,2.12,.2),"345466")
     for k in 8:b.box(Vector3(x+1.9*j-.98+k*.27,2.65+sin(k)*.39,-r.y+.39),Vector3(.13,.63,.12),cream)
  for k in [-1,1]:
   b.box(Vector3(x,4.31,r.y*.48*k),Vector3(.058,1.31,.058),wood)
   b.box(Vector3(x,3.66,r.y*.48*k),Vector3(1.18,.19,1.18),"ffdf9a",Vector3(0,.78,0),.16)
   b.box(Vector3(x,3.74,r.y*.48*k),Vector3(1.28,.19,1.28),wood,Vector3(0,.78,0))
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
  for rect in lot.boxes:
   if rect.has_point(v):return true
 return false

func tick(q,dt,night):
 indoor=near_lot(q,-.12)
 elapsed+=dt
 if elapsed<.22:return
 elapsed=0.
 var i=0
 var lit=0
 var nearby=grid.get(Vector2i((q/40).floor()),[])
 for lot in nearby:
  if lot.house or night<.01 or lit>=marquees.size():continue
  var door=front_door(lot,3.1)
  var dist=door.distance_to(q)
  if dist>49.:continue
  var light=marquees[lit]
  light.position=Vector3(door.x,lot.node.position.y+3.18,door.y)
  light.light_color=Color(arch.ACCENT[lot.style])
  light.light_energy=4.75*night*(1.-smoothstep(34.,49.,dist))
  light.visible=true
  light.reset_physics_interpolation()
  lit+=1
 for j in range(lit,marquees.size()):marquees[j].visible=false
 for lot in nearby:
  if lot.q.distance_to(q)>34:continue
  if i+3>lamps.size():break
  for side in [-1,0,1]:
   var lamp=lamps[i]
   lamp.position=lot.node.position+Vector3(side*lot.half.x*.53,3.52,0).rotated(Vector3.UP,lot.angle)
   lamp.light_energy=3.6+night*1.25
   lamp.omni_range=14
   lamp.visible=true
   i+=1
 for j in range(i,lamps.size()):lamps[j].visible=false

# Residents walk through the open entrances to shelter after dusk and during storms.
func routines(game,dt):
 for row in residents:
  var lot=row[0]
  var actor=row[1]
  if lot.q.distance_squared_to(game.p)>19600:continue
  if actor.get_meta("down",false) or actor.get_meta("fleeing",false):continue
  var p=game.location(actor)
  var distance=game.p.distance_to(p)
  if actor==w.crew and distance<5:continue
  var phase=game.clock*.15+lot.number
  var shelter=game.climate.night>.42 or game.climate.rain>.45
  var target=front_door(lot,-2.15 if shelter else (1.75+maxf(0.,sin(phase))*3.2))
  var walking=target.distance_to(p)>.06
  var q=p.move_toward(target,dt*1.29)
  if walking and w.footpath(q) and not game.traffic.blocked(q):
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
