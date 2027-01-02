extends RefCounted
const B=preload("res://geometry.gd")
var active
var storey=0
var deck
var elevation=0.
var walls=[]
var host
var game
var marker
var selected=0
var lift_lot
var shop_lot
var service_point
var product

func init(g):
 game=g
 marker=Label.new()
 game.label(marker,Vector2(394,181),24)
 marker.size=Vector2(492,332)
 marker.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 marker.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 var panel=StyleBoxFlat.new()
 panel.bg_color=Color("0c1c2cf5")
 panel.set_corner_radius_all(12)
 panel.border_width_top=3
 panel.border_color=Color("76ddc7")
 marker.add_theme_stylebox_override("normal",panel)
 marker.hide()
 host=game.world.citizens.person(game.world.harbor,Vector3.ZERO,"vendor")
 host.hide()
 product=Node3D.new()
 game.world.harbor.add_child(product)

func nearby(q):
 var town=game.world.buildings
 for lot in town.grid.get(Vector2i((q/40).floor()),[]):
  var v=town.local(lot,q).abs()-lot.half
  if maxf(v.x,v.y)<0:return lot
 return null

func tick():
 var town=game.world.buildings
 if storey>0:
  shop_lot=null
  host.hide()
  product.hide()
  return
 var lot=nearby(game.p)
 if lot==null or not (lot.retail or lot.number<2):
  shop_lot=null
  host.hide()
  product.hide()
  return
 if lot!=shop_lot:
  shop_lot=lot
  service_point=lot.q+Vector2(-lot.half.x*.52,-1.48).rotated(-lot.angle)
  host.position=game.world.placement(service_point)
  host.rotation.y=lot.angle
  host.reset_physics_interpolation()
  host.show()
  product.transform=lot.node.transform
  product.reset_physics_interpolation()
  product.show()
  for n in product.get_children():n.queue_free()
  var x=-lot.half.x*.52
  var sign=B.new()
  var text="ICED COFFEE     $15" if lot.type==4 else "FRUIT BASKET     $35"
  if lot.number<2:text=lot.title
  sign.box(Vector3(x,3.32,-1.79),Vector3(5.21,.92,.18),"143542",Vector3.ZERO,.9)
  sign.box(Vector3(x,2.88,-1.79),Vector3(5.28,.048,.22),"5fdece",Vector3.ZERO,.16)
  for s in [-1,1]:
   sign.box(Vector3(x+s*2.13,4.32,-1.8),Vector3(.039,1.34,.039),"263039")
  town.arch.lettering(product,text,Vector3(x,3.31,-1.68),.0063,33)
  game.factory.mount(product,sign.finish(town.material))
  if lot.number==0:
   var ride=game.factory.mount(product,game.factory.car_body(72))
   ride.position=Vector3(lot.half.x*.53,.09,4.8)
   ride.rotation.y=1.
   game.factory.detail_wheels(ride,72,game.traffic.tire)
  elif lot.number==1:
   var b=B.new()
   for i in 4:
    var center=Vector3(lot.half.x-.38,1.17+i*.54,0)
    b.box(center,Vector3(.15,.17,1.58),"202833")
    b.box(center+Vector3(0,-.15,.17),Vector3(.13,.33,.21),"6c4636",Vector3(.31,0,0))
    b.box(center+Vector3(0,.12,.17),Vector3(.14,.13,.45),"455052")
   game.factory.mount(product,b.finish(town.material))
  elif lot.type==4:
   for i in 6:
    var at=Vector3(x-2.24+i*.29,1.158,.21)
    cup_part(at,.083,.108,.31,"f3e0b6")
    cup_part(at+Vector3.UP*.087,.1,.105,.112,"166a64")
    cup_part(at+Vector3.UP*.31,.113,.111,.039,"322822")
    cup_part(at+Vector3.UP*.345,.014,.014,.115,"f7dca9")
  else:
   var crate=B.new()
   for s in [-1,1]:
    crate.box(Vector3(x-1.42+s*.68,1.21,0),Vector3(.054,.117,.79),"924f27")
    crate.box(Vector3(x-1.42,1.21,s*.39),Vector3(1.36,.117,.041),"ae6b3d")
   game.factory.mount(product,crate.finish(town.material))
   var produce=SphereMesh.new()
   produce.radial_segments=10
   produce.rings=5
   produce.material=StandardMaterial3D.new()
   produce.material.albedo_color=Color("ff842d")
   for i in 28:
    var item=game.factory.mount(product,produce)
    item.position=Vector3(-lot.half.x*.52-1.96+.18*(i%7),1.253+.018*sin(i),-.28+.18*(i/7))
    item.scale=Vector3(.19,.096,.19)
 var diff=game.p-service_point
 host.rotation.y=lerp_angle(host.rotation.y,atan2(diff.x,diff.y),.18)
 host.find_child("Head",true,false).rotation.y=.125*sin(game.clock*2.1)
 host.find_child("Arm1",true,false).rotation.x=-.48-.25*sin(game.clock*3.1)
 host.find_child("Elbow1",true,false).rotation.x=-.68+sin(game.clock*2.6)*.16

