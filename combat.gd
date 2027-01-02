extends Node3D
const B=preload("res://geometry.gd")
var game
var weapons=[]
var current=-1
var ammo=0
var magazines={}
var cooldown=0.
var reload_left=0.
var recoil=0.
var hand
var mag
var flash
var hud=Label.new()
var reticle=Label.new()
var stars=0
var heat=0.
var life=100.
var population=[]
const WALKERS=100
const LOCAL_LIMIT=26
var cursor=0
var walkers=[]
var police=[]
var shots=[]
var marks=[]
var rng=RandomNumberGenerator.new()
var seconds=0.
var guards=[]
var trace_material=StandardMaterial3D.new()
var danger=false

func start(g):
 game=g
 rng.seed=85
 for i in 9:
  for j in 6:
   weapons.append({"title":["Cove","Helix","Lynx","Vector","Mesa","Orion","Dune","Vega","Apex"][i]+" "+["Pistol","SMG","Carbine","Shotgun","Marksman","LMG"][j],"cap":[12,30,24,6,5,65][j]+i,"rate":[.31,.085,.124,.82,1.1,.098][j]*(1.-i*.017),"damage":[32,17,26,19,89,22][j]+i,"reload":[1.2,1.7,2.,2.6,2.2,3.7][j],"cost":420+i*540+j*380,"kind":j})
 weapons.append({"title":"Breakwater Grenade","cap":1,"rate":1.2,"damage":140,"reload":1.5,"cost":1950,"kind":6})
 weapons.append({"title":"Atlas Launcher","cap":1,"rate":1.6,"damage":220,"reload":2.8,"cost":8900,"kind":7})
 for l in [hud,reticle]:
  g.label(l,Vector2(975,31),20)
  l.size.x=265
  l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 reticle.position=Vector2(625,345)
 reticle.size.x=30
 reticle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 reticle.text="+"
 flash=OmniLight3D.new()
 g.cam.add_child(flash)
 flash.position=Vector3(.21,-.13,-.81)
 flash.light_color=Color("ffb649")
 flash.omni_range=5
 flash.visible=false
 for i in WALKERS+8:
  var officer=i>=WALKERS
  var actor=g.world.model(self,"crew%d"%(i%3),Vector3.ZERO) if officer else g.world.citizens.person(self,Vector3.ZERO)
  if officer:
   var b=B.new()
   b.box(Vector3(0,1.31,0),Vector3(.53,.54,.36),"172947")
   b.box(Vector3(.12,1.45,.195),Vector3(.079,.099,.03),"ffdd73")
   b.box(Vector3(0,1.86,.05),Vector3(.39,.12,.42),"20324e")
   g.factory.mount(actor,b.finish(g.factory.finish))
   police.append(actor)
  actor.set_meta("officer",officer)
  actor.visible=false
  population.append(actor)
 for point in [Vector2(23,374),Vector2(23,382),Vector2(-2407,-3909),Vector2(-2393,-3909),Vector2(-2407,-4167),Vector2(-2393,-4167)]:
  var guard=g.world.model(self,"crew0",g.world.placement(point))
  var b=B.new()
  b.box(Vector3(0,1.31,0),Vector3(.54,.56,.41),"162942" if point.x>0 else "425433")
  b.box(Vector3(0,1.84,.02),Vector3(.395,.11,.47),"242c32")
  b.box(Vector3(.13,1.42,.22),Vector3(.065,.093,.04),"eab556")
  g.factory.mount(guard,b.finish(g.factory.finish))
  guard.set_meta("officer",true)
  guard.set_meta("home",point)
  guards.append(guard)
 trace_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 if not game.garage.arsenal.is_empty():equip(game.garage.arsenal[0])
 update_ui()

func equip(id):
 if is_instance_valid(hand):hand.queue_free()
 hand=null
 current=id
 reload_left=0.
 if id<0:return
 var spec=weapons[id]
 var k=spec.kind
 ammo=magazines.get(id,spec.cap)
 var b=B.new()
 var metal=["32363a","816348","53635c","222932","586875","6c604d","394f55","6d4b34","323f4a","4b563f"][id/6]
 var length=[.23,.39,.53,.61,.68,.54,.14,.74][k]
 var width=.065 if k<6 else .14
 b.box(Vector3(0,0,-length*.5),Vector3(width,.106,length),metal)
 b.box(Vector3(0,-.088,-.04),Vector3(.058,.18,.087),"27272c",Vector3(.18,0,0))
 if k!=6:
  b.box(Vector3(0,.018,-length),Vector3(width*.67,width*.63,.22),"16191f")
  b.box(Vector3(0,.067,-length+.05),Vector3(.014,.04,.018),"151e21")
  for j in 7:b.box(Vector3(0,.057,-.037-j*.022),Vector3(.055,.014,.011),"171c22")
  if k in [2,4,7]:b.box(Vector3(0,.105,-.18),Vector3(.068,.077,.19),"1c2328")
  if k==3:b.box(Vector3(0,-.041,-.43),Vector3(.075,.061,.21),"805637")
 b.box(Vector3(.018,-.1,.05),Vector3(.105,.139,.16),"453f37",Vector3(.2,.12,0))
 b.box(Vector3(.052,-.169,.19),Vector3(.13,.14,.26),"35536a",Vector3(.39,.19,0))
 hand=game.factory.mount(game.cam,b.finish(game.factory.finish))
 hand.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 b=B.new()
 b.box(Vector3.ZERO,Vector3(.049,.166,.074),"202931")
 mag=game.factory.mount(hand,b.finish(game.factory.finish))
 mag.visible=k in [1,2,4,5]

