extends RefCounted

var mirror=SubViewport.new()
var reflected=Camera3D.new()
var film=ShaderMaterial.new()
var air=ShaderMaterial.new()
var blur=true
var lens=14.8
var lag=0.
var native=false
var screen
var pool=[]
var spot_material=ShaderMaterial.new()

func init(g):
 var w=g.world
 native=RenderingServer.get_current_rendering_method()=="forward_plus"
 if native:
  w.env.ssao_enabled=true
  w.env.ssao_radius=1.2
  w.env.ssao_intensity=1.5
  w.env.volumetric_fog_enabled=true
  w.env.volumetric_fog_length=135.
  w.env.volumetric_fog_density=.001
  w.env.volumetric_fog_albedo=Color("e2edff")
  var physical=CameraAttributesPhysical.new()
  physical.frustum_near=.09
  physical.frustum_far=6000.
  physical.exposure_aperture=5.6
  physical.exposure_shutter_speed=120.
  physical.frustum_focus_distance=14.
  physical.frustum_focal_length=lens*24./20.25
  g.cam.attributes=physical
 else:
  g.cam.attributes=CameraAttributesPractical.new()
 g.cam.attributes.exposure_multiplier=1.
 mirror.name="SurfaceMirror"
 mirror.use_occlusion_culling=true
 mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
 mirror.positional_shadow_atlas_size=0
 mirror.size=Vector2i(640,360)
 g.add_child(mirror)
 reflected.cull_mask=1
 reflected.far=600.
 reflected.near=.13
 reflected.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 mirror.add_child(reflected)
 reflected.current=true
 for mat in [w.land,w.sea.material_override]:
  mat.set_shader_parameter("reflection_map",mirror.get_texture())
 air.shader=preload("res://airlight.gdshader")
 air.render_priority=-125
 screen=MeshInstance3D.new()
 var quad=QuadMesh.new()
 quad.size=Vector2(2,2)
 screen.mesh=quad
 screen.layers=2
 screen.extra_cull_margin=1000
 screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 screen.material_override=air
 g.cam.add_child(screen)
 screen.position.z=-1.
 var canvas=CanvasLayer.new()
 canvas.layer=0
 g.add_child(canvas)
 var pass_rect=ColorRect.new()
 canvas.add_child(pass_rect)
 pass_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
 pass_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 film.shader=preload("res://film.gdshader")
 pass_rect.material=film
 spot_material.shader=preload("res://footprint.gdshader")
 var patch=PlaneMesh.new()
 patch.size=Vector2.ONE
 for i in 46:
  var shadow=g.factory.mount(g,patch)
  shadow.visible=false
  shadow.layers=2
  shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  shadow.material_override=spot_material
  pool.append(shadow)

func lens_motion(g,dt):
 var speed=absf(g.speed) if g.ride>=0 else 0.
 var weight=1. if dt<=0 else 1.-exp(-6.*dt)
 lens=lerpf(lens,14.8-2.2*smoothstep(8.,57.,speed)+(1.6 if g.cabin and g.ride>=0 else 0.),weight)
 # Physical focal length in mm on a 36 mm wide film gate.
 if native:
  g.cam.attributes.frustum_focal_length=lens*24./20.25
  var focus=7.7 if g.ride>=0 and not g.cabin else (3.4 if g.world.buildings.indoor else 16.)
  g.cam.attributes.frustum_focus_distance=lerpf(g.cam.attributes.frustum_focus_distance,focus,weight)
 else:g.cam.fov=rad_to_deg(2.*atan(20.25/(2.*lens)))
 var follow=g.ride==0 and not g.cabin
 lag=lerpf(lag,clampf(g.chassis.yaw_rate*.079,-.131,.131) if follow else 0.,weight)

var coastal_cells={}

# Water planar contribution fades to zero at 210 m. Account for the
# camera offset, terrain LOD and the entire cell before skipping a pass.
func water_in_range(w,q):
 var cell=Vector2i(((q-w.MID+Vector2.ONE*w.HALF)/64.).floor())
 if coastal_cells.has(cell):return coastal_cells[cell]
 var x=cell.x*16
 var y=cell.y*16
 if x<80 or y<80 or x+96>=w.GRID or y+96>=w.GRID:return true
 for row in range(y-80,y+97):
  var offset=row*w.GRID+x
  for i in range(offset-80,offset+97):
   if w.heights[i]<1.5:
    coastal_cells[cell]=true
    return true
 coastal_cells[cell]=false
 return false

