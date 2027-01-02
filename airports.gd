extends RefCounted
const Parts=preload("res://geometry.gd")
const RUNWAY=Vector2(-154,731)
const ENTRY=Vector2(226,0)
const COUNTER=Vector2(192,0)
const SECURITY=Vector2(161,0)
const GATE=Vector2(122,0)
const DEALER=Vector2(192,49)
var world
var coast:
 get:return world.coast
var flight_from=-1
var stage=0
var fleet=[]
var travelers=[]
var crew=[]
var departure_time=-1.
var transit
var from
var destination
var boarding=0

func init(c):
 world=c.world
 for i in 2:build(c.AIRFIELDS[i],i)

func build(a,number):
 var b=Parts.new()
 var origin=Vector3(a.x,7.05,a.y)
 var concrete="aebbc0"
 var white="e6e5de"
 var iron="293d50"
 var accent="25c8c2" if number==0 else "ef803f"
 var glass="34788b"
 var mat=coast.world.buildings.material
 # Asphalt and concrete apron, 1.9 km runway and parallel taxiways.
 b.box(Vector3(-154,0,0),Vector3(68,.09,1900),"313944",Vector3.ZERO,.81)
 b.box(Vector3(55,0,0),Vector3(326,.08,1834),"717e84",Vector3.ZERO,.81)
 b.box(Vector3(234,0,0),Vector3(41,.08,552),"a7aaa6",Vector3.ZERO,.81)
 for k in range(-900,901,50):
  b.box(Vector3(-154,.064,k),Vector3(.92,.022,28),white)
  for side in [-1,1]:
   b.box(Vector3(-154+side*32,.22,k),Vector3(.8,.33,.8),"88ede7",Vector3.ZERO,.15)
  b.box(Vector3(-72,.064,k),Vector3(.22,.021,44),"efb641")
 for s in [-1,1]:
  b.box(Vector3(-154+31*s,.062,0),Vector3(.38,.018,1892),white)
  for j in range(-8,9):
   b.box(Vector3(-154+j*3,.062,s*887),Vector3(1.67,.026,41),white)
  for k in [790,465,248]:
   b.box(Vector3(-114,0,s*k),Vector3(69,.085,33),"454e52")
   b.box(Vector3(-114,.071,s*k),Vector3(74,.018,.33),"ffc34b")
 # Landside hall, continuous clerestory, concourse canopies and repeating trusses.
 b.box(Vector3(166,23,0),Vector3(127,1.03,427),white)
 b.box(Vector3(166,24.1,0),Vector3(58,1.69,411),glass,Vector3.ZERO,.56)
 for side in [-1,1]:
  b.box(Vector3(166,10.95,side*210),Vector3(111,22,1.2),glass,Vector3.ZERO,.46)
  coast.barrier(a,166,side*210,112,2)
  for x in [111,221]:
   b.box(Vector3(x,14.4,side*105),Vector3(1.3,16,209),glass,Vector3.ZERO,.46)
   b.box(Vector3(x,3.25,side*109),Vector3(.75,6.5,201),glass,Vector3.ZERO,.32)
   coast.barrier(a,x,side*109,1.36,201)
 for x in [111,221]:
  b.box(Vector3(x,7.12,0),Vector3(17,.62,422),white)
  b.box(Vector3(x,6.75,0),Vector3(17.32,.16,422),accent,Vector3.ZERO,.17)
 for j in range(-10,11):
  var z=j*20.
  b.box(Vector3(166,21.4,z),Vector3(136,1.52,.66),white)
  for side in [-1,1]:
   var x=166+side*43
   if j:
    b.box(Vector3(x,9.42,z),Vector3(1.21,18.84,1.21),concrete)
    coast.barrier(a,x,z,1.85,1.85)
   for k in [-1,1]:
    b.box(Vector3(x+k*5.7,16.85,z),Vector3(.63,14.52,.78),white,Vector3(0,0,k*.91))
   b.box(Vector3(166+side*55.8,14.7,z),Vector3(1.08,14.3,.54),white)
   b.box(Vector3(166+side*20,20.47,z),Vector3(29,.14,.49),"ffecbe",Vector3.ZERO,.13)
   b.box(Vector3(166+side*34,.096,z),Vector3(.24,.04,20),accent)
 # Central check-in, separate boarding pass control, shopping counters and waiting areas.
 for s in [-1,1]:
  for x in [190,161,122]:
   b.box(Vector3(x,.51,s*9),Vector3(2.34,1.02,12),iron)
   b.box(Vector3(x,1.04,s*9),Vector3(2.74,.12,12.06),accent)
   b.box(Vector3(x,4.74,s*9),Vector3(.44,2.34,12),iron)
   coast.barrier(a,x,s*9,3,12.3)
   for k in 3:
    b.box(Vector3(x,1.42,s*(5+k*4)),Vector3(.23,.59,.93),"316185",Vector3.ZERO,.33)
  for lane in [135,149,183]:
   for row in range(1,10):
    var cz=s*row*19.
    coast.barrier(a,lane,cz,2.2,11.4)
    for j in 9:
     var pos=Vector3(lane,.65,cz+j*1.2-4.8)
     b.box(pos,Vector3(.91,.16,1.09),accent if j%3==0 else iron)
     b.box(pos+Vector3(.45,.39,0),Vector3(.15,.87,1.09),iron,Vector3(0,0,-.15))
     b.box(pos-Vector3.UP*.31,Vector3(.21,.57,.67),concrete)
  for k in 8:
   var pos=Vector3(197.+k%4*2.82,0.,s*(5.1+7*(k/4)))
   b.box(pos+Vector3.UP*.56,Vector3(.077,1.12,.077),iron)
   b.box(pos+Vector3.UP*.04,Vector3(.45,.085,.45),concrete)
   if k%4!=0:b.box(pos+Vector3(-1.41,.98,0),Vector3(2.82,.097,.043),accent)
  for k in 3:
   var dz=s*(37+60*k)
   b.box(Vector3(200,.45,dz),Vector3(4.46,.87,31),concrete)
   coast.barrier(a,200,dz,4.9,31.5)
   b.box(Vector3(200,.89,dz),Vector3(4.16,.14,30.8),iron)
   for j in 13:
    var pos=Vector3(200+sin(j)*1.45,1.16,dz+j*2-12)
    b.box(pos,Vector3(.53,.39,.89),[iron,"b67340","6a4754","306969"][j%4],Vector3(0,j,0))
    b.box(pos+Vector3.UP*.21,Vector3(.076,.058,.91),white,Vector3(0,j,0))
   coast.sign_at("BAGGAGE    /    "+str(k+1),origin+Vector3(201,4,dz),.019,PI*.5)
 for z in [-3.,3.]:
  b.box(Vector3(161,2,z),Vector3(.74,4,.72),white)
 b.box(Vector3(161,4.18,0),Vector3(.77,.62,7),white)
 b.box(Vector3(191,.57,54),Vector3(2.6,1.14,10),iron)
 coast.barrier(a,191,54,3,10)
 b.box(Vector3(160,8.53,-24),Vector3(2.,7.,24),iron)
 for j in 8:
  b.box(Vector3(161.06,6.1+j*.68,-24),Vector3(.13,.14,22),accent if j%3 else white,Vector3.ZERO,.16)
 coast.put(b.finish(mat),origin,3100)
 for side in [-1,1]:
  coast.sign_at("SOLANA    /    "+("WEST INTERNATIONAL" if number==0 else "EAST INTERNATIONAL"),origin+Vector3(222.3,16,side*75),.14,PI*.5)
 coast.sign_at("DEPARTURES",origin+Vector3(229.6,8.4,0),.044,PI*.5)
 coast.sign_at("01    CHECK IN",origin+Vector3(191,4.76,9),.021,PI*.5)
 coast.sign_at("02    SECURITY",origin+Vector3(162,4.76,9),.021,PI*.5)
 coast.sign_at("03    GATE A1",origin+Vector3(123,4.76,9),.021,PI*.5)
 coast.sign_at("PASSENGERS",origin+Vector3(191,4.76,-9),.018,PI*.5)
 coast.sign_at("BOARDING PASS",origin+Vector3(162,4.76,-9),.017,PI*.5)
 coast.sign_at("SOLANA AIR",origin+Vector3(123,4.76,-9),.018,PI*.5)
 coast.sign_at("AERO SALES",origin+Vector3(191,4.7,52),.024,PI*.5)
 for j in range(-5,6):
  if j==0:continue
  var z=j*34
  var jetway=Parts.new()
  jetway.box(Vector3(0,5.6,0),Vector3(32,3.46,4.4),white)
  jetway.box(Vector3(0,5.6,0),Vector3(30,1.61,4.45),glass,Vector3.ZERO,.46)
  jetway.box(Vector3(-12,2.21,0),Vector3(.7,4.41,.7),iron)
  coast.put(jetway.finish(mat),origin+Vector3(97,0,z),1250)
  coast.sign_at("A"+str(abs(j)+1+(5 if j<0 else 0)),origin+Vector3(114,5.1,z),.04,PI*.5)
 # Hangars opening onto the apron.
 b=Parts.new()
 for side in [-1,1]:
  for j in 4:
   var z=side*(480+j*115)
   b.box(Vector3(105,26,z),Vector3(130,1.6,91),white)
   b.box(Vector3(169,13,z),Vector3(1.5,26,90),concrete)
   b.box(Vector3(40,23,z),Vector3(1.1,5,90),accent)
   coast.barrier(a,169,z,2,90)
   for k in [-1,1]:
    b.box(Vector3(105,13,z+k*44),Vector3(130,26,1),concrete)
    coast.barrier(a,105,z+k*44,130,1.8)
   for k in 11:
    b.box(Vector3(106,27,z-40+k*8),Vector3(130,.81,.86),iron)
   coast.sign_at("H   %02d"%(j+1+(4 if side>0 else 0)),origin+Vector3(39,23,z),.062,-PI*.5)
 b.box(Vector3(180,41,-336),Vector3(18,82,18),white)
 b.box(Vector3(180,83,-336),Vector3(36,13,36),glass,Vector3.ZERO,.46)
 for j in 3:b.box(Vector3(180,77+j*6.5,-336),Vector3(38,1.18,38),white)
 b.box(Vector3(180,96,-336),Vector3(.6,19,.6),iron)
 b.box(Vector3(180,105.6,-336),Vector3(1.23,1,1.23),"ff403c",Vector3.ZERO,.13)
 coast.barrier(a,180,-336,19,19)
 coast.put(b.finish(mat),origin,2700)
 for j in 7:
  var lamp=OmniLight3D.new()
  coast.world.harbor.add_child(lamp)
  lamp.position=origin+Vector3(126+j*16,6.14,0)
  lamp.light_color=Color("ffebc9")
  lamp.omni_range=23.
  lamp.light_energy=9.
  lamp.omni_attenuation=1.25
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=168.
  lamp.distance_fade_length=38.

