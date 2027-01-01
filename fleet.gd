extends RefCounted
const CAR=["Ridge wagon","Estuary coupe","Tern pickup","Jetty van","Gull cabrio","Salt estate","Timber flatbed","Spruce camper","Skerry taxi","Post runner"]
const BIKE=["Kestrel roadster","Crag scrambler","Heron tourer","Beacon cruiser","Pine trail","Bolt racer","Marsh courier","Wind scout","Ridge patrol","Auk classic"]
const TRIM=["Coast","Sport","Range","Alpine","Expedition"]
const BOAT=["Skiff","Launch","Speedboat","Fishing cutter","Harbor tug","Cabin cruiser","Pilot boat","Car ferry","Cargo ship","Ocean liner"]
const AIR=["Kite scout","Gannet rescue"]
const COUNT=[50,50,10,2]
const PAINT=["345957","ab3928","e3bb65","708693","bdc6b2","72433a","c68643","375470","587852","bfab86"]
const GLASS="193849"
const DETAIL="212b31"
const METAL="b9c1be"
const BUILD=preload("res://geometry.gd")
var selected=[0,0,0,0]
var finish=StandardMaterial3D.new()
var rotor
var tail
var npc_mesh={}

func _init():
 finish.vertex_color_use_as_albedo=true
 finish.roughness=.35
 finish.metallic=.21

func title(k,i):
 if k==2:return BOAT[i]
 if k==3:return AIR[i]
 return (CAR if k==0 else BIKE)[i%10]+" · "+TRIM[i/10]

func stats(k,i):
 var j=i%10
 var tune=i/10
 if k==0:
  return [[43,57,41,36,53,47,32,29,46,38][j]+[0,6,2,1,-2][tune],15.-j*.31+tune*.57,1.42-.027*j+.045*tune]
 if k==1:
  return [[53,46,51,47,44,69,43,50,56,42][j]+[0,5,2,-1,-3][tune],19.+tune*.35-j*.2,1.87-.024*j+tune*.053]
 if k==2:return [[18,23,37,17,12,29,24,14,11,16][j],10.-j*.84,1.22-j*.103]
 return [66.-i*9.,13.-i*2.,1.5-i*.23]

func mount(parent,mesh):
 var node=MeshInstance3D.new()
 node.mesh=mesh
 parent.add_child(node)
 return node

func create(game,k,i):
 selected[k]=i
 var root
 if k<3:root=game.world.model(game,["Car","Bike","Boat"][k],Vector3.ZERO)
 else:
  root=Node3D.new()
  game.add_child(root)
 var trim=i/10
 var j=i%10
 var color=PAINT[(j+trim*3)%10]
 match k:
  0:
   for part in root.get_children():
    var id=part.get_index()
    part.visible=(id>=5 and id<=12) or (id>=22 and id<=29)
   mount(root,car_body(i))
   game.wheels[0]=preload("res://wheels.gd").new()
   game.wheels[0].attach(root,false)
  1:
   var tank=root.get_child(36)
   var mat=StandardMaterial3D.new()
   mat.albedo_color=Color(color)
   mat.metallic=.44
   mat.roughness=.22
   tank.material_override=mat
   tank.scale*=Vector3(.84+.03*j,1.-j*.018,.91+.024*trim)
   var b=BUILD.new()
   for side in [-1,1]:
    b.box(Vector3(side*.25,.67,.18),Vector3(.055,.07,1.02),METAL,Vector3(-.37,0,0))
    if j in [2,6,8] or trim==4:
     b.box(Vector3(side*.35,.74,.74),Vector3(.31,.53,.57),color)
     b.box(Vector3(side*.35,1.02,.74),Vector3(.34,.07,.59),DETAIL)
    if j in [0,3,7,9]:
     b.box(Vector3(side*.31,.36,.43),Vector3(.085,.115,.86),METAL)
   if j in [2,5,8]:
    b.box(Vector3(0,1.47,-.63),Vector3(.55,.36,.06),GLASS,Vector3(.4,0,0))
   if j in [1,4,7] or trim==3:b.box(Vector3(0,.91,-.91),Vector3(.23,.072,.69),color,Vector3(-.23,0,0))
   if trim==2 or j==6:b.box(Vector3(0,1.16,.83),Vector3(.65,.38,.48),color)
   if trim==1:b.box(Vector3(0,.72,-.36),Vector3(.59,.43,.41),color,Vector3(.25,0,0))
   mount(root,b.finish(finish))
   game.wheels[1]=preload("res://wheels.gd").new()
   game.wheels[1].attach(root,true)
   game.rider=preload("res://rider.gd").new()
   root.add_child(game.rider)
   game.rider.fit(game.world)
   game.rider.visible=false
  2:boat(root,j,color)
  3:helicopter(root,i)
 return root