func reflect_scene(g,outdoors):
 var w=g.world
 var ground=w.level(g.p)
 var road=outdoors and g.climate.wet>.045 and g.ride!=2 and w.road(g.p)<36. and ground>0.
 var ocean=outdoors and not road and ground<6. and water_in_range(w,g.p)
 var on=w.ultra and w.coast.airports.departure_time<0 and (road or ocean) and g.altitude<55 and g.interiors.storey==0
 var height=ground if road else 0.
 var plane_normal=Vector3.UP
 if road:
  var q=g.p
  plane_normal=Vector3(w.level(q-Vector2.RIGHT*3.)-w.level(q+Vector2.RIGHT*3.),6.,w.level(q-Vector2.DOWN*3.)-w.level(q+Vector2.DOWN*3.)).normalized()
 var d=Vector3(g.p.x,height,g.p.y).dot(plane_normal)
 w.land.set_shader_parameter("mirror_plane",Vector4(plane_normal.x,plane_normal.y,plane_normal.z,d))
 w.land.set_shader_parameter("mirror_active",on and road)
 w.sea.material_override.set_shader_parameter("mirror_active",on and ocean)
 mirror.render_target_update_mode=SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
 if not on:return
 var viewport=g.get_viewport().get_visible_rect().size
 var size=Vector2i(clampi(roundi(viewport.x/2),280,864),1)
 size.y=maxi(1,roundi(size.x*viewport.y/viewport.x))
 if mirror.size!=size:mirror.size=size
 var tr=g.cam.global_transform
 tr.origin-=2.*(tr.origin.dot(plane_normal)-d)*plane_normal
 # Preserve handedness and flip the image vertically when sampling.
 tr.basis=Basis(tr.basis.x.bounce(plane_normal),-tr.basis.y.bounce(plane_normal),tr.basis.z.bounce(plane_normal))
 reflected.global_transform=tr
 reflected.fov=g.cam.fov
 reflected.reset_physics_interpolation()

func contact(g):
 var i=0
 for actor in g.fleet+g.traffic.active.map(func(c):return c.node)+g.world.people+g.combat.walkers+g.combat.police+[g.interiors.host,g.body]:
  if i>=pool.size():break
  if not actor.visible or actor.position.distance_squared_to(g.cam.position)>1600:continue
  var slot=g.fleet.find(actor)
  if slot==2 or slot==3:continue
  var car=slot==0 or actor is MeshInstance3D
  var q=g.location(actor)
  var shadow=pool[i]
  var point=g.world.placement(q)
  if absf(actor.global_position.y-point.y)>.7:continue
  shadow.visible=true
  shadow.position=point+Vector3.UP*.041
  shadow.rotation=Vector3(atan((g.world.level(q+Vector2.UP)-g.world.level(q+Vector2.DOWN))*.5),0,atan((g.world.level(q+Vector2.RIGHT)-g.world.level(q+Vector2.LEFT))*.5))
  shadow.rotate_object_local(Vector3.UP,actor.rotation.y)
  shadow.scale=Vector3(3.15,1.,5.83) if car else (Vector3(1.24,1.,2.96) if slot==1 else Vector3(.87,1.,.64))
  i+=1
 for j in range(i,pool.size()):pool[j].visible=false

func update(g):
 var w=g.world
 var c=g.climate
 var outdoors=not w.buildings.indoor or g.altitude>4.
 var weather=c.rain*smoothstep(-1.,3.,c.air) if outdoors else 0.
 reflect_scene(g,outdoors)
 if native:
  w.env.ssao_enabled=w.ultra
  w.env.volumetric_fog_enabled=w.ultra
  w.env.volumetric_fog_density=(.00021+.00065*weather) if outdoors else .00007
 screen.visible=w.ultra
 var sun=g.cam.global_basis.inverse()*c.sun
 var size=g.get_viewport().get_visible_rect().size
 var xy=Vector2(sun.x,-sun.y)/(maxf(-sun.z,.05)*2.*tan(deg_to_rad(g.cam.fov)*.5))
 xy.x*=size.y/size.x
 air.set_shader_parameter("sun_uv",xy+Vector2.ONE*.5)
 air.set_shader_parameter("rays",smoothstep(.02,.42,-sun.z)*c.daylight*(1.-c.clouds*.93) if outdoors else 0.)
 air.set_shader_parameter("rain",weather)
 air.set_shader_parameter("local_ao",not native)
 air.set_shader_parameter("haze",clampf(c.mist*110.,.025,.72) if outdoors else .0)
 var lamps=PackedVector4Array()
 for lamp in g.headlights+[g.cam.get_node("Torch")]+w.buildings.marquees+w.coast.lamps+w.lights:
  if not lamp.visible or lamp.light_energy<=.01:continue
  var d=g.cam.to_local(lamp.global_position)
  if d.length_squared()>3600:continue
  if lamp is SpotLight3D:d-=g.cam.global_basis.inverse()*lamp.global_basis.z*5.
  lamps.append(Vector4(d.x,d.y,d.z,minf(1.,lamp.light_energy/6.)))
  if lamps.size()>=8:break
 air.set_shader_parameter("sources",lamps.size())
 lamps.resize(8)
 air.set_shader_parameter("lights",lamps)
 film.set_shader_parameter("night",c.night)
 film.set_shader_parameter("rain",weather)
 film.set_shader_parameter("quality",w.ultra)
 var shutter=smoothstep(9.,68.,absf(g.speed)) if blur and g.ride>=0 else 0.
 film.set_shader_parameter("shutter",shutter)
 film.set_shader_parameter("rotation",g.chassis.yaw_rate if g.ride==0 else 0.)
 film.set_shader_parameter("axis",Vector2(sin(g.orbit),cos(g.orbit))*signf(g.speed))
