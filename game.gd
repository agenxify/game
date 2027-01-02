extends Node3D
@onready var world=$World
@onready var cam=$Camera
var interiors=preload("res://interiors.gd").new()
var combat=preload("res://combat.gd").new()
var optics=preload("res://cinematography.gd").new()
var chassis=preload("res://chassis.gd").new()
var slip=Vector2.ZERO
var third=false
var body
var factory=preload("res://fleet.gd").new()
var tracks=preload("res://tracks.gd").new()
var traffic=preload("res://traffic.gd").new()
var climate=preload("res://climate.gd").new()
var garage=preload("res://garage.gd").new()
var chart=preload("res://chart.gd").new()
var mini=preload("res://minimap.gd").new()
var p=Vector2(0,541)
var previous=p
var velocity=Vector2.ZERO
var yaw=0.
var pitch=0.
var look=Vector2.ZERO
var orbit=0.
var previous_yaw=0.
var last_height=0.
var speed=0.
var altitude=0.
var flight=0.
var ride=-1
var fleet=[]
var offsets=[Vector2(-2.65,532),Vector2(2.34,533),Vector2(4.3,570),Vector2(-19,522)]
var wheels=[null,null]
var rider
var headlights=[]
var playing=false
var rumble=AudioStreamPlayer.new()
var menu=ColorRect.new()
var prompt=Label.new()
var fx=preload("res://effects.gd").new()
var events=preload("res://encounters.gd").new()
var cabin=false
var waypoint=null
var caption=Label.new()
var message=0.
var held
var stop_time=0.
var kick=0.
var step=0.
var foot=0.
var steer=0.
var suspension=0.
var mute=false
var clock=0.
var jump=0.
var vertical=0.
var ui_timer=0.
var surf_sample=Vector2.INF
var coast_distance=68.

func label(node,where,size):
 $UI.add_child(node)
 node.position=where
 node.add_theme_font_size_override("font_size",size)
 node.add_theme_color_override("font_color",Color("fff9ee"))
 node.add_theme_constant_override("outline_size",5)

func _ready():
 Input.use_accumulated_input=false
 add_child(rumble)
 rumble.stream=preload("res://art/surf.wav")
 rumble.finished.connect(func():rumble.play())
 label(caption,Vector2(0,554),20)
 caption.size.x=1280
 caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 label(prompt,Vector2(0,624),18)
 prompt.size.x=1280
 prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 for ui in [chart,garage,mini]:
  $UI.add_child(ui)
  ui.game=self
  ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  ui.visible=false
 mini.mouse_filter=Control.MOUSE_FILTER_IGNORE
 $UI.add_child(menu)
 menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 menu.color=Color("05191fb8")
 var title=Label.new()
 label(title,Vector2(94,151),67)
 title.text="SOLANA COAST"
 title.reparent(menu)
 var hint=Label.new()
 label(hint,Vector2(100,263),20)
 hint.text="P A C I F I C    /    F R E E    R O A M\n\nEnter    Explore or resume\n\nWASD   Move      E   Interact      Shift   Run      F   Light\nG   Motor pool      M   Map      Home   Harbor\nT   Time      Y   Weather      C   Camera      Esc   Pause\nH   Textures      Q   Quality      R   Reload      B   Sound"
 hint.reparent(menu)
 add_child(fx)
 events.game=self
 add_child(events)
 held=world.model(cam,"torch",Vector3(.247,-.231,-.33))
 held.scale=Vector3.ONE*.73
 for part in held.find_children("*","MeshInstance3D",true,false):part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 $Camera/Torch.visible=false
 world.build()
 for i in 4:
  fleet.append(factory.create(self,i,0))
  var lamp=SpotLight3D.new()
  add_child(lamp)
  lamp.light_energy=11
  lamp.light_color=Color("ffe2b0")
  lamp.spot_angle=32
  lamp.spot_range=58
  lamp.shadow_enabled=true
  lamp.visible=false
  headlights.append(lamp)
 tracks.bind(world.land)
 traffic.start(self)
 world.coast.airports.populate(self)
 garage.start()
 interiors.init(self)
 add_child(combat)
 combat.start(self)
 body=world.citizens.person(self,Vector3.ZERO)
 body.scale=Vector3.ONE*.97
 body.visible=false
 optics.init(self)
 recover()
 climate.tick(self,0)
 world.update_water(p,0)
 fx.tick(self,0)

