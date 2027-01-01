extends Node3D
var rain
var dust
var sparks
var engine=AudioStreamPlayer.new()
var flakes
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

func tone_pitch(hz,end,length,gain):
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
 var player=AudioStreamPlayer.new()
 add_child(player)
 player.stream=stream
 player.finished.connect(player.queue_free)
 player.play()

func _ready():
 flakes=particles(1600,Vector3.ONE*.045,Color(.95,.97,1,.79),Vector3(.35,-2.4,0),3.)
 hail=particles(590,Vector3.ONE*.035,Color(.9,.96,1,.76),Vector3(1,-27,0),1.2)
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
 var wave=AudioStreamWAV.new()
 var bytes=PackedByteArray()
 bytes.resize(1600)
 for i in 800:bytes.encode_s16(i*2,int(7000*sin(i*TAU/400)+2200*sin(i*TAU/200)))
 wave.format=AudioStreamWAV.FORMAT_16_BITS
 wave.mix_rate=16000
 wave.data=bytes
 wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
 wave.loop_end=800
 add_child(engine)
 engine.stream=wave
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
 rain.mesh.material.albedo_color=Color(.71,.85,.9,.28*c.rain*(1.-ice))
 hail.visible=outdoors and c.index==24
 flakes.visible=outdoors and c.rain>.025 and ice>.02
 flakes.mesh.material.albedo_color=Color(.95,.97,1.,ice*c.rain)
 dust.visible=outdoors and c.daylight>.6 and c.rain<.01 and game.ride<0
 engine.volume_db=-80 if game.ride<0 else -21
 engine.pitch_scale=.85+abs(game.speed)*.054
 if c.flash>.0 and c.flash>=.14-dt*.5:tone_pitch(84,23,4,.39)
