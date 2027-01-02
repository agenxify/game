extends Node3D
var data=preload("res://data.json").data
var citizens=preload("res://citizens.gd").new()
var coast=preload("res://coast.gd").new()
var harbor:Node3D
var atlas=preload("res://terrain/atlas.json").data
var HUBS=[]
var routes=[]
var streets=preload("res://streets.gd").new()
var buildings=preload("res://town.gd").new()
var land=ShaderMaterial.new()
var plants=[]
var roads
var road_data
var swell=1.
var wind=0.
var grass_node
var texture_size=2048
var obstacles={}
var sea:MeshInstance3D
var crew
var lights=[]
var env=Environment.new()
var ultra=true
var small=[]
var center=Vector2.ZERO
var cache={}

func _ready():
 get_viewport().use_occlusion_culling=true
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.process_mode=Sky.PROCESS_MODE_REALTIME
 env.sky.radiance_size=Sky.RADIANCE_SIZE_256
 var sky=ShaderMaterial.new()
 sky.shader=preload("res://night.gdshader")
 sky.set_shader_parameter("clouds",preload("res://art/sky.png"))
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
 env.tonemap_exposure=.79
 env.ambient_light_color=Color("a1b8ce")
 env.ambient_light_energy=.105
 env.fog_enabled=true
 env.fog_sky_affect=.12
 env.fog_light_color=Color("182c39")
 env.fog_density=.0019
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.adjustment_enabled=true
 env.adjustment_saturation=1.17
 env.adjustment_contrast=1.046
 env.glow_enabled=true
 env.glow_intensity=.74
 env.glow_strength=.73
 env.glow_hdr_threshold=.93
 env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
 get_viewport().world_3d.environment=env
 sea=MeshInstance3D.new()
 var plane=PlaneMesh.new()
 plane.size=Vector2(8100,8100)
 plane.subdivide_depth=384
 plane.subdivide_width=384
 sea.layers=2
 sea.mesh=plane
 sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 sea.extra_cull_margin=12
 var water=ShaderMaterial.new()
 water.shader=preload("res://sea.gdshader")
 for mat in [water,sky]:mat.set_shader_parameter("panorama",preload("res://art/venice_sunset_1k.hdr"))
 water.set_shader_parameter("dome",preload("res://art/sky.png"))
 sea.material_override=water
 add_child(sea)

const MID=Vector2(0,-3038)
const HALF=4096
const GRID=2049
var people=[]
var heights=PackedFloat32Array()
var fan_phase=0.
var water_time=0.
var piers=[]
var relief_map:Texture2D

func district(q):
 var best=INF
 var index=0
 for i in HUBS.size():
  var d=q.distance_squared_to(HUBS[i])
  if d<best:
   best=d
   index=i
 return index

func road(q):
 var i=roundi(q.x+4096)
 var j=roundi(q.y+7134)
 if i<0 or j<0 or i>8191 or j>8191:return 100.
 return road_data[2*(j*8192+i)]/6.

# Road distance is rounded to a one metre grid. Reserve the widest lane,
# the sample error, a shoulder and the pedestrian's body radius.
func footpath(q:Vector2)->bool:
 return road(q)>=6. and not coast.bridge(q) and allowed(q)

func surface(q):
 var i=clampi(roundi(q.x+4096),0,8191)
 var j=clampi(roundi(q.y+7134),0,8191)
 return roundi(road_data[2*(j*8192+i)+1]/51.)

func sample_grid(x,z):
 if x<0 or z<0 or x>=GRID or z>=GRID:return -24.
 return heights[z*GRID+x]

func level(p:Vector2)->float:
 if coast.bridge(p):return 18.03
 for dock in coast.wharves:
  if dock.has_point(p):return 1.2
 return floor_at(p)

