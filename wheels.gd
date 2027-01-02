extends RefCounted

var groups=[]
var angle=0.
var radius=.46
var single=false

func attach(vehicle,bike):
 single=bike
 radius=.39 if bike else .46
 var parts=vehicle.get_children()
 var bases=[1,12] if bike else [5,9,22,26]
 for first in bases:
  var pivot=Node3D.new()
  vehicle.add_child(pivot)
  pivot.position=parts[first].position
  var axle=Node3D.new()
  pivot.add_child(axle)
  for i in range(first,first+(11 if bike else 3)):
   parts[i].reparent(axle)
  groups.append([pivot,axle,pivot.position.y])

func spin(dt,speed,steer,world):
 angle=wrapf(angle-speed*dt/radius,-PI,PI)
 for g in groups:
  var pivot=g[0]
  var point=pivot.global_position
  var contact=world.level(Vector2(point.x,point.z))+radius
  pivot.position.y=lerpf(pivot.position.y,clampf(pivot.position.y+contact-point.y,g[2]-.13,g[2]+.13),1.-exp(-17*dt))
  pivot.rotation.y=-(steer*.38/(1.+abs(speed)*.064) if single else steer) if pivot.position.z<0 else 0.
  g[1].rotation.x=angle
