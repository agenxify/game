extends RefCounted
const CAR=["Ridge wagon","Estuary coupe","Tern pickup","Jetty van","Gull cabrio","Salt estate","Timber flatbed","Spruce camper","Skerry taxi","Post runner"]
const BIKE=["Kestrel roadster","Crag scrambler","Heron tourer","Beacon cruiser","Pine trail","Bolt racer","Marsh courier","Wind scout","Ridge patrol","Auk classic"]
const TRIM=["Coast","Sport","Range","Alpine","Expedition"]
const BOAT=["Skiff","Launch","Speedboat","Fishing cutter","Harbor tug","Cabin cruiser","Pilot boat","Car ferry","Cargo ship","Ocean liner"]
var motors=preload("res://motors.gd").new()
const AIR=["Kite scout","Gannet rescue","Pacific Twin","Falcon Jet"]
const COUNT=[122,50,10,4]
const PAINT=["345957","ab3928","e3bb65","708693","bdc6b2","72433a","c68643","375470","587852","bfab86"]
const GLASS="193849"
const DETAIL="212b31"
const METAL="b9c1be"
const BUILD=preload("res://geometry.gd")
var selected=[0,0,0,0]
var finish=StandardMaterial3D.new()
var paint_shader=ShaderMaterial.new()
var rotor
var tail
var npc_mesh={}
var rims={}
func rim_mesh(id):
 var style=id%5
 if rims.has(style):return rims[style]
 var b=BUILD.new()
 var spokes=5+style
 for j in 20:
  var a=j*TAU/20.
  var r=Vector3(0,.302,0).rotated(Vector3.RIGHT,a)
  b.box(r,Vector3(.034,.026,.099),METAL,Vector3(a,0,0))
 for j in spokes:
  var a=j*TAU/spokes
  var r=Vector3(0,.171,0).rotated(Vector3.RIGHT,a)
  b.box(r,Vector3(.034,.265,.034),["cdd4db","bc9156","95aab4","77766e","e9e3de"][style],Vector3(a+.13,0,0))
  b.box(r*.39,Vector3(.045,.035,.035),"c5c1b9",Vector3(a,0,0))
 b.box(Vector3.ZERO,Vector3(.058,.115,.115),"626870")
 rims[style]=b.finish(finish)
 return rims[style]

func detail_wheels(root,id,tires):
 for x in [-.965,.965]:
  for z in [-1.38,1.38]:
   var wheel=mount(root,tires)
   wheel.position=Vector3(x,.46,z)
   wheel.rotation.z=PI*.5
   var rim=mount(root,rim_mesh(id))
   rim.position=wheel.position+Vector3(signf(x)*.143,0,0)

func _init():
 paint_shader.shader=preload("res://autopaint.gdshader")
 paint_shader.set_shader_parameter("grit",preload("res://art/grit.png"))
 paint_shader.set_shader_parameter("panorama",preload("res://art/venice_sunset_1k.hdr"))
 finish.vertex_color_use_as_albedo=true
 finish.roughness=.35
 finish.metallic=.21

func title(k,i):
 if k==0:return motors.cars[i][0]
 if k==2:return BOAT[i]
 if k==3:return AIR[i]
 return (CAR if k==0 else BIKE)[i%10]+" · "+TRIM[i/10]

func stats(k,i):
 var j=i%10
 var tune=i/10
 if k==0:
  return motors.cars[i][3]
 if k==1:
  return [[53,46,51,47,44,69,43,50,56,42][j]+[0,5,2,-1,-3][tune],19.+tune*.35-j*.2,1.87-.024*j+tune*.053]
 if k==2:return [[18,23,37,17,12,29,24,14,11,16][j],10.-j*.84,1.22-j*.103]
 if i>=2:return [94. if i==2 else 145.,12.+i,1.14]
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
   for group in game.wheels[0].groups:
    var rim=mount(group[1],rim_mesh(i))
    rim.position.x=signf(group[0].position.x)*.164
  1:
   var tank=root.get_child(36)
   var mat=StandardMaterial3D.new()
   mat.albedo_color=Color(color)
   mat.metallic=.44
   mat.roughness=.22
   mat.clearcoat_enabled=true
   mat.clearcoat=.81
   mat.clearcoat_roughness=.15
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
  3:
   if i<2:helicopter(root,i)
   else:motors.airplane(root,i,self)
 return root