func floor_at(p:Vector2)->float:
 for pier in piers:
  if pier[1].has_point(p):return 1.2
 var v=(p-MID+Vector2.ONE*HALF)/4.
 var x=floori(v.x)
 var z=floori(v.y)
 var f=v-Vector2(x,z)
 var a=sample_grid(x+1,z)
 var b=sample_grid(x,z+1)
 if f.x+f.y<=1:return a*f.x+b*f.y+sample_grid(x,z)*(1-f.x-f.y)
 return a*(1-f.y)+b*(1-f.x)+sample_grid(x+1,z+1)*(f.x+f.y-1)

func textures(size):
 var packed=FileAccess.file_exists("res://terrain/0-color.bank")
 if not packed:size=512
 texture_size=size
 for suffix in ["color","relief"]:
  var pack=Texture2DArray.new()
  var layers:Array[Image]=[]
  for i in 9:
   var file=FileAccess.open("res://terrain/%d-%s.%s"%[i,suffix,"bank" if packed else "tile"],FileAccess.READ)
   var count=4096 if packed else 512
   while count>size:
    file.seek(file.get_position()+count*count*4)
    count>>=1
   var bytes=file.get_buffer(file.get_length()-file.get_position())
   layers.append(Image.create_from_data(size,size,true,Image.FORMAT_RGBA8,bytes))
  pack.create_from_images(layers)
  land.set_shader_parameter(suffix+"_maps",pack)

# Keep every border sample, including where neighboring tiles use different LODs.
func lod_indices(stride):
 var out=PackedInt32Array()
 for y in range(0,128,stride):
  for x in range(0,128,stride):
   var a=y*129+x
   var center_index=a+65*stride
   var edge=PackedInt32Array()
   for k in range(0,stride,1 if y==0 else stride):edge.append(a+k)
   for k in range(0,stride,1 if x+stride==128 else stride):edge.append(a+stride+k*129)
   for k in range(0,stride,1 if y+stride==128 else stride):edge.append(a+stride*130-k)
   for k in range(0,stride,1 if x==0 else stride):edge.append(a+(stride-k)*129)
   for i in edge.size():
    out.append(center_index)
    out.append(edge[i])
    out.append(edge[(i+1)%edge.size()])
 return out

func terrain():
 var bytes=FileAccess.get_file_as_bytes("res://terrain/island.bin")
 var image=Image.create_from_data(GRID,GRID,false,Image.FORMAT_RF,bytes)
 heights=bytes.to_float32_array()
 road_data=FileAccess.get_file_as_bytes("res://terrain/roads.bin").decompress(8192*8192*2,FileAccess.COMPRESSION_DEFLATE)
 roads=ImageTexture.create_from_image(Image.create_from_data(8192,8192,false,Image.FORMAT_RG8,road_data))
 relief_map=ImageTexture.create_from_image(image)
 sea.material_override.set_shader_parameter("field",relief_map)
 var m=land
 m.shader=preload("res://land.gdshader")
 m.set_shader_parameter("roads",roads)
 m.set_shader_parameter("meadow",preload("res://art/heath.png"))
 for layer in ["ground037","rock023"]:
  for suffix in ["alb_ht","nrm_rgh"]:
   var id=layer+"_"+suffix
   m.set_shader_parameter(id,load("res://art/"+id+".png"))
 textures(4096 if "--4k" in OS.get_cmdline_user_args() else 2048)
 var indices=PackedInt32Array()
 for z in 128:
  for x in 128:
   var i=z*129+x
   indices.append_array(PackedInt32Array([i,i+1,i+129,i+1,i+130,i+129]))
 var lods={1.1:lod_indices(4),2.8:lod_indices(8)}
 for row in 16:
  for col in 16:
   var points=PackedVector3Array()
   var normals=PackedVector3Array()
   for j in 129:
    var z=row*128+j
    for k in 129:
     var x=col*128+k
     points.append(Vector3(x*4-HALF,sample_grid(x,z),z*4-HALF+MID.y))
     normals.append(Vector3(sample_grid(x-1,z)-sample_grid(x+1,z),8,sample_grid(x,z-1)-sample_grid(x,z+1)).normalized())
   var arrays=[]
   arrays.resize(Mesh.ARRAY_MAX)
   arrays[Mesh.ARRAY_VERTEX]=points
   arrays[Mesh.ARRAY_NORMAL]=normals
   arrays[Mesh.ARRAY_INDEX]=indices
   var tile=MeshInstance3D.new()
   tile.mesh=ArrayMesh.new()
   tile.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],lods)
   tile.layers=2
   tile.material_override=m
   tile.visibility_range_end=5400
   add_child(tile)

