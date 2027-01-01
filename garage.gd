extends Control
var game
var slot=0
var pick=0
func change(k):
 slot=posmod(k,4)
 pick=game.factory.selected[slot]
 queue_redraw()
func handle(code):
 match code:
  KEY_ESCAPE,KEY_G:game.begin()
  KEY_UP,KEY_W:change(slot-1)
  KEY_DOWN,KEY_S,KEY_TAB:change(slot+1)
  KEY_LEFT,KEY_A:pick=posmod(pick-1,game.factory.COUNT[slot])
  KEY_RIGHT,KEY_D:pick=posmod(pick+1,game.factory.COUNT[slot])
  KEY_PAGEUP:pick=posmod(pick-10,game.factory.COUNT[slot])
  KEY_PAGEDOWN:pick=posmod(pick+10,game.factory.COUNT[slot])
  KEY_ENTER:
   game.deploy(slot,pick)
   game.begin()
 queue_redraw()

func _draw():
 var f=ThemeDB.fallback_font
 var a=Color("ffc079")
 draw_rect(Rect2(0,0,1280,720),Color("07191eeb"))
 draw_string(f,Vector2(142,166),"GREY ROCK    /    MOTOR POOL",0,-1,19,a)
 for i in 4:
  draw_string(f,Vector2(144,264+i*56),["Cars","Motorcycles","Marine","Aircraft"][i],0,-1,25,a if slot==i else Color("839697"))
 draw_string(f,Vector2(445,254),"%02d   /   %02d"%[pick+1,game.factory.COUNT[slot]],0,-1,20,a)
 draw_string(f,Vector2(445,317),game.factory.title(slot,pick),0,-1,34)
 var stats=game.factory.stats(slot,pick)
 for i in 3:
  var y=371+i*39
  draw_string(f,Vector2(445,y),["Speed","Power","Steering"][i],0,-1,18)
  draw_rect(Rect2(596,y-12,365,5),Color("2c4245"))
  draw_rect(Rect2(596,y-12,365*stats[i]/[75.,22.,2.2][i],5),a)
 draw_string(f,Vector2(142,576),"↑ ↓   Category         ← →   Model         PgUp / PgDn   Trim         Enter   Drive from harbor         Esc   Back",0,-1,18)