func populate(game):
 # Reuse static meshes and materials between gates.
 var prototype=Node3D.new()
 game.factory.motors.airplane(prototype,2,game.factory)
 for a in coast.AIRFIELDS:
  for i in 24:
   var jet=prototype.duplicate()
   var q=a+Vector2(62 if i<12 else -11,(i%12-5.5)*56.)
   jet.position=Vector3(q.x,7.21,q.y)
   jet.rotation.y=-PI/2 if i<12 else PI/2
   jet.scale=Vector3.ONE*(2.52+.24*(i%3))
   for child in jet.get_children():child.visibility_range_end=1150
   coast.world.harbor.add_child(jet)
   fleet.append(jet)
   coast.barrier(q,0,0,28,5.5)
  for i in 35:
   var staff=i<3
   var pos=Vector2([188,159,120][i],4.1) if staff else Vector2([141,156,174,187][i%4],(-1 if i%2 else 1)*(19+i*3))
   var actor=world.citizens.person(world.harbor,world.placement(a+pos),"airline" if staff else "street")
   actor.rotation.y=PI*.5
   for mesh in actor.find_children("*","MeshInstance3D",true,false):mesh.visibility_range_end=76
   if staff:crew.append(actor)
   else:travelers.append([actor,a+pos,i])
 transit=prototype
 coast.world.harbor.add_child(transit)
 transit.scale=Vector3.ONE*2.65
 transit.visible=false

