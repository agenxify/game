extends SceneTree

var issues=[]
func _initialize():
 run.call_deferred()
func check(ok,detail):
 if not ok:
  issues.append(detail)
  if issues.size()<12:push_error(str(detail))

func skid(grip,brake,aid):
 var m=preload("res://chassis.gd").new()
 m.assist=aid
 var peak=0.
 for i in 180:
  m.step(1./60.,21.,0.,.76 if i<40 else 0.,brake and i<40,grip,1.75,3)
  peak=maxf(peak,m.slide)
 return Vector2(peak,m.slide)

var counts=[0,0,0,0,0,0,0]
var alpine=0
var island=0
var bad=0
func inspect_planting(mesh,transforms,w):
 var mat=mesh.surface_get_material(0)
 if not mat is ShaderMaterial or mat.shader!=preload("res://canopy.gdshader"):return
 var species=mat.get_shader_parameter("species")
 counts[species]+=transforms.size()
 if species>2:return
 for tr in transforms:
  var p=tr.origin
  var q=Vector2(p.x,p.z)
  if w.road(q)<6. or absf(w.level(q)-p.y)>.1:bad+=1
  if species==0 and p.y>285:alpine+=1
  if q.distance_to(Vector2(3020,172))<420:
   if species==2:island+=1
   if species==0:bad+=1

func check_groves():
 check(bad==0,"Misplaced plant roots %d"%bad)
 check(counts.min()>0 and alpine>0 and island>0,"Missing regional vegetation")
 check(counts[0]==counts[4],"Mismatched evergreen detail levels")
 print("Regional planting ",counts,". High firs ",alpine,", island palms and fronds ",island,", misplaced roots ",bad)