func model(parent,key,pos):
 if not cache.has(key):cache[key]=load("res://models/"+key+".scn")
 var node=cache[key].instantiate()
 parent.add_child(node)
 node.position=pos
 if key in ["Car","Bike"]:node.get_child(0).visible=false
 if key.begins_with("crew"):
  for mesh in node.find_children("*","MeshInstance3D",true,false):
   var mat=mesh.get_active_material(0)
   if mat is StandardMaterial3D and not mat.albedo_texture and mesh.scale.length()>.22:
    var fabric=ShaderMaterial.new()
    fabric.shader=preload("res://fabric.gdshader")
    fabric.set_shader_parameter("dye",mat.albedo_color)
    fabric.set_shader_parameter("weave",preload("res://art/grit.png"))
    mesh.material_override=fabric
 return node
func placement(q):
 return Vector3(q.x,level(center+q),q.y)
func allowed(p:Vector2,boat=false,vehicle=false)->bool:
 if maxf(abs(p.x),abs(p.y+3038))>4800:return false
 if boat:
  for dock in coast.wharves:
   if dock.has_point(p):return false
  if coast.bridge(p):
   var pier_x=128+clampi(roundi((p.x-128)/48),0,36)*48
   if abs(p.x-pier_x)<2 and minf(abs(p.y+1758),abs(p.y+3678))>2.2:return false
  return floor_at(p)<-.2
 if coast.solid(p):return false
 if coast.bridge(p) and minf(abs(p.y+1758),abs(p.y+3678))>5.62:return false
 if level(p)<0 or buildings.solid(p,vehicle):return false
 var key=Vector2i((p/8).floor())
 for x in range(-1,2):
  for z in range(-1,2):
   for v in obstacles.get(key+Vector2i(x,z),[]):
    if p.distance_to(Vector2(v.x,v.z))<v.y:return false
 return true

signal scattering(mesh,transforms)

func scatter(mesh,list):
 scattering.emit(mesh,list)
 var node=MultiMeshInstance3D.new()
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=mesh
 mm.instance_count=list.size()
 for i in list.size():mm.set_instance_transform(i,list[i])
 node.multimesh=mm
 harbor.add_child(node)
 return node

func batches(mesh,transforms,distance,cell=256.):
 var regions={}
 for instance in transforms:
  var key=Vector2i(floori(instance.origin.x/cell),floori(instance.origin.z/cell))
  if not regions.has(key):regions[key]=[]
  regions[key].append(instance)
 for batch in regions.values():
  var group=scatter(mesh,batch)
  group.visibility_range_end=distance
  group.visibility_range_end_margin=48

