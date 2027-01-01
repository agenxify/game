extends Control
var game
var slot=0
var pick=0
var mode="garage"
var choices=[]
var airfield=0
var cash=185000
var owned=[0]
var planes=[0,1]
var arsenal=[]
var parked=[]
var paid={}
var notice=""
var contract=-1
var fares=[Vector2(-1300,-303),Vector2(1378,-532),Vector2(-720,-2450),Vector2(-480,-360),Vector2(1200,-1560)]
var names=["West terminal","East terminal","Sierra Alta","Meridian","Casino Row"]
var reward=0
var studio=SubViewport.new()
var display_car
var studio_camera=Camera3D.new()
var sample_id=-1

func showroom():
 studio.size=Vector2i(536,358)
 studio.own_world_3d=true
 studio.transparent_bg=true
 studio.msaa_3d=Viewport.MSAA_4X
 studio.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(studio)
 studio.add_child(studio_camera)
 studio_camera.fov=32
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("d2ebfc")
 env.ambient_light_energy=.75
 studio_camera.environment=env
 for i in 2:
  var light=DirectionalLight3D.new()
  studio.add_child(light)
  light.rotation_degrees=Vector3(-43,55+i*174,0)
  light.light_color=Color("ffdfbc" if i==0 else "a4f8ff")
  light.light_energy=1.32

func _process(dt):
 if not visible or slot!=0 or mode=="Pacific Arms" or choices.is_empty():
  studio.render_target_update_mode=SubViewport.UPDATE_DISABLED
  return
 studio.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 var id=choices[pick]
 if id!=sample_id:
  sample_id=id
  if display_car:display_car.queue_free()
  display_car=game.factory.mount(studio,game.factory.car_body(id))
  display_car.rotation.y=-.8
  var long=id>=120
  game.factory.detail_wheels(display_car,id,game.traffic.tire)
  studio_camera.position=Vector3(0,3.22,-(12. if long else 7.35))
  studio_camera.look_at(Vector3(0,1.45 if long else .76,0))
 display_car.rotation.y+=dt*.29

func job():
 if contract>=0:
  contract=-1
  game.waypoint=null
  game.say("Job cancelled")
  return
 if game.ride not in [0,1]:
  game.say("Get into a car or onto a bike first")
  return
 contract=randi_range(0,fares.size()-1)
 while fares[contract].distance_to(game.p)<760:contract=(contract+1)%fares.size()
 game.waypoint=fares[contract]
 reward=roundi(game.p.distance_to(game.waypoint)*23.)
 game.say("Deliver to %s   /   $%d   /   Stop at the marker"%[names[contract],reward],5.)

func tick():
 if contract<0:return
 game.waypoint=fares[contract]
 if game.ride in [0,1] and game.p.distance_to(game.waypoint)<21 and abs(game.speed)<2:
  cash+=reward
  game.say("Delivery complete    +$%d"%reward)
  contract=-1
  game.waypoint=null
  save()

const SAVE="user://solana.json"

func start():
 showroom()
 if FileAccess.file_exists(SAVE):
  var record=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
  if record is Dictionary:
   cash=int(record.cash)
   for key in ["owned","planes","arsenal"]:
    set(key,record[key].map(func(i):return int(i)))
   paid=record.paid
 for row in game.world.coast.parked:
  var n=game.factory.mount(game.world.harbor,game.factory.car_body(row[2]))
  n.position=game.world.placement(row[0])
  n.rotation.y=row[1]
  n.visibility_range_end=185
  game.factory.detail_wheels(n,row[2],game.traffic.tire)
  parked.append([n,row[2]])

func save():
 var file=FileAccess.open(SAVE,FileAccess.WRITE)
 if file:file.store_string(JSON.stringify({"cash":cash,"owned":owned,"planes":planes,"arsenal":arsenal,"paid":paid}))

func change(k):
 slot=posmod(k,4)
 choices=[owned,range(50),range(10),planes][slot]
 pick=maxi(0,choices.find(game.factory.selected[slot]))
 queue_redraw()

func open(shop,index=0):
 mode=shop
 notice=""
 slot=0
 pick=0
 match mode:
  "garage":change(index)
  "Mirage Motors":choices=range(121)
  "Private sale":choices=[index]
  "Aero Sales":
   choices=[2,3]
   slot=3
   airfield=index
  "Pacific Arms":choices=range(game.combat.weapons.size())
 game.pause_for(self)
 queue_redraw()

func price(id):
 if slot==3:return [0,0,79000,360000][id]
 if mode=="Pacific Arms":return game.combat.weapons[id].cost
 return roundi(game.factory.motors.cars[id][2]*(.65 if mode=="Private sale" else 1.))