func land_at(q):
 p=q
 velocity=Vector2.ZERO
 slip=Vector2.ZERO
 altitude=0.
 speed=0.
 jump=0.
 vertical=0.
 flight=0.
 snap_camera()

func replace(slot,id,q,angle):
 var old=fleet[slot]
 old.visible=false
 old.queue_free()
 fleet[slot]=factory.create(self,slot,id)
 fleet[slot].position=world.placement(q)
 fleet[slot].rotation.y=angle
 fleet[slot].reset_physics_interpolation()

func begin():
 chart.visible=false
 garage.visible=false
 mini.visible=true
 fx.visible=true
 if not rumble.playing:rumble.play()
 playing=true
 combat.update_ui()
 menu.visible=false
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 snap_camera()

func pause_for(panel):
 playing=false
 combat.update_ui()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 for ui in [menu,garage,chart,mini]:ui.visible=panel==ui
 panel.move_to_front()
 panel.queue_redraw()

func say(text,seconds=3.0):
 message=seconds
 caption.text=text

func snap_camera():
 previous=p
 previous_yaw=yaw
 last_height=fleet[ride].position.y if ride>=0 else ground()+jump
 update_camera(0.)

func park(i):
 var v=fleet[i]
 var q=offsets[i]
 if i==3 and factory.selected[3]>=2:q=world.coast.AIRFIELDS[0]+Vector2(-154,731)
 if i==2:q=Vector2(2.96+v.scale.x*1.37,568.+v.scale.z*1.49)
 v.position=Vector3(q.x,world.level(q) if i!=2 else 0,q.y)
 v.rotation=Vector3(0,PI if i==2 else 0,0)
 v.visible=true
 v.reset_physics_interpolation()
 headlights[i].visible=false

func recover():
 chassis.reset()
 interiors.clear()
 slip=Vector2.ZERO
 ride=-1
 speed=0
 message=0.
 caption.text=""
 prompt.text=""
 altitude=0
 flight=0
 steer=0
 orbit=0
 yaw=0
 pitch=0
 look=Vector2.ZERO
 jump=0
 vertical=0
 velocity=Vector2.ZERO
 cabin=false
 rider.visible=false
 world.crew=world.people[0]
 events.bind()
 for i in 4:park(i)
 p=Vector2(0,541)
 snap_camera()

func deploy(slot,i):
 recover()
 if slot==3 and i>=2:
  land_at(world.coast.AIRFIELDS[0]+Vector2(-154,731))
  replace(slot,i,p,0.)
  board(slot)
  return
 var old=fleet[slot]
 old.visible=false
 old.queue_free()
 fleet[slot]=factory.create(self,slot,i)
 park(slot)
 board(slot)

func location(v):
 return Vector2(v.global_position.x,v.global_position.z)

func board(slot):
 chassis.reset()
 slip=Vector2.ZERO
 ride=slot
 rider.visible=ride==1
 events.beat=-1
 jump=0
 vertical=0
 p=location(fleet[ride])
 yaw=fleet[ride].rotation.y
 pitch=0
 orbit=0
 steer=0
 speed=0
 message=0.
 caption.text=""
 prompt.text=""
 suspension=0
 velocity=Vector2.ZERO
 look=Vector2.ZERO
 snap_camera()
 if ride==3 and factory.selected[3]>=2:say("W   Accelerate to 22 m/s      Space   Climb      Ctrl   Descend",5)
 elif ride==3:say("Space   Ascend      Ctrl   Descend      WASD   Fly",4)
 else:say(factory.title(slot,factory.selected[slot]),2.)

