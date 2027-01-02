extends RefCounted

# Extra geometry within walking distance. Crowns persist at distance.
var st=SurfaceTool.new()
var rng=RandomNumberGenerator.new()

func branch(start,end,r0,r1):
 var axis=(end-start).normalized()
 var tangent=axis.cross(Vector3.RIGHT).normalized()
 for j in 7:
  var left=tangent.rotated(axis,TAU*j/7.)
  var right=tangent.rotated(axis,TAU*(j+1)/7.)
  for k in [0,2,1,1,2,3]:
   var n=left if k%2==0 else right
   st.set_color(Color(.33,.205,.118,1.))
   st.set_normal(n)
   st.set_uv(Vector2(j+k%2,0. if k<2 else (end-start).length()*44))
   st.add_vertex(start+n*r0 if k<2 else end+n*r1)

func fir(mat):
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 branch(Vector3.DOWN*.079,Vector3.UP*.95,.024,.004)
 for j in 38:
  var angle=j*2.4
  var y=.17+.0195*j
  var spread=(1.-y)*rng.randf_range(.24,.37)
  var dir=Vector3.FORWARD.rotated(Vector3.UP,angle)
  var at=Vector3.UP*y
  var tip=at+dir*spread+Vector3.UP*(y-.52)*.125
  branch(at,at.lerp(tip,.78),.005,.001)
  for s in [-1,1]:
   var outer=tip+dir.cross(Vector3.UP)*s*spread*.57
   var low=at+Vector3.DOWN*.058
   var high=at+Vector3.UP*.137
   for k in [0,1,2,2,1,3]:
    st.set_normal((dir+Vector3.UP).normalized())
    st.set_color(Color(.42+y*.3,.7+y*.21,.44+y*.13,.5))
    st.set_uv([Vector2(.49,.82),Vector2(.5,.19),Vector2(.12,.86),Vector2(.13,.3)][k])
    st.add_vertex([low,high,outer-Vector3.UP*.036,outer+Vector3.UP*.054][k])
 st.index()
 st.set_material(mat)
 return st.commit()

func oak(mat):
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 branch(Vector3.DOWN*.081,Vector3.UP*.56,.034,.021)
 var ball=SphereMesh.new()
 ball.radial_segments=9
 ball.rings=5
 var arrays=ball.get_mesh_arrays()
 for i in 12:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
  var at=Vector3.UP*(.28+i*.014)
  var tip=Vector3.UP*(.48+i*.037)+dir*(.31-i*.018)
  branch(at,tip,.017,.005)
  var shade=Color.from_hsv(.19+.09*rng.randf(),.71,.46+i*.019,.18)
  for id in arrays[Mesh.ARRAY_INDEX]:
   var v=arrays[Mesh.ARRAY_VERTEX][id]
   var pos=tip+v*Vector3(.4,.37,.43)*(1.+.18*sin(83.*v.x+65.*v.z+i*2))
   st.set_normal((arrays[Mesh.ARRAY_NORMAL][id]+Vector3.UP*.24).normalized())
   st.set_color(shade)
   st.set_uv(arrays[Mesh.ARRAY_TEX_UV][id]*3.)
   st.add_vertex(pos)
 st.index()
 st.set_material(mat)
 return st.commit()

func grow(w,pines,shade):
 rng.seed=5837
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://canopy.gdshader")
 mat.set_shader_parameter("needles",preload("res://art/spruce.png"))
 mat.set_shader_parameter("leaves",preload("res://art/heath.png"))
 w.plants.append(mat)
 w.batches(fir(mat),pines,143)
 w.batches(oak(mat),shade,487)
