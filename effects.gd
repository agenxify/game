extends Node3D
var rain
var mist_spray=[]
var dust
var sparks
var engine=AudioStreamPlayer.new()
var flakes
var engine_bank=[]
var voice=-1
var gnats
var hail
var light

func particles(n,size,color,gravity,life):
 var f=CPUParticles3D.new()
 f.amount=n
 f.lifetime=life
 f.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 f.emission_box_extents=Vector3(10,3,10)
 f.gravity=gravity
 var mesh=BoxMesh.new()
 mesh.size=size
 var m=StandardMaterial3D.new()
 m.albedo_color=color
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mesh.material=m
 f.mesh=mesh
 add_child(f)
 f.emitting=true
 return f

var tones={}
func make_tone(hz,end,length,gain):
 var stream=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=16000
 var bytes=PackedByteArray()
 var samples=int(16000*length)
 bytes.resize(samples*2)
 var phase=0.
 for i in samples:
  var t=float(i)/samples
  phase+=lerpf(hz,end,t)*TAU/16000
  bytes.encode_s16(i*2,int(gain*minf(1,t*60)*exp(-6*t)*sin(phase)*32000))
 stream.data=bytes
 return stream

func tone_pitch(hz,end,length,gain):
 var key=Vector4(hz,end,length,gain)
 if not tones.has(key):tones[key]=make_tone(hz,end,length,gain)
 var player=AudioStreamPlayer.new()
 add_child(player)
 player.stream=tones[key]
 player.finished.connect(player.queue_free)
 player.play()

func _ready():
 # Prepare long thunder and impact sounds outside the physics loop.
 for args in [[84,23,4,.39],[107,20,.91,.81],[280,27,.34,.64],[130,27,.34,.64],[110,28,.37,.32]]:
  tones[Vector4(args[0],args[1],args[2],args[3])]=make_tone.callv(args)
 gnats=particles(33,Vector3(.021,.012,.014),Color(.13,.12,.085,.74),Vector3(0,.06,0),3.)
 gnats.emission_box_extents=Vector3(6,.7,6)
 gnats.initial_velocity_min=.3
 gnats.initial_velocity_max=1.6
 gnats.spread=165
 flakes=particles(1600,Vector3.ONE*.045,Color(.95,.97,1,.79),Vector3(.35,-2.4,0),3.)
 hail=particles(590,Vector3.ONE*.035,Color(.9,.96,1,.76),Vector3(1,-27,0),1.2)
 for s in [-1,1]:
  var spray=particles(128,Vector3(.026,.019,.07),Color(.67,.82,.89,.4),Vector3(0,-8.,0),.49)
  spray.emission_box_extents=Vector3(.14,.05,.14)
  spray.initial_velocity_min=1.25
  spray.initial_velocity_max=4.3
  spray.spread=28.
  spray.visible=false
  spray.local_coords=false
  mist_spray.append(spray)
 rain=particles(1100,Vector3(.009,.28,.009),Color(.71,.85,.9,.23),Vector3(-3,-32,0),1.2)
 dust=particles(100,Vector3.ONE*.016,Color(1,.88,.66,.28),Vector3(.13,.1,0),4.)
 sparks=particles(34,Vector3(.025,.08,.025),Color(1,.55,.12),Vector3.DOWN*11,.6)
 sparks.emission_box_extents=Vector3(.32,.2,.32)
 sparks.direction=Vector3.UP
 sparks.spread=65
 sparks.initial_velocity_min=2
 sparks.initial_velocity_max=6
 sparks.one_shot=true
 sparks.emitting=false
 # Seamless firing pulses with exhaust harmonics and a load-dependent shift.
 for cylinders in [4,6,8,10,12,3,2]:
  var stream=AudioStreamWAV.new()
  var pcm=PackedByteArray()
  pcm.resize(32000)
  for i in 16000:
   var angle=i*TAU/16000.
   var phase=angle*cylinders*9+sin(angle*9)*.24
   var cycle=0.
   for h in range(1,11):
    cycle+=sin(h*phase+.31*sin(phase*.5))*pow(float(h),-.82)
   var intake=sin(angle*18)*.5+.32*sin(phase*2+2.*sin(angle*9))
   pcm.encode_s16(i*2,roundi(13700*tanh(cycle+intake)))
  stream.format=AudioStreamWAV.FORMAT_16_BITS
  stream.mix_rate=16000
  stream.data=pcm
  stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
  stream.loop_end=16000
  engine_bank.append(stream)
 add_child(engine)
 engine.stream=engine_bank[0]
 engine.play()
 engine.volume_db=-80

func tick(game,dt):
 position=game.cam.position
 var c=game.climate
 var outdoors=not game.world.buildings.indoor or game.altitude>5
 for part in [rain,flakes,hail]:
  part.position.y=6
  part.gravity.x=-c.wind*3.
 var ice=1.-smoothstep(-.5,2.,c.air)
 rain.visible=outdoors and c.rain>.025 and ice<.98 and c.index!=24
 var headlights=game.cam.get_node("Torch").visible
 rain.mesh.material.albedo_color=Color(.71,.85,.9,(.31+.21*float(headlights))*c.rain*(1.-ice))
 for j in 2:
  var spray=mist_spray[j]
  var signed_speed=game.speed
  spray.visible=game.ride in [0,1] and outdoors and c.wet>.17 and absf(signed_speed)>6. and c.snow<.4
  spray.emitting=spray.visible
  if spray.visible:
   var vehicle=game.fleet[game.ride]
   var s=j*2.-1.
   spray.global_position=vehicle.to_global(Vector3(s*(.89 if game.ride==0 else .09),.125,1.42 if game.ride==0 else .92))
   spray.direction=vehicle.global_basis*Vector3(.33*s,.64,signf(signed_speed)).normalized()
   spray.mesh.material.albedo_color=Color(.66,.8,.91,c.wet*smoothstep(6.,29.,absf(signed_speed))*.42)

 hail.visible=outdoors and c.index==24
 flakes.visible=outdoors and c.rain>.025 and ice>.02
 flakes.mesh.material.albedo_color=Color(.95,.97,1.,ice*c.rain)
 gnats.visible=outdoors and game.p.distance_to(Vector2(3020,172))<230 and game.altitude<2 and c.rain<.2
 dust.visible=outdoors and c.daylight>.6 and c.rain<.01 and game.ride<0
 if game.ride<0:
  engine.volume_db=-80
 else:
  var id=game.factory.selected[game.ride]
  var source=[0,5,2,6][game.ride]
  if game.ride==0:
   var kind=game.factory.motors.cars[id][1]
   source=[0,1,2,3,1,2,4,4,1,2][kind]
   if id in [12,25,60,62]:source=1
  if source!=voice:
   voice=source
   engine.stream=engine_bank[source]
   engine.play()
  var throttle=float(Input.is_key_pressed(KEY_W))
  var ratio=abs(game.speed)/game.factory.stats(game.ride,id)[0]
  var rpm=ratio*5.7
  if game.ride<2:rpm-=floorf(rpm)*.68
  else:rpm=ratio*2.1
  engine.volume_db=-24+throttle*5+minf(4.,rpm)
  engine.pitch_scale=lerpf(engine.pitch_scale,.79+rpm*1.23+throttle*.32,1.-exp(-dt*8))
 if c.flash>.0 and c.flash>=.14-dt*.5:tone_pitch(84,23,4,.39)