func cup_part(bottom,r1,r2,height,tint):
 var piece=CylinderMesh.new()
 piece.radial_segments=18
 piece.bottom_radius=r1
 piece.top_radius=r2
 piece.height=height
 piece.material=StandardMaterial3D.new()
 piece.material.albedo_color=Color(tint)
 game.factory.mount(product,piece).position=bottom+Vector3.UP*height*.5

func action(use):
 var lot=active if storey>0 else nearby(game.p)
 if lot==null:return ""
 var q=game.world.buildings.local(lot,game.p)
 var at_lift=Vector2(-lot.levels[storey-1][1].x+1.4,0)+lot.levels[storey-1][0] if storey else Vector2(0,-lot.half.y+1.55)
 if q.distance_to(at_lift)<2.7:
  if use:
   selected=1 if not storey else 0
   lift_lot=lot
   game.playing=false
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
   marker.move_to_front()
   show_lift()
  return "E    Lift    /    "+lot.title
 if storey:
  var bounds=lot.levels[storey-1]
  var diff=q-bounds[0]
  if abs(diff.y)<2.1:return "Level %02d    •    Lift at the end of the hall"%storey
  var count=2 if lot.house else 5
  var number=clampi(floori((diff.x/bounds[1].x+1.)*.5*count),0,count-1)+1+(count if diff.y>0 else 0)
  return "Room %d%02d"%[storey,number]
 if lot==shop_lot and game.p.distance_to(service_point)<3.8:
  if lot.number<2:
   var shop=["Mirage Motors","Pacific Arms"][lot.number]
   if use:game.garage.open(shop)
   return "E    Browse "+shop+" with the clerk"
  var cafe=lot.type==4
  var cost=15 if cafe else 35
  if use:
   if game.garage.cash<cost:game.say("Insufficient cash")
   else:
    game.garage.cash-=cost
    game.combat.life=minf(100.,game.combat.life+(25 if cafe else 50))
    game.garage.save()
    game.say("Freshly roasted. Enjoy the view." if cafe else "Packed fresh this morning.")
  return "E    "+("Iced coffee   $15    +25 HP" if cafe else "Fruit basket   $35    +50 HP")
 return ""

func show_lift():
 var level="Lobby" if selected==0 else "Level %02d   /   %02d"%[selected,lift_lot.floors]
 var rooms=4 if lift_lot.house else 10
 marker.text="%s\n\n‹      %s      ›\n%s\n\n↑ ↓   Choose    •    Enter   Ride\nHome   Lobby    •    Esc   Cancel"%[lift_lot.title,level,"Street" if not selected else "Rooms %d01 – %d%02d"%[selected,selected,rooms]]
 marker.show()

func handle(code):
 match code:
  KEY_UP,KEY_RIGHT,KEY_W:selected=posmod(selected+1,lift_lot.floors+1)
  KEY_DOWN,KEY_LEFT,KEY_S:selected=posmod(selected-1,lift_lot.floors+1)
  KEY_HOME:selected=0
  KEY_END:selected=lift_lot.floors
  KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_ESCAPE:
   marker.hide()
   if code!=KEY_ESCAPE:ride(lift_lot,selected)
   game.begin()
   return
 show_lift()

