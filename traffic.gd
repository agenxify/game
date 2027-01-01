extends RefCounted
var cars=[]
var routes=[]
var active=[]
var world
var factory
var tire= CylinderMesh.new()
var timer=0.

func start(game):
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
   cars.append(car)

func create(c):
 var node=factory.mount(world.harbor,factory.car_body(c.style))
 for x in [-.965,.965]:
  for z in [-1.38,1.38]:
   var wheel=factory.mount(node,tire)
   wheel.position=Vector3(x,.46,z)
   wheel.rotation.z=PI*.5
 c.node=node

func tick(game,dt):
 active.clear()
 var day=game.climate.hour>=6. and game.climate.hour<19.5
 for c in cars:
  if not day:
   if c.node:c.node.visible=false
   continue
  var route=c.path
  var length=route.get_baked_length()
  c.distance+=c.speed*c.sign*dt
  if c.distance<0 or c.distance>length:
   c.distance=clampf(c.distance,0,length)
   c.sign=-c.sign
  var q=route.sample_baked(c.distance)
  if q.distance_squared_to(game.p)>115600.:
   if c.node:c.node.visible=false
   c.speed=c.limit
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
  if not c.node:create(c)
  c.node.visible=true
  c.node.position=world.placement(c.q)
  c.node.rotation=Vector3(atan((world.level(c.q+f)-world.level(c.q-f))*.5),atan2(-f.x,-f.y),0.)
  active.append(c)

func blocked(q):
 for c in active:
  if c.q.distance_squared_to(q)<3.45:return true
 return false
