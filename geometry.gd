extends RefCounted
# Batch solid parts into one indexed mesh per reusable design.
var st=SurfaceTool.new()
var cube=BoxMesh.new().get_mesh_arrays()
func _init():
 st.begin(Mesh.PRIMITIVE_TRIANGLES)

func box(at,size,paint,rotation=Vector3.ZERO,channel=1.):
 var color=Color(paint)
 color.a=channel
 var b=Basis.from_euler(rotation)
 for i in cube[Mesh.ARRAY_INDEX]:
  st.set_normal(b*cube[Mesh.ARRAY_NORMAL][i])
  st.set_color(color)
  st.add_vertex(at+b*(cube[Mesh.ARRAY_VERTEX][i]*size))

# Chamfered extrusion with a separate flat normal for each side.
func bevel(at,size,r,paint,channel=1.):
 var x=size.x*.5
 var y=size.y*.5
 var z=size.z*.5
 var edge=[Vector3(x-r,y,0),Vector3(-x+r,y,0),Vector3(-x,y-r,0),Vector3(-x,-y+r,0),Vector3(-x+r,-y,0),Vector3(x-r,-y,0),Vector3(x,-y+r,0),Vector3(x,y-r,0)]
 var c=Color(paint)
 c.a=channel
 st.set_color(c)
 for j in 8:
  var a=edge[j]
  var b=edge[(j+1)%8]
  var dz=Vector3.BACK*z
  st.set_normal((b-a).cross(Vector3.BACK).normalized())
  for v in [a-dz,a+dz,b-dz,b-dz,a+dz,b+dz]:st.add_vertex(at+v)
  st.set_normal(Vector3.BACK)
  for v in [Vector3.ZERO,b,a]:st.add_vertex(at+v+dz)
  st.set_normal(Vector3.FORWARD)
  for v in [Vector3.ZERO,a,b]:st.add_vertex(at+v-dz)

func finish(mat):
 st.index()
 st.set_material(mat)
 return st.commit()