func clear():
 if deck:
  deck.hide()
  deck.queue_free()
  deck=null
  active.upper.show()
 active=null
 storey=0
 elevation=0.
 walls.clear()

func ride(lot,level):
 clear()
 var q=Vector2(0,-lot.half.y+1.67)
 game.yaw=lot.angle+PI
 if level:
  storey=level
  active=lot
  lot.upper.hide()
  var area=lot.levels[level-1]
  var r=area[1]
  elevation=lot.node.position.y+5.5+3.65*(level-1)
  deck=Node3D.new()
  lot.node.add_child(deck)
  deck.position=Vector3(area[0].x,elevation-lot.node.position.y,area[0].y)
  q=area[0]+Vector2(-r.x+1.5,0)
  game.yaw=lot.angle-PI*.5
  furnish_floor(lot,r)
 game.pitch=0
 game.look=Vector2.ZERO
 game.events.beat=-1
 game.land_at(lot.q+q.rotated(-lot.angle))
 game.world.buildings.indoor=true
 game.say(lot.title+"    •    "+("Lobby" if level==0 else "Level %d"%level))

func allowed(q):
 var area=active.levels[storey-1]
 var v=game.world.buildings.local(active,q)-area[0]
 if abs(v.x)>area[1].x-.42 or abs(v.y)>area[1].y-.4:return false
 for rect in walls:
  if rect.has_point(v):return false
 return true

func solid(b,p,size,c):
 b.box(p,size,c,Vector3.ZERO,.9 if c=="efe4cb" else 1.)
 walls.append(Rect2(p.x-size.x*.5-.21,p.z-size.z*.5-.21,size.x+.42,size.z+.42))

func light(p,energy):
 var l=OmniLight3D.new()
 deck.add_child(l)
 l.position=p
 l.light_energy=energy
 l.omni_range=8.
 l.light_color=Color("ffdfb6")
 l.omni_attenuation=1.35

func text(value,at,angle):
 var l=game.world.buildings.arch.lettering(deck,value,at,.006,50.)
 l.rotation.y=angle

