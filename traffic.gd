extends RefCounted
var cars=[]
var routes=[]
var active=[]
var world
var factory
var tire= CylinderMesh.new()
const BATCHES=16
var remote_groups=[]
var nearby=[]
var phase=0
var anchor=Vector2.INF
var daylight_time=0.

func start(game):
 for i in BATCHES:remote_groups.append([])
 world=game.world
 factory=game.factory
 tire.top_radius=.46
 tire.bottom_radius=.46
 tire.height=.26
 tire.radial_segments=24
 tire.material=StandardMaterial3D.new()
 tire.material.albedo_color=Color("192024")
 for route in world.routes:
  if route[0]==4:continue
  var path=Curve2D.new()
  path.bake_interval=1.75
  for q in route[1]:path.add_point(q)
  routes.append(path)
  var count=ceili(path.get_baked_length()/149.)
  for i in count:
   var car={"path":path,"distance":path.get_baked_length()*(i+.3)/count,"sign":1 if i%2 else -1,"speed":0.,"limit":11.+i%5,"node":null,"style":(i*13+count)%120,"q":Vector2.ZERO}
   car.group=cars.size()%BATCHES
   car.last=0.
   remote_groups[car.group].append(car)
   cars.append(car)

func create(c):
 var node=factory.mount(world.harbor,factory.car_body(c.style))
 factory.detail_wheels(node,c.style,tire)
 c.node=node

func advance(c):
 var length=c.path.get_baked_length()
 var offset=c.distance+c.speed*c.sign*(daylight_time-c.last)
 c.last=daylight_time
 if offset<0 or offset>length:
  offset=fposmod(offset,2.*length)
  if offset>length:
   offset=2.*length-offset
   c.sign=-c.sign
 c.distance=offset
 return c.path.sample_baked(offset)

func tick(game,dt):
 if game.climate.hour<6. or game.climate.hour>=19.5:
  for c in active:c.node.visible=false
  active.clear()
  return
 daylight_time+=dt
 # Scan every group after a teleport. A 70 m buffer allows approaching
 # traffic to wake up before entering the original 340 m display radius.
 var refresh=anchor.distance_squared_to(game.p)>2500.
 if refresh or phase==0:anchor=game.p
 for k in (BATCHES if refresh else 1):
  var group=remote_groups[(phase+k)%BATCHES]
  for j in range(group.size()-1,-1,-1):
   var car=group[j]
   if advance(car).distance_squared_to(game.p)<410.*410.:
    nearby.append(car)
    group.remove_at(j)
   else:car.speed=car.limit
 phase=(phase+1)%BATCHES
 active.clear()
 for j in range(nearby.size()-1,-1,-1):
  var c=nearby[j]
  var route=c.path
  var length=route.get_baked_length()
  var q=advance(c)
  if q.distance_squared_to(game.p)>115600.:
   if c.node:c.node.visible=false
   c.speed=c.limit
   if q.distance_squared_to(game.p)>430.*430.:
    remote_groups[c.group].append(c)
    nearby.remove_at(j)
   continue
  var f=(route.sample_baked(minf(c.distance+2.,length))-route.sample_baked(maxf(c.distance-2.,0.))).normalized()*c.sign
  c.q=q+f.orthogonal()*1.93
  var target=c.limit*(1.-.43*game.climate.snow)
  var delta=game.p-c.q
  if world.coast.stop(c.q,f):target=0.
  if game.altitude<4 and abs(delta.cross(f))<2.2 and delta.dot(f)>0 and delta.dot(f)<10:target=0.
  for other in active:
   delta=other.q-c.q
   if delta.dot(f)>0 and delta.dot(f)<9 and abs(delta.cross(f))<2.3:target=0.
  c.speed=move_toward(c.speed,target,dt*(20 if target==0 else 4))
  var appearing=not c.node or not c.node.visible
  if not c.node:create(c)
  c.node.visible=true
  c.node.position=world.placement(c.q)
  c.node.rotation=Vector3(atan((world.level(c.q+f)-world.level(c.q-f))*.5),atan2(-f.x,-f.y),0.)
  if appearing:c.node.reset_physics_interpolation()
  active.append(c)

func blocked(q):
 for c in active:
  if c.q.distance_squared_to(q)<3.45:return true
 return false
