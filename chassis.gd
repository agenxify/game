extends RefCounted

# Single-track tire model. Positive rack and yaw rate turn toward the right.
var yaw_rate=0.
var lateral=0.
var pitch=0.
var roll=0.
var rack=0.
var rear_load=.5
var slide=0.
var assist=.81

func reset():
 yaw_rate=0.
 lateral=0.
 pitch=0.
 roll=0.
 rack=0.
 slide=0.
 rear_load=.5

func step(dt,v,accel,input,handbrake,grip,tune,group):
 var heavy=group>=8
 var wheelbase=5.3 if group==8 else (3.6 if heavy else 2.76)
 var cg=.74 if group in [4,5,8,9] else (.39 if group in [3,7] else .51)
 var front=wheelbase*(.53 if group in [3,7] else .46)
 var rear=wheelbase-front
 var mag=absf(v)
 var rate=smoothstep(.6,5.,mag)
 var angle=atan2(lateral,mag+1.)
 # Steer into the slide, keeping deliberate opposite lock available.
 var help=clampf(angle*assist,-.66,.66)*smoothstep(3.,12.,v)
 if handbrake:help*=.13
 var target=clampf(input*.59*tune/1.64/(1.+mag*.062)+help,-.65,.65)
 rack=move_toward(rack,target,dt*(1.9 if heavy else 3.45))
 var bias=front/wheelbase
 rear_load=lerpf(rear_load,clampf(bias+accel*cg/(wheelbase*9.81),.21,.78),1.-exp(-dt*8.))
 var transfer=clampf(absf(roll)*cg*1.72,0.,.22)
 var mu=grip*(.96+tune*.148)*(1.-transfer)
 var tail=clampf(1.-.23*maxf(accel,0.)/12.-.19*(1.-grip),.63,1.)
 if handbrake:tail=.14
 var side_force=0.
 var delta=0.
 var steps=clampi(ceili(dt*180.),1,12)
 var h=dt/steps
 for j in steps:
  var af=rack*signf(v)-atan2(lateral+front*yaw_rate,maxf(mag,3.))
  var ar=-atan2(lateral-rear*yaw_rate,maxf(mag,3.))
  var ff=9.81*mu*(1.-rear_load)*tanh(af*8.6)
  var fr=9.81*mu*rear_load*tail*tanh(ar*10.2)
  side_force=ff+fr
  var moment=(ff*front-fr*rear)/(.235*wheelbase*wheelbase)
  # Aligning torque returns as the rear tires start rolling again.
  if not handbrake:
   moment+=help*3.62*grip
  yaw_rate=clampf(yaw_rate+(moment-yaw_rate*.62)*h,-2.15,2.15)
  yaw_rate=lerpf(v*tan(rack)/wheelbase,yaw_rate,rate)
  lateral=clampf(lateral+(side_force-yaw_rate*v)*h,-mag*.98,mag*.98)
  lateral*=exp(-h*(.48+9.*(1.-rate)))
  delta+=yaw_rate*h
  slide=rate*absf(ar)
 pitch=lerpf(pitch,clampf(accel*cg*.009,-.069,.049),1.-exp(-dt*7.))
 roll=lerpf(roll,clampf(side_force*cg*.012,-.12,.12),1.-exp(-dt*6.))
 return delta