func inside(p):
 for a in coast.AIRFIELDS:
  var q=p-a
  if q.x>111 and q.x<221 and abs(q.y)<210:return true
  if q.x>40 and q.x<169 and abs(q.y)>435 and abs(q.y)<871 and fposmod(abs(q.y)-435,115)<90:return true
 return false

func action(g,use):
 for i in 2:
  var a=coast.AIRFIELDS[i]
  var q=g.p-a
  if q.length_squared()>120000:continue
  if q.distance_to(DEALER)<9:
   if use:g.garage.open("Aero Sales",i)
   return "E    Aero Sales"
  var step=stage if flight_from==i else 0
  var here=[COUNTER,SECURITY,GATE][step]
  var target=coast.AIRFIELDS[1-i]
  var name=["East","West"][i]
  if q.distance_to(here)<7:
   if use:
    if step==2:
     flight_from=-1
     stage=0
     g.waypoint=null
     boarding=1-i
     departure_time=0.
     from=a+RUNWAY
     destination=target+RUNWAY
     g.playing=false
     g.combat.update_ui()
     g.mini.hide()
     g.fx.hide()
     g.prompt.text=""
     g.held.hide()
     if is_instance_valid(g.combat.hand):g.combat.hand.hide()
     g.say("Solana Air    /    "+name+" International",7.)
     transit.visible=true
     fly(g,0.)
    else:
     flight_from=i
     stage=step+1
     g.waypoint=a+[SECURITY,GATE][step]
     g.say(["Boarding pass issued    •    Continue to security","Cleared    •    Gate A1 ahead"][step])
   return "E    "+["Check in for "+name+" International","Scan boarding pass","Board flight to "+name][step]
  if q.x>106 and q.x<265 and abs(q.y)<213:
   return ["Check-in","Security","Gate A1"][step]+"    •    %d m"%roundi(q.distance_to(here))
 return ""

