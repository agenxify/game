extends Control
var game
const CENTER=Vector2(640,360)
const SCALE=.0775

func pixel(p):
 return CENTER+(p-game.world.MID)*SCALE

func _draw():
 draw_rect(Rect2(0,0,1280,720),Color("071722"))
 var font=ThemeDB.fallback_font
 var w=game.world
 for i in range(-6,7):
  var d=i*800*SCALE
  draw_line(CENTER+Vector2(d,-360),CENTER+Vector2(d,360),Color("122834"))
  draw_line(CENTER+Vector2(-370,d),CENTER+Vector2(370,d),Color("122834"))
 if not material:
  material=ShaderMaterial.new()
  material.shader=preload("res://relief.gdshader")
  material.set_shader_parameter("heights",w.relief_map)
 draw_rect(Rect2(CENTER-Vector2.ONE*w.HALF*SCALE,Vector2.ONE*2*w.HALF*SCALE),Color(1,0,1,.99))
 for route in w.routes:
  var pts=PackedVector2Array()
  for v in route[1]:pts.append(pixel(v))
  draw_polyline(pts,Color(["ead4a2","aa8058","9caca4","c2a095","916248"][route[0]]),1.75,true)
 for i in w.HUBS.size():
  var point=pixel(w.HUBS[i])
  draw_circle(point,3.6,Color("ffbf77"))
  draw_string(font,point+Vector2(-70,-11),w.data.regions[i].name,HORIZONTAL_ALIGNMENT_CENTER,140,16)
 for pier in w.piers:
  var tip=pixel(pier[0])+pier[2]*12.
  draw_line(pixel(pier[0]),tip,Color("bddcef"),2.)
  draw_rect(Rect2(tip-Vector2.ONE*3,Vector2.ONE*6),Color("bddcef"))
 for vehicle in game.fleet:draw_circle(pixel(game.location(vehicle)),3,Color.CORAL)
 var pois=[Vector2(-25,445),Vector2(25,445),Vector2(25,378),Vector2(-2572,-1258),Vector2(2808,-1718),Vector2(-2400,-4038),Vector2(0,541),game.world.piers[2][0],game.world.piers[3][0]]
 for i in pois.size():
  var dot=pixel(pois[i])
  draw_circle(dot,3,Color("62ecd6"))
  draw_string(font,Vector2(42,461+i*26),str(i+1)+"    "+["Mirage Motors","Pacific Arms","Police","West terminal","East terminal","Military","South Beach","Port Azul","Port del Sol"][i],0,-1,16,Color("62ecd6"))
 var here=pixel(game.p).clamp(Vector2(275,12),Vector2(1005,708))
 draw_circle(here,7,Color.WHITE,false,2)
 draw_line(here,here+game.forward()*14,Color.WHITE,2,true)
 if game.waypoint!=null:
  draw_dashed_line(here,pixel(game.waypoint),Color.ORANGE,1.5)
  draw_circle(pixel(game.waypoint),10,Color.ORANGE,false,2)
 draw_string(font,Vector2(42,206),"SOLANA",0,-1,28)
 for i in 4:
  draw_string(font,Vector2(42,276+39*i),["North up","Click to set bearing","Right click to clear","M    Return"][i],0,-1,18)
 for i in 5:
  draw_string(font,Vector2(1030,276+39*i),["%02d:%02d"%[game.climate.hour,int(game.climate.hour*60)%60],game.climate.PRESETS[game.climate.index][0],"Coral    Vehicle","White   You","Square  Pier"][i],0,-1,18)

func _gui_input(event):
 if event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_LEFT:
   var index=floori((event.position.y-441)/26.)
   if event.position.x<255 and index>=0 and index<9:
    game.waypoint=[Vector2(-25,445),Vector2(25,445),Vector2(25,378),Vector2(-2572,-1258),Vector2(2808,-1718),Vector2(-2400,-4038),Vector2(0,541),game.world.piers[2][0],game.world.piers[3][0]][index]
   else:game.waypoint=game.world.MID+(event.position-CENTER)/SCALE
  if event.button_index==MOUSE_BUTTON_RIGHT:game.waypoint=null
  queue_redraw()
