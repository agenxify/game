extends Node3D
var torso
var head

func fit(world):
 var body=world.model(self,"crew1",Vector3(0,.15,.17))
 body.rotation.y=PI
 torso=body.find_child("Torso",true,false)
 head=body.find_child("Head",true,false)
 for j in 2:
  var side=2*j-1
  var leg=body.get_child(j+1)
  leg.position=Vector3(side*.245,0,0)
  var thigh=leg.get_child(0)
  thigh.position=Vector3(side*.036,.806,.212)
  thigh.rotation.x=-1.13
  thigh.rotation.z=-side*.19
  for k in range(1,5):
   var part=leg.get_child(k)
   part.position+=Vector3(side*.085,.17,.38)
   if k==1:part.rotation.x=.21
  var arm=torso.find_child("Arm%d"%j,true,false)
  arm.rotation=Vector3(-.61,0,side*.16)
  arm.find_child("Elbow%d"%j,true,false).rotation.x=-.84
 var shell=MeshInstance3D.new()
 shell.mesh=SphereMesh.new()
 shell.scale=Vector3(.414,.197,.45)
 shell.position=Vector3(0,.135,0)
 var finish=StandardMaterial3D.new()
 finish.albedo_color=Color("323936")
 finish.roughness=.26
 shell.material_override=finish
 head.add_child(shell)
 var visor=MeshInstance3D.new()
 visor.mesh=SphereMesh.new()
 visor.position=Vector3(0,.094,.084)
 visor.scale=Vector3(.412,.093,.35)
 var glass=StandardMaterial3D.new()
 glass.albedo_color=Color("172c35")
 glass.metallic=.76
 glass.roughness=.14
 visor.material_override=glass
 head.add_child(visor)
 pose(0,0,0)

func pose(steer,speed,t):
 torso.rotation.x=.4+.08*clampf(speed/45.,0,1)+.009*sin(t*4)
 torso.rotation.z=-steer*.09
 head.rotation.x=-torso.rotation.x+.03
 head.rotation.y=-steer*.38
