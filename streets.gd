extends RefCounted
const PARTS=preload("res://geometry.gd")
var world
var street_material=ShaderMaterial.new()
var fans=[]
var ground_lights=[]
var beacon

func place(mesh,q,a=0.):
 var node=MeshInstance3D.new()
 node.mesh=mesh
 world.harbor.add_child(node)
 node.position=world.placement(q)
 node.rotation.y=a
 node.visibility_range_end=455
 return node

func block(q,r):
 var key=Vector2i((q/8).floor())
 if not world.obstacles.has(key):world.obstacles[key]=[]
 world.obstacles[key].append(Vector3(q.x,r,q.y))

func build(w):
 world=w
 street_material=w.buildings.material
 var b=PARTS.new()
 for side in [-1,1]:
  b.box(Vector3(side*.78,.32,0),Vector3(.1,.65,.58),"1a252e")
 for i in 4:b.box(Vector3(0,.59,i*.153-.22),Vector3(2.,.105,.14),"ce8852")
 for i in 3:b.box(Vector3(0,.78+i*.17,-.31),Vector3(2.,.14,.11),"b07b45")
 var bench=b.finish(street_material)
 b=PARTS.new()
 for i in 4:b.box(Vector3(i*2.-3.,.44,0),Vector3(.15,1.09,.15),"684634")
 for y in [.34,.78]:b.box(Vector3(0,y,.086),Vector3(6.3,.105,.106),"d4b780")
 var fence=b.finish(street_material)
 b=PARTS.new()
 b.box(Vector3(0,.27,0),Vector3(1.39,.51,1.39),"98694a")
 b.box(Vector3(0,.51,0),Vector3(1.47,.12,1.47),"374342")
 var beds=[]
 var planter=b.finish(street_material)
 for lot in w.buildings.lots:
  for sign_x in [-1,1]:
   for j in 6:
    var x=sign_x*(6.+6.7*(j/3)+(j%3-1)*1.24)*lot.half.x/16.
    var loc=lot.node.to_global(Vector3(x,.57,lot.half.y+5.1))
    beds.append(Transform3D(Basis(Vector3.UP,j+lot.angle).scaled(Vector3.ONE*(.93+.17*sin(j+lot.number))),loc))
  var toward=Vector2.DOWN.rotated(-lot.angle)
  var side=Vector2.RIGHT.rotated(-lot.angle)
  var midpoint=w.buildings.front_door(lot,1.32)
  if lot.type in [3,4,5,7]:
   for sign_x in [-1,1]:
    var q=midpoint+side*(lot.half.x-1.1)*sign_x
    if w.road(q)>6:
     place(planter,q,lot.angle)
     beds.append(Transform3D(Basis.IDENTITY,w.placement(q)+Vector3.UP*.58))
     block(q,.88)
   var seat=midpoint+side*2.94
   if w.road(seat)>6:
    place(bench,seat,lot.angle)
    for i in [-1,0,1]:block(seat+side*i*.72,.53)
  elif lot.type in [0,1,6]:
   for sign_x in [-1,1]:
    var q=midpoint+side*(lot.half.x+1.65)*sign_x-toward*lot.half.y
    if w.road(q)<10:continue
    place(fence,q,lot.angle+PI*.5)
    for i in 7:block(q+toward*(i-3.),.57)
 for side in [-1,1]:
  for j in 7:
   var q=Vector2(side*7.93,543-j*10.6)
   if w.road(q)<5:continue
   place(planter,q,side*PI*.5)
   beds.append(Transform3D(Basis.IDENTITY,w.placement(q)+Vector3.UP*.58))
   block(q,.82)
   if j%2==0:
    var seat=q+Vector2.UP*2.43
    place(bench,seat,-side*PI*.5)
    for i in [-1,0,1]:block(seat+Vector2.DOWN*i*.78,.53)
 var garden=preload("res://groves.gd").new()
 var blossoms=garden.material(w,preload("res://art/blossom.png"),6)
 w.batches(garden.floor_plant(blossoms,true),beds,235,96)
 # A line of turbines on the interior ridges.
 b=PARTS.new()
 b.box(Vector3(0,16,0),Vector3(1.31,32,1.21),"e9e6cf")
 b.box(Vector3(0,32,0),Vector3(2.23,1.51,3.73),"e6e3da")
 var mast=b.finish(street_material)
 b=PARTS.new()
 for i in 3:
  var angle=TAU*i/3.
  b.box(Vector3(0,6.8,0).rotated(Vector3.BACK,angle),Vector3(.51,13.6,.22),"edf2e8",Vector3(.0,.0,angle))
  b.box(Vector3(0,13.48,0).rotated(Vector3.BACK,angle),Vector3(.51,.89,.23),"c14a32",Vector3(.0,.0,angle))
 var sail=b.finish(street_material)
 for i in 11:
  var q=Vector2(-860+72*i,-1510+92*sin(i*.46))
  if w.level(q)<5 or w.coast.reserve(q) or w.road(q)<25 or w.buildings.near_lot(q,22):continue
  var tower=place(mast,q,.39)
  tower.visibility_range_end=1510
  block(q,.94)
  var fan=MeshInstance3D.new()
  fan.mesh=sail
  tower.add_child(fan)
  fan.position=Vector3(0,32,2.22)
  fan.rotation.z=i
  fan.visibility_range_end=1510
  fans.append(fan)
