extends RefCounted

# Shared geometry for civilian outfits. The moving joints use the same names
# as the riding and conversation rigs.
const SKIN=["a76345","e5ac82","724431","d2956c","965335","c3865a","edbc9d"]
const HAIR=["341e19","171619","64412a","b8884b","26242a","946342","45302c","575453"]
const TOP=["287278","db784c","eee0cc","d7a745","88424e","516193","249386","7894aa","b7c588","54654f","dfa3a6"]
const PANTS=["283847","554638","3b546f","c8b495","293136","243546"]
var prototypes={}
var skin_mat=ShaderMaterial.new()
var mat=StandardMaterial3D.new()
var st
var sphere
var index=0

func _init():
 skin_mat.shader=preload("res://skin.gdshader")
 mat.vertex_color_use_as_albedo=true
 mat.roughness=.74
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 var m=SphereMesh.new()
 m.radial_segments=12
 m.rings=6
 sphere=m.get_mesh_arrays()

func start():
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)

func oval(p,r,c,rot=Vector3.ZERO):
 var b=Basis.from_euler(rot)
 st.set_color(Color(c))
 for id in sphere[Mesh.ARRAY_INDEX]:
  st.set_normal((b*(sphere[Mesh.ARRAY_NORMAL][id]/r)).normalized())
  st.add_vertex(p+b*(sphere[Mesh.ARRAY_VERTEX][id]*r*2))

# Cross sections from bottom to top, with independent front/back and side offset.
func form(rings,c,sides=16):
 st.set_color(Color(c))
 var prev=[]
 for j in rings.size():
  var s=rings[j]
  var row=[]
  for i in sides:
   var a=TAU*i/sides
   var n=Vector3(sin(a)/s[1],0,cos(a)/s[2]).normalized()
   var p=Vector3(s[4]+s[1]*sin(a),s[0],s[3]+s[2]*cos(a))
   row.append([p,n])
  if j>0:
   for i in sides:
    var k=(i+1)%sides
    for v in [prev[i],row[i],prev[k],row[i],row[k],prev[k]]:
     st.set_normal(v[1])
     st.add_vertex(v[0])
  prev=row

func joint(parent,title,at):
 var n=Node3D.new()
 parent.add_child(n)
 n.name=title
 n.position=at
 return n

func finish(n,reach=110.):
 st.index()
 st.set_material(skin_mat if n.name=="Head" or str(n.name).begins_with("Elbow") or str(n.name).begins_with("Arm") else mat)
 var part=MeshInstance3D.new()
 part.mesh=st.commit()
 n.add_child(part)
 part.visibility_range_end=reach

func person(parent,at,role="street"):
 index+=1
 var id=(index*13)%28 if role=="street" else (31 if role=="vendor" else 32)
 if not prototypes.has(id):
  var sample=build(id,role)
  var prefab=PackedScene.new()
  for n in sample.find_children("*","Node",true,false):n.owner=sample
  prefab.pack(sample)
  prototypes[id]=prefab
  sample.free()
 var actor=prototypes[id].instantiate()
 parent.add_child(actor)
 actor.position=at
 return actor