func car_body(i):
 if npc_mesh.has(i):return npc_mesh[i]
 var b=BUILD.new()
 var j=i%10
 var trim=i/10
 var paint=PAINT[(j+trim*3)%10]
 var h=[.88,.5,.83,1.26,.42,.72,.88,1.46,.62,1.04][j]+[0.,-.052,.025,.08,.12][trim]
 var back=[1.8,1.09,.28,1.97,.82,1.7,.17,1.94,1.23,1.88][j]
 var length=2.11+.034*trim
 b.box(Vector3(0,.78,0),Vector3(1.93,.74,length*2),paint)
 b.box(Vector3(0,1.12,-1.68),Vector3(1.94,.15,.87),paint,Vector3(.085,0,0))
 b.box(Vector3(0,1.14+h*.5,(back-.88)*.5),Vector3(1.76,h,back+.88),GLASS)
 b.box(Vector3(0,1.14+h*.5,-1.04),Vector3(1.76,h+.064,.35),GLASS,Vector3(.31,0,0))
 if j!=4:b.box(Vector3(0,1.15+h,(back-.89)*.5),Vector3(1.85,.096,back+1.15),paint)
 if j in [3,7,9]:b.box(Vector3(0,1.15+h*.5,1.04),Vector3(1.85,h,1.84),paint)
 for side in [-1,1]:
  for post in [-1.04,back*.55,back]:
   b.box(Vector3(.887*side,1.13+h*.5,post),Vector3(.086,h,.101),paint,Vector3(.31 if post<0 else 0,0,0))
  b.box(Vector3(side*1.019,1.26,-.84),Vector3(.23,.16,.21),DETAIL)
  b.box(Vector3(side*.698,.88,-length-.03),Vector3(.41,.18,.081),"ffdc98")
  b.box(Vector3(side*.79,.81,length+.03),Vector3(.23,.38,.085),"ce2a1d")
  b.box(Vector3(0,.49,side*(length+.05)),Vector3(2.02,.15,.16),METAL)
  b.box(Vector3(.975*side,.64,0),Vector3(.05,.075,length*2),DETAIL)
  if j in [2,6]:b.box(Vector3(side*.91,1.32,1.22),Vector3(.14,.34,1.83),paint)
  if trim==1:b.box(Vector3(side*.36,1.21,-1.64),Vector3(.14,.05,.79),DETAIL)
  if trim==2:b.box(Vector3(side*.985,1.04,.1),Vector3(.044,.126,3.82),"ebcc89")
  if trim==3:b.box(Vector3(side*.66,1.31+h,.23),Vector3(.082,.19,2.42),DETAIL)
 for bar in 6:b.box(Vector3(0,.665+bar*.062,-length-.04),Vector3(.96,.036,.06),DETAIL)
 b.box(Vector3(0,.77,length+.04),Vector3(.5,.17,.04),"eee6cf")
 if j==8:b.box(Vector3(0,1.32+h,0),Vector3(.45,.23,.23),"ffac32")
 if trim==4:b.box(Vector3(0,1.42+h,-.13),Vector3(1.35,.39,1.25),"6c6a58")
 if trim==1:b.box(Vector3(0,1.29,1.99),Vector3(1.98,.085,.32),DETAIL)
 npc_mesh[i]=b.finish(finish)
 return npc_mesh[i]

func boat(root,j,paint):
 var length=[.92,1.14,1.46,1.63,1.86,2.1,2.33,3.83,5.7,7.35][j]
 root.scale=Vector3(minf(length,3.7),minf(length,2.65),length)
 var b=BUILD.new()
 b.box(Vector3(0,.26,0),Vector3(2.37,.17,4.36),paint)
 if j in [1,2,5]:
  for s in [-1,1]:
   b.box(Vector3(s*.54,1.09,.82),Vector3(.59,.46,.22),paint,Vector3(-.19,0,0))
 if j==2:b.box(Vector3(0,1.05,-1.58),Vector3(2.21,.34,1.24),paint,Vector3(.14,0,0))
 if j>=3:
  var z=1.45 if j==8 else -.34
  for deck in range(1+(1 if j>=7 else 0)+(1 if j==9 else 0)):
   var y=1.31+deck*.79
   var span=.89 if j==8 else (3.47 if j==9 else 1.67)
   b.box(Vector3(0,y,z),Vector3(1.85,.76,span),"e4e0d2")
   b.box(Vector3(0,y+.14,z),Vector3(1.89,.26,span+.03),GLASS)
   b.box(Vector3(0,y+.39,z),Vector3(2.01,.1,span+.08),paint)
   for n in 6:b.box(Vector3(0,y+.14,z+span*(n/5.-.5)),Vector3(1.92,.28,.049),METAL)
  if j in [5,6,7,9]:
   for s in [-1,1]:
    for k in 8:
     b.box(Vector3(s*1.11,1.33,-1.93+k*.53),Vector3(.045,.74,.033),METAL)
    b.box(Vector3(1.11*s,1.71,0),Vector3(.049,.05,4.07),METAL)
    b.box(Vector3(.63*s,1.09,1.89),Vector3(.64,.47,.38),paint)
  if j==8:
   for n in 5:
    for side in [-1,1]:
     b.box(Vector3(.52*side,1.26,-1.72+n*.555),Vector3(.98,.67,.52),PAINT[n+(1 if side>0 else 3)])
  if j in [4,7,9]:b.box(Vector3(0,2.06,1.52),Vector3(.58,1.96,.47),DETAIL)
  if j in [3,5,6]:
   b.box(Vector3(0,2.,.5),Vector3(.05,1.76,.05),METAL)
   b.box(Vector3(0,2.71,.5),Vector3(.87,.075,.065),METAL)
 mount(root,b.finish(finish))