func cycle(step):
 var list=game.garage.arsenal
 if list.is_empty():return
 equip(list[posmod(list.find(current)+step,list.size())])

func crime(amount):
 stars=clampi(stars+amount,1,5)
 heat=23.+stars*6.

func reload_weapon():
 if current>=0 and ammo<weapons[current].cap and reload_left<=0:reload_left=weapons[current].reload

func mark(pos,color,size,duration,scale_y=1.):
 var mesh=SphereMesh.new()
 mesh.radius=size
 mesh.height=size*2
 mesh.radial_segments=8
 mesh.rings=4
 var mat=trace_material.duplicate()
 mat.albedo_color=Color(color)
 mesh.material=mat
 var n=game.factory.mount(self,mesh)
 n.position=pos
 n.scale.y=scale_y
 marks.append([n,duration])
 if marks.size()>88:marks.pop_front()[0].queue_free()
 return n

func damage(actor,amount):
 if actor.get_meta("down",false):return
 actor.set_meta("hp",actor.get_meta("hp",100.)-amount)
 var officer=actor.get_meta("officer",false)
 crime(2 if officer else 1)
 for j in 4:
  var dot=mark(actor.position+Vector3.UP*1.1,"9e2331",.034,.45)
  create_tween().tween_property(dot,"position",actor.position+Vector3(randf_range(-.5,.5),.04,randf_range(-.5,.5)),.32)
 if actor.get_meta("hp")<=0:
  actor.set_meta("down",true)
  actor.set_meta("revive",game.clock+36)
  var fall=create_tween()
  fall.tween_property(actor,"rotation:x",-1.52,.61).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
  mark(actor.position+Vector3(0,.034,0),"801c2b",.48,19,.03)

func surface(pos):
 var q=Vector2(pos.x,pos.z)
 var w=game.world
 if pos.y<=maxf(0.,w.floor_at(q)):return true
 if w.coast.bridge(q) and abs(pos.y-17.4)<.7:return true
 if w.coast.solid(q) and pos.y<w.level(q)+4:return true
 for lot in w.buildings.grid.get(Vector2i((q/40).floor()),[]):
  var d=w.buildings.local(lot,q).abs()-lot.half
  var gap=maxf(d.x,d.y)
  if gap<=.18 and pos.y<lot.node.position.y+lot.get("height",4.5):
   if gap>-.35 or pos.y>lot.node.position.y+3.7:return true
 return false

func strike(origin,dir,amount):
 var nearest=154.
 var target
 for actor in population+guards+game.world.people:
  if not actor.visible or actor.get_meta("down",false):continue
  var diff=actor.position-origin
  var distance=diff.dot(dir)
  if distance<0 or distance>nearest:continue
  var local_hit=dir*distance-diff
  if local_hit.y>=0 and local_hit.y<1.95 and Vector2(local_hit.x,local_hit.z).length()<.41:
   nearest=distance
   target=actor
 for i in range(1,ceili(nearest*3)):
  var pos=origin+dir*(i/3.)
  if surface(pos):
   mark(pos-dir*.12,"2f2423",.084,13)
   return
 if target:damage(target,amount)

