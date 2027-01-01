extends Node
var game
var actor
var beat=-1
var timer=0.
var duration=0.
var words=[]
var joints={}

func bind():
 actor=game.world.crew
 words=game.world.data.exchanges[actor.get_meta("story")].duplicate()
 words[0]=actor.get_meta("title")
 beat=-1
 joints.clear()
 for key in ["Head","Torso","Eye0","Eye1","Arm0","Arm1","Elbow0","Elbow1","Iris0","Iris1"]:
  joints[key]=actor.find_child(key,true,false)

func speak():
 beat+=1
 if beat>=words.size() or beat==0:beat=1
 var line=words[beat]
 duration=.94 if line.ends_with("—") else 1.8+line.length()*.037
 timer=duration
 game.say((words[0] if beat%2 else "You")+"    /    "+line,duration-.12)

func tick(dt):
 if actor.get_meta("down",false):
  beat=-1
  return
 var t=game.clock
 var diff=game.p-game.location(actor)
 var d=diff.length()
 if d>5 or game.ride>=0:beat=-1
 var gesture=0.
 if beat>0:
  timer-=dt
  if timer<=0:
   if beat==5:beat=-1
   else:speak()
  gesture=smoothstep(0,.44,duration-timer)*smoothstep(0,.46,timer)
 if d<80:
  var look=atan2(diff.x,diff.y) if d<8 else 1.3
  actor.rotation.y=lerp_angle(actor.rotation.y,look,1-exp(-3*dt))
  var torso=joints.Torso
  torso.position.x=.031*sin(t*1.32)
  torso.position.y=.93+.006*sin(t*3.1)
  torso.rotation.z=-.045*sin(t*1.32)
  joints.Head.rotation.y=clampf(angle_difference(actor.rotation.y,look),-.54,.54)+(-0.56*gesture if beat==3 else .04*sin(t*2))
  joints.Head.rotation.x=.046*sin(t*3.4)+(-.12 if beat==5 else .07)*gesture
  for j in 2:
   joints["Eye%d"%j].scale.y=1-.96*(1-smoothstep(0,.062,abs(fmod(t,3.48)-1.6)))
   joints["Iris%d"%j].position.x=.008*sin(joints.Head.rotation.y*3.)
   var g=gesture if beat==5 or (beat==1 and j==1) or (beat==3 and j==0) else 0.
   var arm=joints["Arm%d"%j]
   arm.rotation.z=(2*j-1)*(.145+g*(.8 if beat==3 else .33))
   arm.rotation.x=-.09-.048*sin(t*2+j)-g*.71
   joints["Elbow%d"%j].rotation.x=-.225-g*(1.51 if beat==5 else .84)