func shell(root,center,radii,shade,gloss):
 var mesh=SphereMesh.new()
 mesh.radial_segments=28
 mesh.rings=15
 var material=StandardMaterial3D.new()
 material.albedo_color=Color(shade)
 material.roughness=gloss
 material.metallic=.35
 mesh.material=material
 var body=mount(root,mesh)
 body.scale=radii*Vector3(2,1,2)
 body.position=center
 return body

func helicopter(root,i):
 var b=BUILD.new()
 var paint="ce5725" if i else "236576"
 shell(root,Vector3(0,1.54,.12),Vector3(1.21,1.19,2.65),paint,.26)
 shell(root,Vector3(0,1.66,-1.24),Vector3(1.134,1.02,1.66),"183944",.095)
 shell(root,Vector3(0,1.01,-1.38),Vector3(1.08,.48,1.47),paint,.24)
 shell(root,Vector3(0,2.42,.68),Vector3(.77,.48,1.54),paint,.23)
 b.box(Vector3(0,1.84,-2.83),Vector3(.055,.96,.086),DETAIL,Vector3(.26,0,0))
 b.box(Vector3(0,2.42,-2.18),Vector3(.057,.094,1.32),DETAIL,Vector3(-.38,0,0))
 for side in [-1,1]:
  shell(root,Vector3(1.061*side,1.74,.41),Vector3(.142,.48,.78),GLASS,.12)
  b.box(Vector3(1.21*side,1.74,.52),Vector3(.064,.82,.095),paint)
  b.box(Vector3(1.21*side,1.49,.1),Vector3(.068,.054,.24),METAL)
  b.box(Vector3(.67*side,2.53,.74),Vector3(.32,.32,1.75),DETAIL)
  for k in 7:
   b.box(Vector3(.85*side,2.52,.14+k*.147),Vector3(.059,.31,.043),METAL,Vector3(-.36,0,0))
  b.box(Vector3(1.21*side,.2,-2.42),Vector3(.13,.16,.57),DETAIL,Vector3(.36,0,0))
  b.box(Vector3(side*.69,2.07,5.27),Vector3(1.48,.086,.5),paint)
 b.box(Vector3(0,1.86,3.96),Vector3(.47,.54,5.19),paint,Vector3(-.13,0,0))
 b.box(Vector3(0,2.52,6.3),Vector3(.18,2.13,.63),paint,Vector3(-.35,0,0))
 b.box(Vector3(0,2.73,.34),Vector3(.72,.26,1.27),DETAIL)
 b.box(Vector3(0,3.,0),Vector3(.19,.78,.19),METAL)
 for side in [-1,1]:
  b.box(Vector3(1.21*side,.11,0),Vector3(.13,.16,4.52),DETAIL)
  for z in [-1.,1.]:
   b.box(Vector3(side*.96,.45,z),Vector3(.11,1.,.11),METAL,Vector3(0,0,side*.52))
  if i:b.box(Vector3(side*1.17,1.12,.83),Vector3(.39,.59,1.41),"e6d3a7")
 mount(root,b.finish(finish))
 b=BUILD.new()
 for a in [0,PI*.5]:b.box(Vector3.ZERO,Vector3(11.32,.055,.21),DETAIL,Vector3(0,a,0))
 rotor=mount(root,b.finish(finish))
 rotor.position.y=3.34
 b=BUILD.new()
 b.box(Vector3.ZERO,Vector3(.075,.121,1.88),DETAIL)
 tail=mount(root,b.finish(finish))
 tail.position=Vector3(.29,2.55,6.32)