func forest(rng):
 var ferns=[]
 var brush=[]
 var ground_rng=RandomNumberGenerator.new()
 ground_rng.seed=3421
 var rocks=[]
 var pines=[]
 var shade=[]
 var forest_noise=FastNoiseLite.new()
 forest_noise.seed=473
 forest_noise.frequency=.0028
 for j in 228000:
  var q=MID+Vector2(rng.randf_range(-3990,3990),rng.randf_range(-3710,3710))
  var y=floor_at(q)
  if y<4. or road(q)<10. or coast.reserve(q) or buildings.near_lot(q,9.):continue
  var patch=forest_noise.get_noise_2d(q.x,q.y)
  var barren=q.x>2700 and q.y< -2400 or y>340.
  var urban=q.y> -1900 and q.y<540 and q.x<670 and q.x> -1680
  if patch< -.27 or urban and patch<.14:continue
  if q.distance_squared_to(Vector2(3020,172))<470.*470. and j%4!=0:continue
  var stone=barren or rng.randf()<.094
  if stone and rng.randf()<.37:continue
  var h=rng.randf_range(8.,21.)*(1.+patch*.38)
  var key=Vector2i((q/8).floor())
  if not obstacles.has(key):obstacles[key]=[]
  obstacles[key].append(Vector3(q.x,h*.114 if stone else .024*h,q.y))
  if stone:
   rocks.append(Transform3D(Basis(Vector3.UP,j).scaled(Vector3(.19,.128,.17)*h),Vector3(q.x,y-.47,q.y)))
  else:
   var tropical=q.distance_squared_to(Vector2(3020,172))<510.*510.
   var hardwood=tropical or (y<181. and (urban or q.y>300 or patch+ground_rng.randf_range(-.46,.46)>-.09))
   var canopy=shade if hardwood else pines
   var size=h*(.85 if hardwood else 1.)
   var width=size*ground_rng.randf_range(.76,1.18)
   canopy.append(Transform3D(Basis(Vector3.UP,j).scaled(Vector3(width,size,width)),Vector3(q.x,y,q.y)))
   if y>247. or urban:continue
   for k in 5:
    var loc=q+Vector2.from_angle(ground_rng.randf()*TAU)*ground_rng.randf_range(.9,6.)
    if road(loc)<6.6 or buildings.near_lot(loc,4.) or coast.reserve(loc):continue
    var bottom=floor_at(loc)
    if bottom<2.8 or absf(bottom-y)>3.:continue
    var group=brush if k==0 else ferns
    var scale=ground_rng.randf_range(.55,1.5)*(1.43 if k==0 else 1.)
    group.append(Transform3D(Basis(Vector3.UP,j+k).scaled(Vector3.ONE*scale),Vector3(loc.x,bottom,loc.y)))
 preload("res://groves.gd").new().grow(self,pines,shade,ferns,brush)
 var stone=SphereMesh.new()
 stone.radial_segments=7
 stone.rings=4
 var rock=ShaderMaterial.new()
 rock.shader=preload("res://foliage.gdshader")
 rock.set_shader_parameter("pine",preload("res://art/ground.png"))
 rock.set_shader_parameter("stone",true)
 plants.append(rock)
 stone.material=rock
 batches(stone,rocks,620)
 meadow(rng)

func meadow(rng):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 7:
  var dx=rng.randf_range(-.16,.16)
  var dz=rng.randf_range(-.16,.16)
  var h=rng.randf_range(.14,.53)
  var side=Vector3(.021,0,0).rotated(Vector3.UP,i*2.4)
  var root=Vector3(dx,0,dz)
  var tip=root+Vector3(dx*.66,h,dz*.66)
  for point in [root-side,tip,root+side]:
   st.set_normal(Vector3.UP)
   st.add_vertex(point)
 var blade=st.commit()
 var m=ShaderMaterial.new()
 m.shader=preload("res://grass.gdshader")
 m.set_shader_parameter("field",relief_map)
 m.set_shader_parameter("roads",roads)
 m.set_shader_parameter("lots",buildings.mask)
 plants.append(m)
 blade.surface_set_material(0,m)
 var clumps=[]
 for i in 26000:
  clumps.append(Transform3D(Basis(Vector3.UP,i),Vector3(rng.randf_range(-40,40),0,rng.randf_range(-40,40))))
 grass_node=scatter(blade,clumps)
 grass_node.layers=2
 grass_node.custom_aabb=AABB(Vector3(-45,-60,-45),Vector3(90,1150,90))
 grass_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 small=[grass_node]