func handle(code):
 var id=choices[pick]
 var weapons=mode=="Pacific Arms"
 var pool=arsenal if weapons else (planes if slot==3 else owned)
 notice=""
 match code:
  KEY_ESCAPE,KEY_G:game.begin()
  KEY_UP,KEY_W:
   if mode=="garage":change(slot-1)
  KEY_DOWN,KEY_S,KEY_TAB:
   if mode=="garage":change(slot+1)
  KEY_LEFT,KEY_A:pick=posmod(pick-1,choices.size())
  KEY_RIGHT,KEY_D:pick=posmod(pick+1,choices.size())
  KEY_PAGEUP:pick=posmod(pick-10,choices.size())
  KEY_PAGEDOWN:pick=posmod(pick+10,choices.size())
  KEY_X:
   if mode=="Mirage Motors" and id in owned and id!=0:
    cash+=int(paid.get(str(id),0)*.74)
    owned.erase(id)
    paid.erase(str(id))
    if game.factory.selected[0]==id:game.replace(0,0,game.offsets[0],0.)
    save()
    notice="Sold"
  KEY_ENTER:
   if mode!="garage" and id not in pool:
    if cash<price(id):
     notice="Insufficient funds"
     queue_redraw()
     return
    cash-=price(id)
    pool.append(id)
    if slot==0 and not weapons:paid[str(id)]=price(id)
    save()
   if weapons:game.combat.equip(id)
   elif slot==3 and id>=2:
    if mode=="garage":airfield=0 if game.p.x<500 else 1
    game.land_at(game.world.coast.AIRFIELDS[airfield]+Vector2(0,218))
    game.replace(3,id,game.p,0.)
    game.board(3)
   else:game.deploy(slot,id)
   game.begin()
 queue_redraw()

func neighbor():
 for row in game.world.buildings.residents:
  if row[0].type in [0,1,6] and not row[1].get_meta("down",false) and game.location(row[1]).distance_to(game.p)<3.6:
   return 1+row[0].number%119
 return -1

func interact(use):
 var w=game.world
 var q=game.p
 for i in 2:
  if q.distance_to(w.buildings.front_door(w.buildings.lots[i],-1.))<2.15:
   var shop=["Mirage Motors","Pacific Arms"][i]
   if use:open(shop)
   return "E    "+shop
  var a=w.coast.AIRFIELDS[i]
  if q.distance_to(a+Vector2(82,46))<9:
   if use:
    game.land_at(w.coast.AIRFIELDS[1-i]+Vector2(82,55))
    game.climate.hour=fposmod(game.climate.hour+.45,24.)
    game.say("Arrived at "+["East Field","West Field"][i])
   return "E    Board flight to "+["East Field","West Field"][i]
  if q.distance_to(a+Vector2(77,163))<10:
   if use:open("Aero Sales",i)
   return "E    Aero Sales"

 for item in parked:
  if item[0].visible and item[0].position.distance_to(w.placement(q))<4.1:
   if use:
    var n=item[0]
    n.visible=false
    game.replace(0,item[1],game.location(n),n.rotation.y)
    game.board(0)
    if item[1] not in owned:game.combat.crime(1)
   return "E    "+game.factory.title(0,item[1])
 return ""

func _draw():
 if not game or choices.is_empty():return
 var font=ThemeDB.fallback_font
 var mint=Color("6de5ce")
 var id=choices[pick]
 var guns=mode=="Pacific Arms"
 var title=game.combat.weapons[id].title if guns else game.factory.title(slot,id)
 draw_rect(Rect2(0,0,1280,720),Color("081529ef"))
 if slot==0 and not guns:
  draw_texture(studio.get_texture(),Vector2(664,169))
 draw_string(font,Vector2(128,140),"SOLANA    /    "+mode.to_upper(),0,-1,23,mint)
 draw_string(font,Vector2(918,140),"$%d"%cash,0,-1,25,mint)
 draw_string(font,Vector2(128,228),"%03d    /    %03d"%[pick+1,choices.size()],0,-1,22)
 draw_string(font,Vector2(128,296),title,0,-1,43)
 var sub=""
 if guns:
  var spec=game.combat.weapons[id]
  sub="Capacity %d     •     Damage %d     •     Reload %.1f s"%[spec.cap,spec.damage,spec.reload]
 else:
  var stats=game.factory.stats(slot,id)
  sub="%d km/h     •     %.1f m/s²     •     Steering %.2f"%[stats[0]*3.6,stats[1],stats[2]]
 draw_string(font,Vector2(128,353),sub,0,-1,21)
 if mode=="garage":sub="↑ ↓    "+["Cars","Bikes","Boats","Aircraft"][slot]+"       Enter    Dispatch"
 else:
  var bought=id in (arsenal if guns else (planes if slot==3 else owned))
  sub="Enter    Equip" if bought and guns else ("Enter    Drive" if bought else "Enter    Buy for $%d"%price(id))
  if mode=="Mirage Motors" and bought and id!=0:sub+="      X    Sell for $%d"%int(paid.get(str(id),0)*.74)
 draw_string(font,Vector2(128,463),sub,0,-1,26,mint)
 draw_string(font,Vector2(128,513),notice,0,-1,21,Color.CORAL)
 draw_string(font,Vector2(128,611),"← →    Browse       PgUp / PgDn    Skip ten       Esc    Close",0,-1,18)
