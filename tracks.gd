extends RefCounted
# One 64 m moving footprint atlas. Preserve the overlap after crossing a tile.
const SIZE=512
const SCALE=8.
var mask=Image.create(SIZE,SIZE,false,Image.FORMAT_R8)
var texture
var center=Vector2.ZERO
var previous=Vector2.ZERO
var foot=1.
var age=0.
var countdown=0.

func bind(land):
 texture=ImageTexture.create_from_image(mask)
 land.set_shader_parameter("tracks",texture)
 previous=Vector2.INF

func tick(game,dt):
 countdown-=dt
 if countdown>0:return
 countdown=.095
 if (game.climate.snow<.02 and game.world.level(game.p)<130.) or game.ride>1:
  if previous!=Vector2.INF:
   mask.fill(Color.BLACK)
   texture.update(mask)
   previous=Vector2.INF
  return
 age+=countdown
 if age>44:
  age=0
  mask.fill(Color.BLACK)
  texture.update(mask)
 var q=game.p
 if previous.distance_to(q)<(.71 if game.ride<0 else .19):return
 if previous.distance_to(q)>8.:previous=q
 if (center-q).length()>15:
  var anchor=q.round()
  var shift=Vector2i((center-anchor)*SCALE)
  var fresh=Image.create(SIZE,SIZE,false,Image.FORMAT_R8)
  fresh.blit_rect(mask,Rect2i(0,0,SIZE,SIZE),shift)
  mask=fresh
  center=anchor
  game.world.land.set_shader_parameter("track_origin",center)
 var side=game.forward().orthogonal()
 var steps=1 if game.ride<0 else maxi(1,ceili(previous.distance_to(q)*SCALE))
 for i in steps:
  var loc=previous.lerp(q,(i+1.)/steps)
  var pos=(loc-center)*SCALE+Vector2.ONE*256.
  if game.ride==0:
   for sign_x in [-1,1]:
    mask.fill_rect(Rect2i(Vector2i(pos+side*7.8*sign_x)-Vector2i.ONE,Vector2i(3,3)),Color.WHITE)
  else:
   if game.ride<0:pos+=side*foot*1.24
   mask.fill_rect(Rect2i(Vector2i(pos)-Vector2i.ONE,Vector2i(2,3)),Color.WHITE)
 foot=-foot
 previous=q
 texture.update(mask)