func build():
 if harbor:return
 for h in atlas.hubs:HUBS.append(Vector2(h[0],h[1]))
 for route in atlas.routes:
  var points=PackedVector2Array()
  for pt in route[1]:points.append(Vector2(pt[0],pt[1]))
  routes.append([route[0],points])
 terrain()
 harbor=Node3D.new()
 add_child(harbor)
 var rng=RandomNumberGenerator.new()
 rng.seed=79
 build_piers()
 for i in 9:
  var pole=model(harbor,"light",placement(Vector2(6.7 if i%2 else -6.7,477+i*8.6)))
  var lamp=OmniLight3D.new()
  pole.add_child(lamp)
  lamp.position.y=3.29
  lamp.light_color=Color("ffaf62")
  lamp.light_energy=2.7
  lamp.omni_range=10
  lights.append(lamp)
 buildings.build(self)
 streets.build(self)
 coast.build(self)
 for i in 9:
  var spot=Vector2(-6.6,539) if i==0 else buildings.front_door(buildings.nearest_home(HUBS[i]),1.7)
  resident(spot,i,data.exchanges[i][0])
 crew=people[0]
 forest(rng)

func resident(spot,index,title):
 if road(spot)<6.:
  for radius in range(1,17):
   if road(spot)>=6.:break
   for i in 12:
    var candidate=spot+Vector2.from_angle(i*TAU/12.)*radius
    if footpath(candidate):
     spot=candidate
     break
 var actor=citizens.person(harbor,placement(spot))
 actor.set_meta("story",index%9)
 actor.set_meta("title",title)
 actor.scale=Vector3(1.+.055*sin(index*5.),1.+.054*sin(index*3.4),1.)
 for part in actor.find_children("*","MeshInstance3D",true,false):
  part.visibility_range_end=minf(90.,part.visibility_range_end)
 people.append(actor)
 return actor

func wave(q,t):
 var depth=maxf(0,-floor_at(q))
 # Keep phase, harmonics and shoaling identical to sea.gdshader.
 var a=.062*q.x-.085*q.y+1.016*t
 var b=.102*q.x+.036*q.y-1.027*t
 var c=.113*q.x+.17*q.y+1.41*t
 var h=.81*sin(a)+.128*cos(2.*a+PI)+.43*cos(b)+.32*sin(c)
 h+=.23*cos(.14*q.x-.26*q.y+1.72*t)+.134*sin(.52*q.x+.38*q.y-2.54*t)
 h+=.118*cos(.28*q.x+.32*q.y+2.05*t)+.073*sin(.82*q.x-.29*q.y-2.91*t)
 var shoal=.16+.84*smoothstep(0.,8.,depth)+.21*exp(-pow((depth-3.6)*.46,2.))
 return swell*h*shoal

func update_water(q,t):
 fan_phase+=(t-water_time)*(.22+wind*.97)
 water_time=t
 for fan in streets.fans:fan.rotation.z=fan_phase+fan.get_index()
 sea.position=Vector3(q.x,0,q.y)
 sea.material_override.set_shader_parameter("clock",t)
 grass_node.position=Vector3(floor(q.x/4)*4,0,floor(q.y/4)*4)
 plants[-1].set_shader_parameter("center",q)

func build_piers():
 for loc in [Vector2(0,500),Vector2(3020,172),Vector2(2200,-998),Vector2(-1850,-300)]:
  var direction=Vector2.DOWN
  var q=loc
  while floor_at(q)>1.2:q.y+=.5
  q.y+=10.
  var extent=Vector2(2.55,12.5) if direction.x==0 else Vector2(12.5,2.55)
  var pier=model(harbor,"dock",Vector3(q.x,0,q.y))
  pier.rotation.y=atan2(direction.x,direction.y)
  var title=data.regions[district(q)].name.to_upper()
  for label in pier.find_children("*","Label3D",true,false):
   label.text=title
   label.pixel_size*=.36
   label.position.x+=2.26
   label.position.y+=.72
   label.visibility_range_end=32
  piers.append([q,Rect2(q-extent,extent*2),direction])
  for side in [-1,1]:
   var bulb=OmniLight3D.new()
   pier.add_child(bulb)
   bulb.position=Vector3(2.4*side,2.32,12)
   bulb.light_energy=1.65
   bulb.light_color=Color("ffc28a")
   bulb.omni_range=8
   lights.append(bulb)