func car_body(i):
 if npc_mesh.has(i):return npc_mesh[i]
 var b=BUILD.new()
 var k=motors.cars[i][1]
 if k>=8:
  motors.heavy(b,k)
  npc_mesh[i]=b.finish(finish)
  return npc_mesh[i]
 var paint=["099aa3","ffd33b","ed4731","ecebe4","407fcb","952542","343644","79bf57","ec812c","b4c7d7"][(i*7+i/6)%10]
 if k in [3,7]:paint=["ed4d22","21a5dc","fcb628","a7d824","e63946"][i%5]
 var h=[1.54,1.48,1.33,1.19,1.86,1.78,1.59,1.22][k]+sin(i)*.035
 var length=[2.04,2.28,2.22,2.29,2.47,2.55,2.61,2.39][k]+.042*cos(i)
 var nose=[.94,1.,.92,.78,1.12,1.13,1.04,.81][k]
 var rear=[.82,.62,.48,.51,.86,.16,.65,.46][k]
 var width=.98+.02*sin(i*.45)
 # Tapered cross sections, painted sills, roof, glass and rocker panels.
 var prev=[]
 for section in [[-1.,.83,.86],[-.85,.96,.93],[-.62,1.,1.],[-.45,1.,1.04],[.47,1.,1.06],[.8,.99,1.08],[1.,.94,1.]]:
  var z=section[0]*length
  var w=section[1]*width
  var y=nose*section[2]
  var ring=[]
  for point in [[-.84,.32],[-1.,.52],[-1.,y-.12],[-.87,y],[0.,y+.032],[.87,y],[1.,y-.12],[1.,.52],[.84,.32]]:
   ring.append(Vector3(point[0]*w,point[1],z))
  if prev:
   for j in range(8):
    var normal=(ring[j]-prev[j]).cross(prev[j+1]-prev[j]).normalized()
    for vertex in [prev[j],prev[j+1],ring[j],ring[j],prev[j+1],ring[j+1]]:
     b.st.set_color(Color(paint))
     b.st.set_normal(normal)
     b.st.add_vertex(vertex)
  prev=ring
 b.box(Vector3(0,.52,0),Vector3(1.65,.4,length*2),paint)
 b.box(Vector3(0,(h+nose)*.5,(rear-.18)*length*.5),Vector3(1.67,h-nose,length*(rear+.18)),GLASS,Vector3.ZERO,.55)
 b.box(Vector3(0,h,(rear-.18)*length*.5),Vector3(1.67,.074,length*(rear+.19)),paint)
 for side in [-1,1]:
  var edge=-.18*length if side<0 else rear*length
  var sweep=.55 if side<0 else minf(.39,length-edge)
  var slope=-side*atan2(sweep,h-nose)
  var pane=Vector3(0,(h+nose)*.5,edge+side*sweep*.5)
  var pane_len=Vector2(sweep,h-nose).length()
  b.box(pane,Vector3(1.65,pane_len,.083),GLASS,Vector3(slope,0,0),.55)
  for sign_x in [-1,1]:
   b.box(pane+Vector3(.835*sign_x,0,0),Vector3(.072,pane_len,.096),paint,Vector3(slope,0,0))
  b.box(Vector3(.84*side,(h+nose)*.5,.29),Vector3(.043,h-nose,.084),DETAIL)
  b.box(Vector3(1.02*side,nose+.12,-.68),Vector3(.24,.115,.24),paint)
  b.box(Vector3(.955*side,.39,0),Vector3(.072,.083,2.06),DETAIL)
  b.box(Vector3(side*.985,nose-.096,.35),Vector3(.04,.043,.22),METAL)
  for axle in [-1.38,1.38]:
   for segment in 12:
    var theta=PI*(segment+.5)/12.
    var arch=Vector3(side*.994,.46+.499*sin(theta),axle+.5*cos(theta))
    b.box(arch,Vector3(.115,.052,.144),paint,Vector3(PI*.5-theta,0,0))
  if k in [3,7]:
   b.box(Vector3(.994*side,.63,.54),Vector3(.073,.257,.57),DETAIL,Vector3(.22,0,0))
   b.box(Vector3(side*.966,.42,0),Vector3(.12,.083,2.13),paint)
  if k==6:
   b.box(Vector3(.984*side,nose-.18,0),Vector3(.033,.026,length*1.68),METAL)
  b.box(Vector3(.83*side,.54,-length+.09),Vector3(.22,.37,.3),paint)
  b.box(Vector3(.69*side,.452,-length-.084),Vector3(.31,.175,.067),DETAIL)
  b.box(Vector3(.57*side,.412,length+.099),Vector3(.31,.107,.091),DETAIL)
  for j in 3:
   b.box(Vector3((.52+j*.125)*side,nose*.824,-length-.125),Vector3(.089,.052,.023),"ffffef",Vector3.ZERO,.18)
  b.box(Vector3(0,.289,side*length),Vector3(1.88,.059,.23),DETAIL)
  var edge_height=nose*(.86 if side<0 else 1.)
  b.box(Vector3(0,(edge_height+.28)*.5,side*length),Vector3(1.74,edge_height-.27,.12),paint)
  b.box(Vector3(side*.644,nose*.78,-length-.075),Vector3(.44,.094,.091),"ffedc8",Vector3.ZERO,.18)
  b.box(Vector3(side*.6,nose*.82,length+.071),Vector3(.59,.095,.086),"ff2721",Vector3.ZERO,.15)
  b.box(Vector3(.63*side,.39,length+.06),Vector3(.21,.1,.19),METAL)
  if k in [3,7]:b.box(Vector3(side*.65,nose+.19,length-.29),Vector3(.068,.31,.12),DETAIL)
 for j in 5:b.box(Vector3(0,.42+.05*j,-length-.076),Vector3(.75,.033,.05),DETAIL)
 if k in [3,7]:b.box(Vector3(0,nose+.35,length-.29),Vector3(1.87,.069,.28),DETAIL)
 b.box(Vector3(0,.56,length+.09),Vector3(.44,.14,.04),"fffce9")
 # Recessed air intakes, diffusers, rocker seams and chamfered bumper trim.
 for side in [-1,1]:
  b.bevel(Vector3(side*.63,.464,-length-.127),Vector3(.37,.182,.072),.029,DETAIL,.76)
  b.bevel(Vector3(side*.65,.423,length+.135),Vector3(.224,.129,.143),.043,METAL,.76)
  b.bevel(Vector3(side*.65,.423,length+.155),Vector3(.183,.091,.139),.029,DETAIL)
  b.box(Vector3(side*(width+.004),nose-.265,.193),Vector3(.014,.419,.012),DETAIL)
  b.box(Vector3(side*.836,h+.038,length*.11),Vector3(.017,.017,.47*length),METAL,Vector3.ZERO,.75)
  for j in 4:
   b.box(Vector3(side*.63,.415+j*.036,-length-.165),Vector3(.269,.009,.015),METAL,Vector3.ZERO,.73)
 for j in range(-3,4):
  b.box(Vector3(.136*j,.316,length+.019),Vector3(.021,.175,.315),DETAIL,Vector3(-.23,0,0))
 npc_mesh[i]=b.finish(paint_shader)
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
