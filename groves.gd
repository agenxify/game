extends RefCounted

var st=SurfaceTool.new()
var rng=RandomNumberGenerator.new()
const UP=Vector3.UP

func wood(a,b,r,t,bark,sides=6):
 var axis=(b-a).normalized()
 var tangent=axis.cross(Vector3.RIGHT).normalized()
 for j in sides:
  var left=tangent.rotated(axis,TAU*j/sides)
  var right=tangent.rotated(axis,TAU*(j+1)/sides)
  for k in [0,2,1,1,2,3]:
   var n=left if k%2==0 else right
   st.set_color(bark)
   st.set_normal(n)
   st.set_uv(Vector2((j+k%2)/float(sides),0.))
   st.add_vertex(a+n*r if k<2 else b+n*t)

# Fold each spray down the spine and arch it along its length.
func spray(a,dir,length,width,rise,bend,roll,light,steps):
 var side=dir.cross(UP).rotated(dir,roll)
 for j in steps:
  for sign_x in [-1,1]:
   for k in [0,1,2,2,1,3]:
    var u=(j+floorf(k*.5))/steps
    var s=(k%2)*sign_x
    var center=a+dir*length*u+UP*(rise*u+bend*u*(1.-u))
    var n=(UP+dir*((2.*u-1.)*bend-rise)/maxf(.001,length)+side*sign_x*.39).normalized()
    st.set_normal(n)
    st.set_uv(Vector2(.5+.5*s,1.-u))
    st.set_color(Color(light,light,light,.5))
    st.add_vertex(center+side*width*s-UP*width*abs(s)*.46)

func finish(mat):
 st.index()
 st.set_material(mat)
 return st.commit()

func tree(mat,fir):
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var bark=Color("574033") if fir else Color("bbb7a4")
 var radius=.018 if fir else .015
 wood(UP*-.065,UP*.05,radius*1.86,radius,bark,10)
 wood(UP*.05,UP*.54,radius,radius*.66,bark,10)
 wood(UP*.54,UP*.98,radius*.66,.001,bark)
 if fir:
  for i in 78:
   var y=.204+i*.0099
   var dir=Vector3.RIGHT.rotated(UP,i*2.4+rng.randf_range(-.26,.26))
   var span=(1.14-y)*rng.randf_range(.20,.29)
   var at=UP*y
   var rise=span*(y*.68-.43+rng.randf_range(-.18,.15))
   wood(at,at+dir*span*.78+UP*rise*.7,.0035,.0008,bark,3)
   spray(at,dir,span,span*.50,rise,-.37*span,rng.randf_range(-.65,.65),.74+y*.26,2)
   spray(at,dir,span*.93,span*.38,rise-.012,-.15*span,1.43,.7+y*.26,1)
 else:
  for j in 21:
   var y=.31+j*.028
   var dir=Vector3.RIGHT.rotated(UP,j*2.4)
   var tip=UP*(y+.08)+dir*(1.-y)*rng.randf_range(.25,.49)
   wood(UP*y,tip,.007,.002,bark,4)
   for k in 4:
    var lateral=dir.rotated(UP,(k-1.5)*1.14)
    var size=minf(.19,1.11-y)*rng.randf_range(.65,1.13)
    spray(tip,lateral,size*.87,size*.81,size*rng.randf_range(-.35,1.),size*.72,rng.randf_range(-1.,1.),.71+.29*y,1)
 return finish(mat)

func palm(mat):
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var base=UP*-.37
 for j in 14:
  var u=(j+1)/14.
  var tip=Vector3(.92*u+.42*sin(PI*u),7.85*u,0)
  wood(base,tip,.21-.006*j+(.11 if j==0 else 0.),.204-.006*j,Color("98765b"),10)
  base=tip
 for i in 24:
  var dir=Vector3.RIGHT.rotated(UP,i*2.4)
  var t=i/23.
  var length=(4.16-2.8*pow(t,3.))*rng.randf_range(.8,1.07)
  spray(base,dir,length,.54+length*.063,-2.74+5.5*t,4.05-2.7*t,rng.randf_range(-.41,.41),.58+.42*t,8)
 return finish(mat)

func floor_plant(mat,shrub):
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 10:
  var dir=Vector3.RIGHT.rotated(UP,j*2.4)
  var h=.12+.072*j
  spray(UP*-.06,dir,.86-h*.6,.36 if shrub else .19,h,.81,.2*sin(j),.64+h*.41,2)
 return finish(mat)

func material(w,texture,kind):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://canopy.gdshader")
 mat.set_shader_parameter("leaves",texture)
 mat.set_shader_parameter("grain",preload("res://art/grit.png"))
 mat.set_shader_parameter("species",kind)
 w.plants.append(mat)
 return mat

func distant(mat):
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 2:
  var side=Vector3.RIGHT.rotated(UP,PI*.5*j)*.32
  for k in [0,1,2,2,1,3]:
   st.set_normal((side.cross(UP)+UP*.24).normalized())
   st.set_color(Color(1,1,1,.5))
   st.set_uv(Vector2(k%2,1.-floorf(k*.5)))
   st.add_vertex(side*(2*(k%2)-1)+UP*floorf(k*.5))
 return finish(mat)

func stand(w,instances,close,far,reach):
 var cells={}
 for tr in instances:
  var key=Vector2i(floori(tr.origin.x/128),floori(tr.origin.z/128))
  if not cells.has(key):cells[key]=[]
  cells[key].append(tr)
 for key in cells:
  var near_group=w.scatter(close,cells[key])
  var far_group=w.scatter(far,cells[key])
  var bounds=near_group.multimesh.get_aabb().merge(far_group.multimesh.get_aabb()).grow(1.)
  for group in [near_group,far_group]:group.multimesh.custom_aabb=bounds
  near_group.visibility_range_end=190.
  far_group.visibility_range_begin=190.
  far_group.visibility_range_end=reach

func grow(w,pines,shade,ferns,brush):
 rng.seed=5837
 var needles=material(w,preload("res://art/fir.png"),0)
 var leaves=material(w,preload("res://art/aspen.png"),1)
 var understory=material(w,preload("res://art/fern.png"),3)
 stand(w,pines,tree(needles,true),distant(material(w,preload("res://art/ridge_fir.png"),4)),1050.)
 stand(w,shade,tree(leaves,false),distant(material(w,preload("res://art/ridge_aspen.png"),5)),600.)
 w.batches(floor_plant(understory,false),ferns,170,80)
 w.batches(floor_plant(leaves,true),brush,205,96)