func ground():
 return interiors.elevation if interiors.storey else world.level(p)

func action(use=false):
 if ride>=0:
  if use:
   if abs(speed)>=3 or altitude>.17:say("Land and stop first." if ride==3 else "Slow down first.",2)
   else:
    for radius in [2.3,3.6,5.2,7.5,10.]:
     if ride==2 and radius<fleet[2].scale.x*1.28:continue
     for n in 24:
      var q=p+Vector2.RIGHT.rotated(n*TAU/24.)*radius
      if world.allowed(q) and not traffic.blocked(q):
       fleet[ride].visible=true
       rider.visible=false
       headlights[ride].visible=false
       ride=-1
       p=q
       speed=0
       yaw+=orbit
       orbit=0.
       look=Vector2.ZERO
       snap_camera()
       return ""
    say("Pull alongside a pier or beach.")
  return ""

 for i in [2,3]:
  var dock=world.piers[i][0]
  if p.distance_to(dock+Vector2(0,10))<3.6:
   if use:
    replace(2,2,dock+Vector2(0,18),PI)
    board(2)
   return "E   Launch harbor boat"
 var service=interiors.action(use)
 if service!="" or interiors.storey:return service
 for actor in world.people:
  if actor.get_meta("down",false):continue
  if actor!=world.crew and p.distance_to(location(actor))<3.:
   world.crew=actor
   events.bind()
 if not world.crew.get_meta("down",false) and p.distance_to(location(world.crew))<2.9:
  if use:events.speak()
  return "" if events.beat>0 else "E   Talk to "+events.words[0]+("      V   Used car offer" if garage.neighbor()>=0 else "")
 var offer=garage.interact(use)
 if offer!="":return offer
 var nearest=-1
 var d=4.6
 for i in fleet.size():
  var distance=p.distance_to(location(fleet[i]))
  if i==2:distance/=maxf(1.,fleet[i].scale.x*.87)
  if distance<d:
   nearest=i
   d=distance
 if nearest>=0:
  if use:board(nearest)
  return "E   "+factory.title(nearest,factory.selected[nearest]).split(" · ")[0]
 return ""

func _input(event):
 if world.coast.airports.departure_time>=0:
  if event is InputEventKey and event.pressed and event.keycode==KEY_SPACE:world.coast.airports.fly(self,10.)
  return
 if event is InputEventKey and event.pressed and not event.echo:
  if interiors.marker.visible:
   interiors.handle(event.keycode)
   return
  if garage.visible:
   garage.handle(event.keycode)
   return
  match event.keycode:
   KEY_F11:
    var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
   KEY_ENTER:begin()
   KEY_ESCAPE,KEY_P:
    if playing:pause_for(menu)
    else:begin()
   KEY_M:
    if chart.visible:begin()
    elif playing:pause_for(chart)
   KEY_G:
    if playing:
     garage.open("garage",maxi(ride,0))
   KEY_N:
    optics.blur=not optics.blur
    say("Motion blur on" if optics.blur else "Motion blur off")
   KEY_B:
    mute=not mute
    AudioServer.set_bus_mute(0,mute)
   KEY_H:
    if playing:
     world.textures(4096 if world.texture_size==2048 else 2048)
     say("Terrain textures   %d px"%world.texture_size,2)
   KEY_Q:
    world.ultra=not world.ultra
    world.sea.material_override.set_shader_parameter("ultra",world.ultra)
    for n in world.small:n.visible=world.ultra
    get_viewport().msaa_3d=Viewport.MSAA_4X if world.ultra else Viewport.MSAA_DISABLED
    say("High" if world.ultra else "Performance")
   KEY_T:
    if playing:
     climate.hour=fposmod(climate.hour+3.,24.)
     say("%02d:%02d"%[climate.hour,int(climate.hour*60)%60],2)
   KEY_Y:
    if playing:
     climate.choose(climate.index+(-1 if event.shift_pressed else 1))
     say(climate.PRESETS[climate.index][0],2)
   KEY_U:
    climate.auto_weather=not climate.auto_weather
    say("Forecast on" if climate.auto_weather else "Weather locked",2)
   KEY_C:
    if ride<0:third=not third
    if ride>=0:
     cabin=not cabin
     fleet[ride].visible=not cabin
     orbit=0.
     snap_camera()
   KEY_F:
    if playing:$Camera/Torch.visible=not $Camera/Torch.visible
   KEY_E:
    if playing:action(true)
   KEY_V:
    if playing and ride<0 and not interiors.storey:
     var offer=garage.neighbor()
     if offer>=0:garage.open("Private sale",offer)
   KEY_J:
    if playing:garage.job()
   KEY_HOME:
    if playing:recover()
   KEY_R:
    if playing:combat.reload_weapon()
   KEY_1:
    if playing:combat.equip(-1)
   KEY_2:
    if playing:combat.cycle(1)
   KEY_SPACE:
    if playing and ride<0 and jump==0:vertical=5
 if playing and event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP:combat.cycle(1)
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:combat.cycle(-1)
  if event.button_index==MOUSE_BUTTON_LEFT:combat.fire()
 if playing and event is InputEventMouseMotion:
  look+=event.screen_relative*.00245

