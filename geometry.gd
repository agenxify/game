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

func finish(mat):
 st.index()
 st.set_material(mat)
 return st.commit()