func build(i,role):
 var skin=SKIN[i%SKIN.size()]
 var hair=HAIR[(i*5+i/4)%HAIR.size()]
 var shirt=TOP[(i*7)%TOP.size()]
 var jeans=PANTS[i%PANTS.size()]
 if role!="street":
  shirt="e5e6df" if role=="vendor" else "83aabc"
  jeans="253336"
 var shoe="e3ddd0" if i%3==1 else "2f2925"
 var root=Node3D.new()
 var body=joint(root,"Torso",Vector3.UP*.93)
 for j in 2:
  var s=j*2-1
  var leg=joint(root,"Leg%d"%j,Vector3(s*.096,0,0))
  start()
  form([[.086,.067,.071,0,0],[.158,.064,.069,-.009,0],[.31,.074,.082,-.017,0],[.464,.073,.079,.012,0],[.68,.088,.102,.001,0],[.86,.098,.115,0,0],[.938,.092,.109,0,0]],jeans)
  oval(Vector3(0,.072,.039),Vector3(.073,.065,.147),shoe)
  oval(Vector3(0,.036,.047),Vector3(.077,.033,.15),"262932")
  finish(leg)
 start()
 form([[-.095,.14,.097,0,0],[-.05,.186,.121,0,0],[.085,.158,.105,0,0]],jeans)
 form([[.015,.18,.13,0,0],[.128,.167,.119,0,0],[.34,.194,.141,.009,0],[.427,.214,.126,0,0],[.49,.219,.112,0,0],[.536,.148,.097,0,0],[.548,.072,.074,0,0]],shirt)
 oval(Vector3(0,.586,0),Vector3(.067,.114,.071),skin)
 oval(Vector3(0,.539,0),Vector3(.09,.018,.087),Color(shirt).darkened(.19))
 if role=="vendor":
  form([[-.032,.187,.137,0,0],[.168,.177,.131,0,0],[.363,.201,.148,.009,0]],"1c5051")
  for s in [-1,1]:oval(Vector3(.077*s,.442,.117),Vector3(.014,.103,.019),"1c5051",Vector3(-.32,0,0))
 if role!="street":
  oval(Vector3(-.084,.383,.147),Vector3(.046,.022,.007),"ddb567")
 elif i%3==0:
  for k in 3:oval(Vector3(0,.488-.051*k,.119+.016*k),Vector3(.007,.007,.007),"d5b47b")
 finish(body)
 for j in 2:
  var side=j*2-1
  var arm=joint(body,"Arm%d"%j,Vector3(side*.207,.473,0))
  arm.rotation.z=side*.132
  start()
  oval(Vector3(0,-.112,0),Vector3(.064,.174,.069),skin)
  form([[-.149,.078,.086,0,0],[-.14,.081,.09,0,0],[.003,.073,.091,0,0],[.042,.052,.06,0,-side*.029],[.057,.019,.033,0,-side*.055]],shirt)
  finish(arm)
  var elbow=joint(arm,"Elbow%d"%j,Vector3(0,-.28,0))
  elbow.rotation.x=-.16
  start()
  oval(Vector3.ZERO,Vector3(.047,.055,.051),skin)
  form([[-.235,.036,.039,.009,0],[-.148,.048,.052,0,0],[-.067,.055,.059,0,0],[.001,.047,.051,0,0],[.044,.022,.025,0,0]],skin)
  oval(Vector3(0,-.287,.022),Vector3(.035,.086,.044),skin)
  oval(Vector3(-side*.021,-.273,.06),Vector3(.018,.042,.02),skin)
  finish(elbow)
 var head=joint(body,"Head",Vector3(0,.713,.025))
 start()
 form([[-.121,.035,.044,.04,0],[-.097,.067,.087,.018,0],[-.059,.086,.099,.009,0],[-.014,.104,.115,0,0],[.063,.103,.112,-.002,0],[.113,.074,.084,-.016,0],[.133,.02,.027,-.016,0]],skin,22)
 oval(Vector3(0,-.013,.115),Vector3(.015,.039,.018),skin,Vector3(-.28,0,0))
 oval(Vector3(0,-.038,.125),Vector3(.021,.014,.017),skin)
 oval(Vector3(0,-.066,.109),Vector3(.031,.005,.005),Color(skin).darkened(.54))
 oval(Vector3(0,.083,-.021),Vector3(.111,.073,.126),hair)
 oval(Vector3(0,.04,-.05),Vector3(.114,.105,.091),hair)
 for j in 2:
  var side=j*2-1
  oval(Vector3(side*.104,-.011,-.012),Vector3(.017,.038,.023),skin)
  oval(Vector3(.043*side,.044,.103),Vector3(.028,.005,.005),hair,Vector3(0,side*.29,-.095*side))
  oval(Vector3(.098*side,.054,.015),Vector3(.011,.048,.047),hair)
  if i%4==2:oval(Vector3(.105*side,-.065,-.065),Vector3(.044,.177,.075),hair)
 for j in 6:
  var x=(j-2.5)*.03
  oval(Vector3(x,.097+.012*sin(i+j*.6),.078-abs(x)*.44),Vector3(.041,.041,.045),hair)
 if i%4==1:oval(Vector3(0,.052,-.139),Vector3(.064,.068,.055),hair)
 finish(head,78)
 for j in 2:
  var side=j*2-1
  var eye=joint(head,"Eye%d"%j,Vector3(.041*side,.021,.102))
  eye.rotation.y=.28*side
  start()
  oval(Vector3.ZERO,Vector3(.018,.007,.006),"e1d6be")
  finish(eye,26)
  var iris=joint(eye,"Iris%d"%j,Vector3(0,0,.005))
  start()
  oval(Vector3.ZERO,Vector3(.007,.007,.004),"37271d")
  oval(Vector3(.002,.003,.004),Vector3.ONE*.0016,"fff8e9")
  finish(iris,26)
 return root