func forward():
 return Vector2(-sin(yaw),-cos(yaw))

func impact(force):
 if force<3 or kick>.17:return
 kick=clampf(force/23,.16,1)
 stop_time=.052
 fx.tone_pitch(110,28,.37,.32)
 if ride in [0,1]:
  fx.sparks.position=Vector3(0,-.6,-2)
  fx.sparks.restart()
  fx.tone_pitch(470,60,.19,.14)

func game_brakes():
 return factory.motors.cars[factory.selected[0]][4]

func move_player(dt,f,s):
 if stop_time>0:
  stop_time-=dt
  return
 var front=forward()
 if ride<0:
  var goal=(front*f+Vector2(-front.y,front.x)*s).limit_length()*(8.2 if Input.is_key_pressed(KEY_SHIFT) else 4.5)
  velocity=velocity.lerp(goal,1-exp(-dt*(8.4 if goal else 12)))
  var old=p
  for axis in 2:
   var q=p
   q[axis]+=velocity[axis]*dt
   var valid=interiors.allowed(q) if interiors.storey else world.allowed(q) and not traffic.blocked(q)
   for i in fleet.size():
    if not interiors.storey and q.distance_to(location(fleet[i]))<(.62 if i==1 else 1.33):valid=false
   if valid:p=q
   else:
    impact(abs(velocity[axis]))
    velocity[axis]=0
  step+=old.distance_to(p)
  if step>foot+1.35:
   foot=step
   fx.tone_pitch(94,30,.18,.13)
  if jump or vertical:
   vertical-=dt*14
   jump=maxf(0,jump+vertical*dt)
   if jump==0:
    impact(abs(vertical))
    vertical=0
 else:
  var spec=factory.stats(ride,factory.selected[ride])
  var top=float(spec[0])
  var thrust=float(spec[1])
  var grip=1.
  var grade=0.
  if ride<2:
   var surface=world.surface(p)
   var road=world.road(p)<5
   var ground=[1.,.75,.82,.84,.66][surface] if road else .49
   grip=ground*(1.-.38*maxf(climate.snow,smoothstep(192.,302.,world.level(p)))-.14*climate.wet)
   top*=sqrt(grip)
   thrust*=grip
   grade=(world.level(p+front)-world.level(p-front))*.5
  if ride==3:
   var lift=float(Input.is_key_pressed(KEY_SPACE))-float(Input.is_key_pressed(KEY_CTRL))
   var plane=factory.selected[3]>=2
   if plane and speed<22:lift=-1.
   flight=lerpf(flight,lift*(23. if plane else 14.),1.-exp(-dt*4.))
   altitude=clampf(altitude+flight*dt,0.,1350.)
   if not plane and altitude<.7:
    f=0
    speed=0.
   if not plane:
    factory.rotor.rotate_y(28.*dt)
    factory.tail.rotate_x(36.*dt)
  var before_drive=speed
  var drag=thrust*speed*abs(speed)/(top*top)
  var drive=f*thrust*(1.8 if speed*f<0 else 1.)
  if ride==0 and f*speed<0:
   drive=f*game_brakes()*grip
   if abs(speed)<.6:speed=0.
  speed+=dt*(drive-drag-9.81*sin(atan(grade)))
  if not f:speed=move_toward(speed,0,dt*[1.7,2.3,1.2,3.6][ride])
  speed=lerpf(speed,clampf(speed,-top*.46,top),1-exp(-6*dt))
  var drift=ride==0 and Input.is_key_pressed(KEY_SPACE)
  if drift:speed=move_toward(speed,0.,dt*(1.8 if f else 13.)*grip)
  if ride in [1,2] and Input.is_key_pressed(KEY_SPACE):speed=move_toward(speed,0,dt*22*grip)
  steer=lerpf(steer,s,1-exp(-[6.,8.,2.6,3.2][ride]*dt*grip))
  var turn=clampf(speed/5,-1,1)/(1.+abs(speed)*.025) if ride!=3 else .82
  if ride==0:
   var group=factory.motors.cars[factory.selected[0]][1]
   yaw-=chassis.step(dt,speed,(speed-before_drive)/dt,s,drift,grip,spec[2],group)
   speed*=exp(-dt*minf(.9,chassis.slide*.46))
  else:yaw-=dt*steer*spec[2]*turn*sqrt(grip)
  front=forward()
  var motion=front*speed
  if ride==0:
   motion+=Vector2(-front.y,front.x)*chassis.lateral
   slip=motion
  var sub=maxi(1,ceili(motion.length()*dt/.48))
  var v=fleet[ride]
  for n in sub:
   var q=p+motion*dt/sub
   var valid=world.allowed(q,ride==2,true)
   if ride==3:
    valid=abs(q.x)<4700 and abs(q.y+3038)<4700
    if not world.allowed(q,false,true):altitude=maxf(altitude,8.)
   elif ride<2:
    var width=.91 if ride==0 else .34
    var length=1.65 if ride==0 else .88
    if ride==0 and factory.selected[0]>=120:
     width=1.26
     length=3.7 if factory.selected[0]==120 else 2.5
    for side in [-1,1]:
     var tire=q+front*sign(speed)*length+front.orthogonal()*width*side
     if not world.allowed(tire,false,true) or abs(world.level(tire)-world.level(q))>1.48:valid=false
    if traffic.blocked(q+front*1.55):
     valid=false
     if abs(speed)>9 and kick<.12:combat.crime(1)
   else:
    var lead=q+front*sign(speed)*v.scale.z*1.96
    if speed!=0 and not world.allowed(lead,true):valid=false
   if altitude<3.:
    for i in 4:
     if i!=ride and q.distance_to(location(fleet[i]))<1.65:valid=false
   if valid:p=q
   else:
    impact(abs(speed))
    if ride==0:chassis.reset()
    if ride==0:
     var slide=Vector2(motion.x,0) if abs(motion.x)>abs(motion.y) else Vector2(0,motion.y)
     if world.allowed(p+slide*dt/sub,false,true) and not traffic.blocked(p+slide*dt/sub+front*1.55):
      p+=slide*dt/sub
      speed*=.84
      slip=slide
      break
     slip=Vector2.ZERO
    speed=-speed*.08
    break
  var h=world.level(p)
  if ride==2:h=world.wave(p,clock)
  if ride==3:h=maxf(0.,h)+altitude
  if ride==2:
   var span=v.scale.z*2.05
   var fore=world.wave(p+front*span,clock)
   var aft=world.wave(p-front*span,clock)
   var displacement=sqrt(v.scale.x)
   h=h*.55+(fore+aft)*.225
   suspension+=((h-v.position.y)*81./displacement-suspension*13./sqrt(displacement))*dt
   v.position=Vector3(p.x,clampf(v.position.y+suspension*dt,h-.41,h+.65),p.y)
  else:
   suspension+=((h-v.position.y)*220-suspension*21)*dt
   v.position=Vector3(p.x,maxf(h-.05,v.position.y+suspension*dt),p.y)
  v.rotation.y=yaw
  var lateral=front.orthogonal()
  var bank=atan((world.level(p+lateral)-world.level(p-lateral))*.5)
  var incline=atan(grade)
  if ride==0:
   incline+=chassis.pitch
   bank+=chassis.roll
  if ride==2:
   var span=v.scale.z*2.05
   incline=atan((world.wave(p+front*span,clock)-world.wave(p-front*span,clock))/(span*2))+.002*speed
   bank=atan((world.wave(p+lateral,clock)-world.wave(p-lateral,clock))*.5)/sqrt(v.scale.x)
  if ride==3:
   bank=-steer*.19
   incline=-speed*.003
   if factory.selected[3]>=2:
    bank=-steer*.56*smoothstep(0.,12.,altitude)
    incline=atan2(flight,maxf(25.,speed))*smoothstep(0.,4.,altitude)
  v.rotation.x=lerpf(v.rotation.x,incline,1-exp(-9*dt))
  v.rotation.z=lerpf(v.rotation.z,bank+steer*speed/top*[0.,-.41,.12,0.][ride],1-exp(-9*dt))
  v.visible=not cabin
  if ride<2:wheels[ride].spin(dt,speed,chassis.rack if ride==0 else steer,world)
  if ride==1:rider.pose(steer,speed,clock)
  var lamp=headlights[ride]
  lamp.visible=$Camera/Torch.visible
  lamp.transform=v.transform.orthonormalized().translated_local(Vector3(0,[.98,1.22,1.72,1.56][ride],[-2.41,-.94,-2.6,-2.9][ride]*v.scale.z))
  lamp.rotate_object_local(Vector3.RIGHT,-.12)