func run():
 var test=preload("res://chassis.gd").new()
 for i in 30:test.step(1./60.,14.,5.,.5,false,1.,1.5,2)
 check(test.rear_load>.46 and test.pitch>0 and test.roll>0,"Acceleration and lateral transfer")
 for i in 30:test.step(1./60.,12.,-8.,0.,false,1.,1.5,2)
 check(test.rear_load<.46 and test.pitch<0,"Brake dive")
 for grip in [1.,.86]:
  var free=skid(grip,false,test.assist)
  var slide=skid(grip,true,test.assist)
  var unassisted=skid(grip,true,0.)
  check(slide.x>2.*free.x and slide.y<.02 and slide.y<unassisted.y,"Handbrake and countersteer")
  print("Grip ",grip," peak rear slip ",slide.x," recovered ",slide.y)
 var game=load("res://main.tscn").instantiate()
 game.get_node("World").scattering.connect(inspect_planting.bind(game.get_node("World")))
 root.add_child(game)
 await process_frame
 game.begin()
 game.set_physics_process(false)
 game.set_process(false)
 var w=game.world
 check_groves()
 if "--4k" in OS.get_cmdline_user_args():
  check(w.texture_size==4096,"4K terrain selection")
  for key in ["color_maps","relief_maps"]:
   var array=w.land.get_shader_parameter(key)
   check(array.get_width()==4096 and array.get_layers()==9,"4K map array "+key)
  print("Terrain arrays ",w.texture_size," px, 4K issues ",issues.size())
 game.climate.wet=.8
 game.optics.update(game)
 check(w.land.get_shader_parameter("mirror_active"),"Wet pavement mirror")
 game.climate.wet=0.
 game.optics.update(game)
 check(not w.land.get_shader_parameter("mirror_active"),"Dry road")
 check(game.optics.water_in_range(w,Vector2(0,541)),"Coastal reflections")
 check(game.get_viewport().use_occlusion_culling,"Building occlusion")
 var town=w.buildings
 var c=game.climate
 for lot in town.lots:
  for i in range(-3,6):
   var q=town.front_door(lot,-i*.5)
   check(w.allowed(q),"Blocked entry %d at %s"%[lot.number,q])
  check(town.near_lot(town.front_door(lot,-1.),-.12),"Indoor check %d"%lot.number)
  check(town.solid(town.front_door(lot,0),true),"Vehicle in shop")
 print("Checked ",town.lots.size()," entrances, total issues ",issues.size())
 for path in w.routes:
  for q in path[1]:check(w.allowed(q,false,true),"Road obstruction %s"%q)
 for pier in w.piers:
  check(w.allowed(pier[0]),"Deck")
  check(w.allowed(pier[0]+pier[2]*20,true),"Shore")
 var towers=0
 var rooms=0
 var highest=0
 for lot in town.lots:
  if not lot.house:
   towers+=1
   rooms+=lot.floors*10
   highest=maxi(highest,lot.floors)
   check(lot.floors>=5 and lot.levels.size()==lot.floors,"Missing upper floors")
 print(towers," commercial towers, ",rooms," upper rooms, tallest ",highest," storeys above lobby")
 var lift=game.interiors
 for lot in [town.lots[0],town.lots[3],town.lots[5]]:
  game.land_at(town.front_door(lot,-2.*lot.half.y+1.55))
  game.action(true)
  check(lift.marker.visible,"Enter lift")
  lift.handle(KEY_END)
  lift.handle(KEY_ENTER)
  check(lift.storey==lot.floors and lift.allowed(game.p),"Reach top floor")
  var bounds=lot.levels[-1]
  var count=2 if lot.house else 5
  for s in [-1,1]:
   for i in count:
    var x=((2*i+1.)/count-1.)*bounds[1].x
    for step in range(12):
     var q=lot.q+(bounds[0]+Vector2(x,s*step*.22)).rotated(-lot.angle)
     check(lift.allowed(q),"Room threshold %d/%d"%[lot.number,i])
  game.action(true)
  lift.handle(KEY_HOME)
  lift.handle(KEY_ENTER)
  check(lift.storey==0 and w.allowed(game.p),"Return to lobby")
 var cafe=town.lots[4]
 game.land_at(cafe.q+Vector2(-cafe.half.x*.52,1.55).rotated(-cafe.angle))
 lift.tick()
 check(lift.host.visible and game.action().contains("coffee"),"Staffed cafe")
 var airport=w.coast.airports
 check(airport.fleet.size()==48,"Aircraft aprons")
 for side in 2:
  var origin=w.coast.AIRFIELDS[side]
  for x in range(119,228):check(w.allowed(origin+Vector2(x,0)),"Airport aisle")
  for point in [airport.COUNTER,airport.SECURITY,airport.GATE]:
   game.land_at(origin+point)
   game.action(true)
  check(airport.departure_time>=0,"Complete airport checkpoints")
  if airport.departure_time>=0:
   game._process(4.5)
   game._process(4.6)
   check(game.p.distance_to(w.coast.AIRFIELDS[1-side]+airport.ENTRY)<.1 and game.playing,"Reach arrivals")
 for i in [2,3]:
  game.land_at(w.piers[i][0]+Vector2(0,10))
  game.action(true)
  check(game.ride==2 and w.allowed(game.p,true),"Port launch")
  game.recover()
 print("Lift, room, flight and port issues ",issues.size())
 var lobby=town.lots[2]
 game.p=town.front_door(lobby,-1.5)
 c.choose(21,true)
 c.tick(game,.016)
 game.fx.tick(game,.016)
 check(town.indoor and not game.fx.flakes.visible,"Interior shelter")
 game.p=town.front_door(lobby,2.)
 c.tick(game,.016)
 game.fx.tick(game,.016)
 check(not town.indoor and game.fx.flakes.visible,"Snow outside")
 game.tracks.tick(game,.1)
 for actor in w.people:
  game.p=game.location(actor)+Vector2(.12,.7)
  game.action(true)
  check(game.events.actor==actor and game.events.beat>0,"Talk "+actor.get_meta("title"))
 for i in c.PRESETS.size():
  c.choose(i,true)
  c.tick(game,.1)
  game.fx.tick(game,.1)
 c.snow=0.
 c.wet=0.
 c.choose(21,true)
 c.advance(30)
 check(c.snow>.7,"accumulation")
 c.choose(26,true)
 c.hour=12.
 c.advance(10)
 check(c.snow<.6 and c.wet>.1,"thaw")
 print("Weather states ",c.PRESETS.size(),", wetness after thaw ",c.wet)
 game.recover()
 game.traffic.tick(game,.016)
 check(game.traffic.active.size()>0,"Day traffic")
 game.combat.rng.seed=402
 var observations=0
 for pos in [Vector2(0,541),Vector2(2,-502),Vector2(-380,-1030)]:
  game.land_at(pos)
  for frame in 180:
   if frame==95 and not game.combat.walkers.is_empty():
    game.land_at(game.location(game.combat.walkers[0])+Vector2.RIGHT*3.)
    game.combat.crime(1)
   game.clock+=1./60.
   game.traffic.tick(game,1./60.)
   game.combat.tick(1./60.)
   town.routines(game,1./60.)
   for actor in game.combat.walkers:
    observations+=1
    check(w.road(game.location(actor))>=6.,"Walker in traffic")
  check(not game.combat.walkers.is_empty() and game.combat.walkers.size()<=26,"Crowd density")
  for actor in w.people:check(w.road(game.location(actor))>=6.,"Resident in traffic")
  check(not game.traffic.active.is_empty(),"Traffic after relocation")
  var tracked=game.traffic.nearby.size()
  for batch in game.traffic.remote_groups:tracked+=batch.size()
  check(tracked==game.traffic.cars.size(),"Traffic scheduling")
  game.combat.stars=0
 print("Civilian positions checked ",observations,", issues ",issues.size())
 game.recover()
 c.hour=23.
 game.traffic.tick(game,.016)
 check(game.traffic.active.is_empty(),"Night traffic")
 var motion=InputEventMouseMotion.new()
 motion.screen_relative=Vector2(120.,8.)
 game._input(motion)
 game._process(1./144)
 var first=game.cam.rotation.y
 game._process(1./144)
 check(first<0 and game.cam.rotation.y<first,"Free look between physics frames")
 var total=0
 for slot in 4:
  for pick in game.factory.COUNT[slot]:
   game.deploy(slot,pick)
   game.action(true)
   check(game.ride<0,"No exit "+game.factory.title(slot,pick))
   game.action(true)
   check(game.ride==slot,"Cannot board after exit "+game.factory.title(slot,pick))
   if game.ride!=slot:
    game.board(slot)
   total+=1
   game.stop_time=0
   if slot==3:game.altitude=35.
   var start=game.p
   for n in 95:game.move_player(1./60,1,0)
   check(game.ride==slot and game.p.distance_to(start)>1.5,"No drive "+game.factory.title(slot,pick))
   game.update_camera(.016)
   if slot==0 and pick==0:
    game.speed=50.
    game.update_camera(0.)
    game.optics.update(game)
    check(game.optics.film.get_shader_parameter("shutter")>.5,"Speed blur")
    var key=InputEventKey.new()
    key.pressed=true
    key.keycode=KEY_N
    game._input(key)
    game.optics.update(game)
    check(game.optics.film.get_shader_parameter("shutter")==0.,"Motion blur toggle")
    game._input(key)
   game.speed=0
   if slot==3:game.altitude=0.
   if pick%5==0:await process_frame
 print("Drove ",total," variants. Issues ",issues.size())
 game.recover()
 c.choose(21,true)
 c.snow=.7
 game._physics_process(.016)
 game.p+=Vector2(17,0)
 game.tracks.tick(game,.25)
 game.p-=Vector2(16,10)
 game.tracks.tick(game,.25)
 game._process(.016)
 game.pause_for(game.chart)
 await process_frame
 game.queue_free()
 await create_timer(.5).timeout
 quit(1 if issues else 0)