func fire():
 var tank=game.ride==0 and game.factory.selected[0]==121
 if not tank and (game.ride>=0 or current<0 or reload_left>0.):return
 if cooldown>0:return
 if ammo==0 and not tank:
  reload_weapon()
  return
 var spec=weapons[55 if tank else current]
 if not tank:
  ammo-=1
  magazines[current]=ammo
 cooldown=spec.rate
 recoil=1.
 if stars==0:crime(1)
 else:heat=maxf(heat,20.)
 game.fx.tone_pitch(280 if spec.kind<3 else 130,27,.34,.64)
 game.fx.tone_pitch(1700,96,.12,.22)
 var dir=-game.cam.global_basis.z
 var origin=game.cam.global_position
 if tank:
  origin=game.fleet[0].position+Vector3.UP*2
  dir=-game.fleet[0].global_basis.z
 if spec.kind>=6:
  var grenade=spec.kind==6
  var node=mark(origin+dir*.7,"4c5f43" if grenade else "ff924a",.115,6.)
  shots.append([node,dir*(17. if grenade else 66.)+Vector3.UP*(5. if grenade else 0.),grenade,3.,spec.damage])
 else:
  for j in (7 if spec.kind==3 else 1):
   var aim=dir+Vector3(randf(),randf(),randf())*(.083 if spec.kind==3 else .005)-Vector3.ONE*(.0415 if spec.kind==3 else .0025)
   strike(origin,aim.normalized(),spec.damage)

func projectiles(dt):
 for shot in shots.duplicate():
  var n=shot[0]
  if not is_instance_valid(n):
   shots.erase(shot)
   continue
  shot[3]-=dt
  if shot[2]:shot[1].y-=dt*12.
  var hit=false
  for i in 4:
   n.position+=shot[1]*dt*.25
   if surface(n.position):
    hit=true
    break
  for a in population+guards+game.world.people:
   if a.visible and n.position.distance_to(a.position+Vector3.UP)<.82:hit=true
  if hit or shot[3]<=0:
   var blast=mark(n.position,"ff9a39",.47,.24)
   create_tween().tween_property(blast,"scale",Vector3.ONE*7.,.19)
   game.fx.tone_pitch(107,20,.91,.81)
   for a in population+guards+game.world.people:
    if a.visible and a.position.distance_to(n.position)<8:damage(a,shot[4])
   if game.cam.position.distance_to(n.position)<6:life-=55
   n.visible=false
   shots.erase(shot)
 for m in marks.duplicate():
  m[1]-=dt
  if m[1]<=0:
   m[0].queue_free()
   marks.erase(m)

func update_ui():
 hud.visible=game.playing
 reticle.visible=game.playing and current>=0 and game.ride<0
 hud.text="$%d     •     %d HP"%[game.garage.cash,ceili(life)]
 if stars:hud.text+="\n"+"★".repeat(stars)
 if reticle.visible:hud.text+="\n"+weapons[current].title+"   "+("Reloading" if reload_left>0 else str(ammo))

func animate(dt):
 if not hand or current<0:return
 hand.visible=game.ride<0
 var load_phase=sin(PI*reload_left/weapons[current].reload)
 hand.position=Vector3(.212,-.178-.14*load_phase+.009*sin(game.step*2),-.34+.076*recoil)
 hand.rotation=Vector3(.18*recoil+.48*load_phase,.035,.72*load_phase)
 mag.position=Vector3(0,-.12-.23*load_phase,-.16)
 if reload_left>0:
  reload_left=maxf(0,reload_left-dt)
  if reload_left==0:
   ammo=weapons[current].cap
   magazines[current]=ammo

func refresh_walkers():
 var w=game.world
 for i in range(walkers.size()-1,-1,-1):
  var actor=walkers[i]
  if game.location(actor).distance_squared_to(game.p)>149.*149. and not actor.get_meta("down",false):
   actor.visible=false
   walkers.remove_at(i)
 # Reuse the full cast, with a bounded number of arrivals per update.
 var arrivals=0
 for attempt in 36:
  if walkers.size()>=LOCAL_LIMIT or arrivals>=4:break
  var q=game.p+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(38.,127.)
  var d=w.road(q)
  if d<6. or (d>8.5 and attempt%5!=0):continue
  if not w.footpath(q) or w.buildings.near_lot(q,.6) or game.traffic.blocked(q):continue
  if crowded(q,null,64.):continue
  var actor=population[cursor]
  cursor=(cursor+1)%WALKERS
  if actor.visible:continue
  actor.position=w.placement(q)
  actor.set_meta("heading",rng.randf()*TAU)
  actor.set_meta("turn_at",0.)
  actor.visible=true
  actor.reset_physics_interpolation()
  walkers.append(actor)
  arrivals+=1

func crowded(q,actor,r2):
 for other in walkers:
  if other!=actor and q.distance_squared_to(game.location(other))<r2:return true
 return false