func furnish_floor(lot,r):
 var b=B.new()
 var x=r.x
 var z=r.y
 var n=2 if lot.house else 5
 var width=2.*x/n
 var trim="ac814d"
 var cream="efe4cb"
 var accent=["1c6072","ae5b42","347c71","525f85"][(lot.number+storey)%4]
 b.box(Vector3(0,-.16,0),Vector3(x*2,.32,z*2),"bc966e")
 b.box(Vector3(0,3.38,0),Vector3(x*2,.27,z*2),cream,Vector3.ZERO,.9)
 b.box(Vector3(0,.01,0),Vector3(x*2,.02,2.55),accent,Vector3.ZERO,.9)
 for s in [-1,1]:
  b.box(Vector3(s*x,1.68,0),Vector3(.28,3.46,z*2),cream,Vector3.ZERO,.9)
  b.box(Vector3(0,.53,s*z),Vector3(2*x,1.06,.26),cream,Vector3.ZERO,.9)
  b.box(Vector3(0,3.02,s*z),Vector3(2*x,.7,.26),cream,Vector3.ZERO,.9)
  b.box(Vector3(0,.024,s*1.16),Vector3(x*2,.012,.054),trim)
  for j in n:
   var cx=-x+(j+.5)*width
   var id=1+j+(n if s>0 else 0)
   if j>0:solid(b,Vector3(cx-width*.5,1.64,s*(z+1.7)*.5),Vector3(.16,3.34,z-1.7),cream)
   for k in [-1,1]:
    solid(b,Vector3(cx+k*(width+1.64)*.25,1.6,s*1.76),Vector3((width-1.64)*.5,3.34,.16),cream)
    b.box(Vector3(cx+k*.84,1.29,s*1.76),Vector3(.12,2.58,.29),trim)
    b.box(Vector3(cx+k*width*.32,1.9,s*z),Vector3(.093,1.96,.29),"344b58")
    b.box(Vector3(cx+k*width*.425,1.88,s*(z-.21)),Vector3(width*.14,2.52,.28),accent)
   b.box(Vector3(cx,2.98,s*1.76),Vector3(1.69,.86,.23),accent)
   text("%d%02d"%[storey,id],Vector3(cx,2.85,s*1.62),PI if s>0 else 0.)
   var mode=(j+storey+lot.number+id/2)%3
   var far_z=(z-1.7)*s
   var offset=cx-width*.19
   b.box(Vector3(cx,.024,s*(z+2)*.5),Vector3(width*.77,.03,z*.49),accent,Vector3.ZERO,.9)
   if mode==0 or lot.office:
    solid(b,Vector3(cx,.81,far_z),Vector3(2.54,.12,1.04),"85583b")
    for side in [-1,1]:
     b.box(Vector3(cx+side*1.16,.39,far_z),Vector3(.086,.78,.72),"43362d")
    b.box(Vector3(cx,1.31,far_z),Vector3(1.16,.77,.084),"182c38")
    b.box(Vector3(cx,1.33,far_z-s*.055),Vector3(1.09,.63,.038),"448399",Vector3.ZERO,.31)
    b.box(Vector3(cx,.91,far_z-s*.34),Vector3(.74,.044,.21),"324250")
   elif mode==1:
    solid(b,Vector3(offset,.35,far_z),Vector3(1.92,.64,2.55),"654533")
    b.box(Vector3(offset,.72,far_z),Vector3(1.93,.33,2.52),cream)
    b.box(Vector3(offset,.91,far_z-s*.69),Vector3(1.96,.08,1.09),accent)
    for k in [-1,1]:b.box(Vector3(offset+k*.46,.96,far_z+.77*s),Vector3(.8,.26,.5),"fff8ee")
   else:
    solid(b,Vector3(cx,.4,far_z),Vector3(width*.64,.68,1.04),accent)
    b.box(Vector3(cx,.93,far_z+.42*s),Vector3(width*.64,.79,.29),accent)
    solid(b,Vector3(cx,.375,far_z-1.66*s),Vector3(1.74,.09,.82),trim)
   b.box(Vector3(cx,3.17,s*4.),Vector3(.89,.09,.89),"fff0cd",Vector3.ZERO,.16)
   # Picture rails, art, sills and a reading light for each bay.
   var dx=width*.5-.14
   var art=Vector3(cx+dx,1.95,s*(z+2.)*.5)
   b.box(art,Vector3(.08,1.42,1.65),trim)
   b.box(art-Vector3.RIGHT*.056,Vector3(.045,1.3,1.53),accent)
   for k in range(5):
    b.box(art+Vector3(-.086,.32*sin(k+id),k*.24-.47),Vector3(.031,.35,.16),"dbbe96",Vector3(.46,0,0))
   for k in [-1,1]:
    b.box(Vector3(cx+k*dx,.11,s*(z+1.7)*.5),Vector3(.088,.22,z-1.7),trim)
   b.box(Vector3(cx,1.05,s*(z-.16)),Vector3(width-.35,.07,.37),trim)
   var l=Vector3(cx+dx-.32,0,s*(z-.68))
   b.box(l+Vector3.UP*.79,Vector3(.048,1.58,.048),trim)
   b.box(l+Vector3.UP*1.54,Vector3(.45,.51,.45),"ffe7c7",Vector3(0,PI*.25,0),.18)
   light(Vector3(cx,2.42,s*z*.55),1.76)
 for k in range(-2,3):
  b.box(Vector3(x*k*.38,3.17,0),Vector3(.96,.12,.32),"ffdfac",Vector3.ZERO,.16)
  light(Vector3(x*k*.38,2.87,0),1.61)
 for s in [-1,1]:b.box(Vector3(-x+.18,1.42,s*.65),Vector3(.11,2.84,1.26),"526976")
 text("LIFT",Vector3(-x+.25,3.,0),PI/2)
 game.world.buildings.arch.stamp(deck,b.finish(game.world.buildings.material),Vector3.ZERO)