func update_camera(dt):
 optics.lens_motion(self,dt)
 var alpha=Engine.get_physics_interpolation_fraction() if dt>0 else 1.
 var q=previous.lerp(p,alpha)
 var h=lerpf(last_height,ground()+jump if ride<0 else fleet[ride].position.y,alpha)
 var tilt=pitch-kick*.044
 var roll=0.
 var look_yaw=yaw
 if ride<0:
  h+=1.7+.014*sin(step*2.3)
  if third and combat.current<0 and not world.buildings.indoor:
   var back=-forward()
   for j in 14:
    if not world.allowed(q+back*.26):break
    q+=back*.26
    h+=.061
   h=maxf(h,world.level(q)+.38)
   tilt-=.16
 else:
  var v=fleet[ride]
  var body_yaw=lerp_angle(previous_yaw,yaw,alpha)
  look_yaw=body_yaw+orbit+optics.lag
  if cabin:
   h+=[1.57,1.51,1.87,1.68][ride]*v.scale.y
   tilt+=v.rotation.x*.64
   roll=v.rotation.z*.48
  else:
   var distance=[7.7,5.05,7.9,15.][ride]+abs(speed)*.016
   if ride==2:distance*=pow(v.scale.z,.76)
   tilt=clampf(pitch-.225,-1.14,.23)
   var aim=h+[1.22,1.1,1.52,1.73][ride]*v.scale.y
   if ride==3 and factory.selected[3]>=2:distance*=1.65
   var back=Vector2(sin(look_yaw),cos(look_yaw))*cos(tilt)
   for j in range(1,13):
    var along=distance*j/12.
    if aim-sin(tilt)*along<world.level(q+back*along)+6 and world.buildings.near_lot(q+back*along,.28):
     distance=maxf(1.,along-distance/11.)
     break
   q+=back*distance
   h=maxf(world.level(q)+.68,aim-sin(tilt)*distance)
   tilt=atan2(aim-h,maxf(.1,cos(tilt)*distance))
 cam.position=Vector3(q.x,h,q.y)
 cam.rotation=Vector3(tilt,look_yaw,roll)
 body.visible=third and ride<0 and combat.current<0 and not world.buildings.indoor
 held.visible=not body.visible and combat.current<0 and ride<0 and $Camera/Torch.visible and events.beat<0
 $Camera/Torch.light_energy=0 if ride>=0 else 3.3