func follow_path(actor,q,f,panic):
 if game.clock<actor.get_meta("turn_at",0.) and not panic:return f
 var w=game.world
 var d=w.road(q)
 if d<10.:
  var normal=Vector2(w.road(q+Vector2.RIGHT)-w.road(q-Vector2.RIGHT),w.road(q+Vector2.DOWN)-w.road(q-Vector2.DOWN)).normalized()
  if normal!=Vector2.ZERO:
   var along=normal.orthogonal()
   if along.dot(f)<0.:along=-along
   f=(along+normal*clampf((7.-d)*.44,-.7,.7)).normalized()
 for turn in [0.,PI*.5,-PI*.5,PI]:
  var dir=f.rotated(turn)
  var ahead=q+dir*1.55
  if not w.footpath(ahead) or crowded(ahead,actor,2.25):continue
  actor.set_meta("heading",dir.angle())
  actor.set_meta("turn_at",game.clock+rng.randf_range(.35,.73))
  return dir
 return Vector2.ZERO

func tick(dt):
 seconds-=dt
 recoil*=exp(-dt*19)
 cooldown-=dt
 heat-=dt
 if heat<=0 and stars>0:
  stars-=1
  heat=6.
 if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):fire()
 flash.visible=recoil>.54
 flash.light_energy=recoil*6
 animate(dt)
 projectiles(dt)
 var inside=(game.p-game.world.coast.BASE).abs()
 danger=inside.x<136 and inside.y<135 and game.altitude<80
 if danger and stars<3:crime(3)
 if seconds<=0:
  seconds=.17
  update_ui()
  refresh_walkers()
  for i in range(WALKERS,population.size()):
   var a=population[i]
   if a.get_meta("down",false):continue
   if i-WALKERS>=stars+int(danger)*3:
    a.visible=false
    continue
   if a.visible and game.location(a).distance_to(game.p)<105:continue
   a.visible=false
   for j in 7:
    var q=game.p+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(25,61)
    if not game.world.footpath(q):continue
    a.position=game.world.placement(q)
    a.visible=true
    a.reset_physics_interpolation()
    a.set_meta("heading",rng.randf()*TAU)
    break
 for a in walkers+police+guards+game.world.people:
  if a.get_meta("down",false):
   if game.clock>=a.get_meta("revive"):
    a.set_meta("down",false)
    a.set_meta("hp",100.)
    a.rotation.x=0
   continue
  if not a.visible:continue
  var q=game.location(a)
  var delta=game.p-q
  var d=delta.length()
  if d>155:continue
  var officer=a.get_meta("officer",false)
  if game.ride<2 and game.ride>=0 and abs(game.speed)>6 and d<1.8:
   damage(a,abs(game.speed)*14)
   game.speed*=.76
   continue
  var panic=stars>0 and d<28 and not officer
  if panic!=a.get_meta("fleeing",false):a.set_meta("fleeing",panic)
  if a.has_meta("home"):
   var home=a.get_meta("home")
   if stars==0 or d>62:
    a.position=game.world.placement(q.move_toward(home,dt*2))
    if d<9:a.rotation.y=lerp_angle(a.rotation.y,atan2(delta.x,delta.y),1-exp(-dt*2))
    continue
  elif not panic and a.has_meta("story"):continue
  var f=delta.normalized() if officer else (-delta.normalized() if panic else Vector2.from_angle(a.get_meta("heading",0.)))
  if officer and not game.interiors.storey and d<16 and game.altitude<4 and game.clock>a.get_meta("attack",0.):
   var clear=true
   for j in range(1,16):
    if surface((a.position+Vector3.UP*1.6).lerp(game.cam.position,j/16.)):clear=false
   if clear:
    a.find_child("Arm0",true,false).rotation.x=-1.41
    a.set_meta("attack",game.clock+1.65)
    game.fx.tone_pitch(246,41,.2,.25)
    life-=4.+stars
    game.kick=.24
  if not officer:f=follow_path(a,q,f,panic)
  var next=q+f*dt*(4.9 if officer or panic else 1.37)
  if f!=Vector2.ZERO and (game.world.allowed(next) if officer else game.world.footpath(next)) and not game.traffic.blocked(next):
   if not officer or d>4:a.position=game.world.placement(next)
  else:
   a.set_meta("turn_at",0.)
   a.set_meta("heading",(-f).angle())
  a.rotation.y=lerp_angle(a.rotation.y,atan2(f.x,f.y),1.-exp(-dt*7))
  for j in 2:
   var leg=a.get_child(j+1)
   leg.rotation.x=sin(game.clock*(11 if panic or officer else 7)+j*PI)*.32
   leg.position.z=-.93*sin(leg.rotation.x)
   leg.position.y=.93*(1.-cos(leg.rotation.x))
   if not officer:a.get_node("Torso/Arm%d"%j).rotation.x=-leg.rotation.x*.75
 if life<=0:
  stars=0
  life=100.
  game.recover()
  game.say("Recovered at South Beach")
 elif stars==0:life=minf(100.,life+dt*2)