func fly(g,dt):
 departure_time+=dt
 var amount=clampf(departure_time/9.,0.,1.)
 var a=smoothstep(0.,1.,amount)
 var route=from.lerp(destination,a)+Vector2.UP*410*sin(a*TAU)
 var f=(destination-from+Vector2.UP*410*TAU*cos(a*TAU)).normalized()
 var alt=8.+625*sin(a*PI)
 transit.position=Vector3(route.x,alt,route.y)
 transit.rotation=Vector3(.21*cos(PI*a),atan2(-f.x,-f.y),.24*sin(TAU*a))
 g.cam.position=transit.position+Vector3(-f.x*61+f.y*38,24,-f.y*61-f.x*38)
 g.cam.look_at(transit.position)
 if amount>=1:
  g.climate.hour=fposmod(g.climate.hour+.45,24.)
  transit.visible=false
  departure_time=-1.
  g.yaw=-PI*.5
  g.land_at(coast.AIRFIELDS[boarding]+ENTRY)
  g.begin()
  g.say("Arrived    /    "+["West","East"][boarding]+" International")

func tick(g):
 for data in travelers:
  var actor=data[0]
  var pos=data[1]
  if g.p.distance_squared_to(pos)>36000:continue
  var phase=g.clock*.22+data[2]
  actor.position=coast.world.placement(pos+Vector2(0,sin(phase)*6.))
  actor.rotation.y=0 if cos(phase)>0 else PI
  for j in 2:
   var limb=actor.get_child(j+1)
   limb.rotation.x=sin(g.clock*6.+PI*j)*.29
   limb.position.z=-.93*sin(limb.rotation.x)
 for n in crew:
  var d=g.p-g.location(n)
  if d.length()<12:n.rotation.y=atan2(d.x,d.y)