func _process(dt):
 if world.coast.airports.departure_time>=0:
  world.coast.airports.fly(self,dt)
  optics.update(self)
  return
 if not playing:return
 # Apply unscaled device motion on rendered frames. Never recenter during mouse input.
 var turn=look*(1.-exp(-dt*68.))
 look-=turn
 turn.x+=dt*1.95*(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)))
 if ride<0:yaw-=turn.x
 else:orbit=wrapf(orbit-turn.x,-PI,PI)
 pitch=clampf(pitch-turn.y+dt*1.45*(int(Input.is_key_pressed(KEY_UP))-int(Input.is_key_pressed(KEY_DOWN))),-1.35,1.35)
 update_camera(dt)
 optics.update(self)
 fx.tick(self,dt)
 ui_timer-=dt
 if ui_timer<0:
  ui_timer=.083
  mini.queue_redraw()
  prompt.text=action()

func _physics_process(dt):
 if not playing:return
 previous=p
 previous_yaw=yaw
 last_height=ground()+jump if ride<0 else fleet[ride].position.y
 clock+=dt
 message-=dt
 if message<0:caption.text=""
 kick*=exp(-dt*10)
 climate.tick(self,dt)
 var f=int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S))
 var s=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
 move_player(dt,f,s)
 interiors.tick()
 body.position=Vector3(p.x,ground()+jump,p.y)
 body.rotation.y=yaw+PI
 for i in 2:
  var leg=body.get_child(i+1)
  var phase=sin(step*2.64+PI*i)*minf(1.,velocity.length()*.25)
  leg.rotation.x=.44*phase
  leg.position.z=-.93*sin(leg.rotation.x)
  leg.position.y=.93*(1-cos(leg.rotation.x))
  body.find_child("Arm%d"%i,true,false).rotation.x=-.32*phase
 world.coast.tick(self,dt)
 world.coast.airports.tick(self)
 combat.tick(dt)
 garage.tick()
 tracks.tick(self,dt)
 events.tick(dt)
 traffic.tick(self,dt)
 world.buildings.routines(self,dt)
 world.update_water(p,clock)
 optics.contact(self)
 if ride!=2:
  var boat=fleet[2]
  var q=location(boat)
  var bow=Vector2.UP.rotated(-boat.rotation.y)
  boat.position.y=world.wave(q,clock)
  boat.rotation.x=(world.wave(q+bow,clock)-world.wave(q-bow,clock))*.5
  boat.rotation.z=(world.wave(q+bow.orthogonal(),clock)-world.wave(q-bow.orthogonal(),clock))*.5
 world.sea.material_override.set_shader_parameter("wake",Vector4(p.x,p.y,yaw,clampf(abs(speed)/14,0,1) if ride==2 else 0))
 if surf_sample.distance_squared_to(p)>1.:
  surf_sample=p
  coast_distance=68.
  for i in 8:
   for radius in [8.,21.,39.,59.]:
    if radius<coast_distance and world.floor_at(p+Vector2.from_angle(PI*i/4)*radius)<0:coast_distance=radius
 rumble.volume_db=-3.-minf(65.,coast_distance*.74+altitude)
