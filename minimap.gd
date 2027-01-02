extends Control
var game
const C=Vector2(117,600)
const R=84.
var anchor=Vector2.INF
var radius=0.
var blocks=PackedVector2Array()
func _draw():
 if not game:return
 if not material:
  material=ShaderMaterial.new()
  material.shader=preload("res://minimap.gdshader")
  material.set_shader_parameter("heights",game.world.relief_map)
  material.set_shader_parameter("roads",game.world.roads)
 var reach=176.+game.altitude*1.48+abs(game.speed)*2.
 material.set_shader_parameter("position_xz",game.p)
 material.set_shader_parameter("reach",reach)
 draw_circle(C,R+4,Color("132526d9"))
 draw_rect(Rect2(C-Vector2.ONE*R,Vector2.ONE*R*2),Color("ff00ff"))
 draw_circle(C,R,Color("eedcb5b4"),false,1.4,true)
 # Keep a margin for driving and zooming between queries.
 if game.p.distance_to(anchor)+reach>radius or radius>reach+192.:
  anchor=game.p
  radius=reach+96.
  blocks.clear()
  for lot in game.world.buildings.lots:
   if lot.q.distance_squared_to(anchor)<radius*radius:blocks.append(lot.q)
 for center in blocks:
  var q=(center-game.p)*R/reach
  if q.length()<R-6:draw_rect(Rect2(C+q-Vector2(2,2),Vector2(4,4)),Color("c8b588"))
 for v in game.fleet:
  var q=(game.location(v)-game.p)*R/reach
  if q.length()<R-4:draw_circle(C+q,2.8,Color("ff9864"))
 for point in [Vector2(-25,445),Vector2(25,445),Vector2(25,378),Vector2(-2572,-1258),Vector2(2808,-1718)]:
  var pos=(point-game.p)*R/reach
  if pos.length()<R-5:draw_circle(C+pos,3.4,Color("49e8dc"))
 for unit in game.combat.police:
  if not unit.visible or unit.get_meta("down",false):continue
  var pos=(game.location(unit)-game.p)*R/reach
  if pos.length()<R-4:draw_circle(C+pos,3.6,Color("fa5271"))
 if game.waypoint!=null:
  var q=(game.waypoint-game.p)*R/reach
  draw_circle(C+q.limit_length(R-4),5,Color("ffcc59"))
  draw_string(ThemeDB.fallback_font,C+Vector2(92,44),"%d m"%roundi(game.waypoint.distance_to(game.p)),0,-1,17,Color("ffcc59"))
 var a=Vector2.UP.rotated(-game.cam.rotation.y)
 var b=a.orthogonal()
 draw_colored_polygon(PackedVector2Array([C+a*11,C-a*6+b*6,C-a*3,C-a*6-b*6]),Color.WHITE)
 draw_string(ThemeDB.fallback_font,C+Vector2(-5,-R+15),"N",0,-1,12)
 if game.ride>=0:draw_string(ThemeDB.fallback_font,C+Vector2(-45,109),"%d km/h"%roundi(abs(game.speed)*3.6),HORIZONTAL_ALIGNMENT_CENTER,90,16)
