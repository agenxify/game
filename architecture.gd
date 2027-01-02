extends RefCounted

const Parts=preload("res://geometry.gd")
const STONE=["efe2c7","d7e8e3","f3d1b9","c1caca","e8e7da","c2b9a9","dcebef","c9c4b6"]
const GLASS=["255168","386c73","30526d","254653","347479","45596a","3a5263","3c6c80"]
const METAL=["c09962","364958","925333","5c6562","969b91","6b4740","9d794e","436068"]
const ACCENT=["4dd7ce","ff8755","edaf57","69bbee","7edce0","db8878","ffc872","59dfbb"]
const NAMES=["VENTO","AMARA","THE PALMS","CASA ALBA","RIVIERA","MONTEREY","ALTO","BAYLINE","SOLSTICE","MERCADO","VISTA","CORAL","PALAZZO","OCEANA","AURELIA","PACIFICA"]
var cache={}
var material

func stamp(parent,mesh,at,reach=850.):
 var node=MeshInstance3D.new()
 node.mesh=mesh
 node.position=at
 parent.add_child(node)
 node.visibility_range_end=reach
 return node

func lettering(parent,text,at,size=.013,reach=115):
 var label=Label3D.new()
 label.text=text
 label.font_size=60
 label.pixel_size=size
 label.position=at
 label.modulate=Color("fff2d5")
 label.outline_size=2
 label.visibility_range_end=reach
 parent.add_child(label)
 return label

# Cache the ground-floor envelope separately from the unique silhouette.
func lobby(half,style,home):
 var key=[half,style,home]
 if cache.has(key):return cache[key]
 var b=Parts.new()
 var x=half.x
 var z=half.y
 var finish=STONE[style]
 var trim=METAL[style]
 var window=GLASS[style]
 b.box(Vector3(0,-1.22,0),Vector3(2*x,2.55,2*z),finish,Vector3.ZERO,.82)
 b.box(Vector3(0,2.54,-z),Vector3(2*x,5.08,.31),finish,Vector3.ZERO,.9)
 b.box(Vector3(0,5.05,0),Vector3(x*2+1.22,.32,z*2+1.22),finish,Vector3.ZERO,.9)
 b.box(Vector3(0,4.15,z),Vector3(2*x,1.78,.31),finish)
 for s in [-1,1]:
  b.box(Vector3(s*x,2.54,0),Vector3(.31,5.08,z*2),finish,Vector3.ZERO,.9)
  b.box(Vector3(s*(x+1.66)*.5,1.64,z),Vector3(x-1.66,3.28,.31),finish)
  b.box(Vector3(s*1.72,1.72,z+.21),Vector3(.21,3.48,.44),trim)
  b.box(Vector3(s*2.68,1.91,z+2.94),Vector3(.24,3.82,.24),trim)
  var count=3 if x<18 else 4
  var spacing=(x-3.)/count
  for j in count:
   var px=s*(2.48+(j+.5)*spacing)
   b.box(Vector3(px,1.82,z+.19),Vector3(spacing-.38,2.91,.16),window,Vector3.ZERO,.32)
   b.box(Vector3(px,1.82,z+.305),Vector3(.078,2.98,.1),trim)
   b.box(Vector3(px,.36,z+.32),Vector3(spacing-.18,.12,.57),finish)
   b.box(Vector3(px,3.33,z+.42),Vector3(spacing-.1,.14,.83),trim)
  for j in 4:
   var pz=(j-1.5)*z*.48
   b.box(Vector3(s*(x+.195),2.09,pz),Vector3(.12,3.03,z*.4),window,Vector3.ZERO,.32)
   b.box(Vector3(s*(x+.23),2.43,pz+z*.21),Vector3(.51,4.93,.13),trim)
 b.box(Vector3(0,3.73,z+1.78),Vector3(7.4,.32,3.83),trim)
 b.box(Vector3(0,3.51,z+2.9),Vector3(5.2,.066,.095),"ffdea9",Vector3.ZERO,.16)
 b.box(Vector3(0,4.38,z+.23),Vector3(11.7,1.16,.28),"203540")
 # Recessed elevator at the end of a clear central aisle.
 b.box(Vector3(0,1.89,-z+.22),Vector3(3.34,3.76,.19),"212933")
 for s in [-1,1]:
  b.box(Vector3(s*.662,1.64,-z+.34),Vector3(1.29,3.2,.12),"8e9b9b",Vector3.ZERO,.82)
  b.box(Vector3(s*1.7,1.89,-z+.39),Vector3(.12,3.76,.28),trim)
 b.box(Vector3(0,3.52,-z+.43),Vector3(1.1,.09,.04),ACCENT[style],Vector3.ZERO,.16)
 b.box(Vector3(0,.068,0),Vector3(3.75,.023,2*z),"34505b")
 for s in [-1,1]:
  b.box(Vector3(s*1.76,.086,0),Vector3(.052,.016,2*z),"ceaa69")
  for j in range(-2,3):
   b.box(Vector3(s*2.32,4.86,j*z*.37),Vector3(.12,.08,z*.29),"ffe0af",Vector3.ZERO,.16)
 cache[key]=b.finish(material)
 return cache[key]

func build(lot,world):
 material=world.buildings.material
 var rng=RandomNumberGenerator.new()
 var i=lot.number
 rng.seed=1747+i*2371
 var home=lot.type in [0,1,6]
 var style=rng.randi_range(0,7)
 var family=rng.randi_range(0,5)
 var office=lot.q.x< -560 and lot.q.y> -1850
 var title=NAMES[rng.randi_range(0,NAMES.size()-1)]
 var suffix=["HOTEL","CASINO","SUITES","GALLERIA","RESORT","MARKET"][family]
 if office:suffix=["HOLDINGS","CAPITAL","CENTRE","GROUP","BANK","PLAZA"][family]
 if home:suffix="  /  %03d"%i
 lot.title=title+"   "+suffix
 if i<6:lot.title=["MIRAGE   MOTORS","PACIFIC   ARMS","SOLANA   POLICE","CASA   MARIS","CORAL   CAFÉ","PALM   MARKET"][i]
 lot.style=style
 lot.house=home
 lot.office=office
 lot.retail=(lot.type in [4,7] or i in [4,5]) and i>2
 lot.node.mesh=lobby(lot.half,style,home)
 lot.node.visibility_range_end=2000
 var x=lot.half.x
 var z=lot.half.y
 lettering(lot.node,lot.title,Vector3(0,4.33,z+.39),.012,185.)
 lettering(lot.node,"LIFT",Vector3(0,3.98,-z+.4),.009,38.)
 var high=office or lot.q.distance_to(Vector2(2460,-3638))<458
 var floors=rng.randi_range(17,43) if high else rng.randi_range(6,17)
 if home:floors=rng.randi_range(1,3)
 if i==2:floors=5
 if i==0:floors=10
 lot.floors=floors
 lot.height=5.2+floors*3.65
 lot.levels=[]
 var upper=Node3D.new()
 lot.node.add_child(upper)
 lot.upper=upper
 var remaining=floors
 var center=Vector2.ZERO
 var r=lot.half
 var y=5.2
 var count=0
 while remaining>0:
  var n=remaining
  if remaining>9:n=rng.randi_range(5,mini(16,remaining-4))
  if home:n=1
  if count>0 or home:
   var old=r
   r=Vector2(maxf(x*.68,r.x-rng.randf_range(.58,2.64)),maxf(z*.72,r.y-rng.randf_range(.43,1.46)))
   center+=Vector2((old.x-r.x)*rng.randf_range(-1,1),(old.y-r.y)*rng.randf_range(-1,1))
  for j in n:lot.levels.append([center,r])
  var node=stamp(upper,section(n,style,family,home),Vector3(center.x,y,center.y),1900 if high else 1280)
  node.scale=Vector3(r.x/16.,1.,r.y/12.)
  # Inset inside the solid core. Hiding the upper shell for a lift
  # visit also hides its occluder, leaving the playable floor visible.
  if not home:
   var blocker=OccluderInstance3D.new()
   var core=BoxOccluder3D.new()
   core.size=Vector3(2.*r.x-.5,n*3.65-.4,2.*r.y-.5)
   blocker.occluder=core
   blocker.position=node.position+Vector3.UP*(n*1.825)
   upper.add_child(blocker)
  remaining-=n
  y+=3.65*n
  count+=1
 var trim=METAL[style]
 var stone=STONE[style]
 var b=Parts.new()
 # Independent wings, plant rooms, observation decks and parapets.
 var side=1 if i%2 else -1
 var wing=rng.randf_range(.16,.42)*x
 var height=(lot.height-5.2)*rng.randf_range(.34,.94)
 b.box(Vector3((x-wing)*side,5.2+height*.5,-z+.5),Vector3(2*wing,height,4.9),GLASS[style],Vector3.ZERO,.46)
 b.box(Vector3((x-wing)*side,5.2+height,-z+.5),Vector3(2*wing+.83,.38,5.43),stone)
 if not home:
  var accent=ACCENT[style]
  # Aluminum channels, blade sign, canopy tubes and service louvers.
  var deck=Parts.new()
  var face=side*(x-1.44)
  deck.bevel(Vector3(face,6.6,z+1.84),Vector3(.44,5.4,1.62),.16,"1b303a",.81)
  for s in [-1,1]:
   deck.box(Vector3(face+s*.23,6.6,z+1.84),Vector3(.064,5.24,1.35),accent,Vector3.ZERO,.105)
   deck.box(Vector3(s*3.4,3.86,z+3.6),Vector3(.42,.16,.23),accent,Vector3.ZERO,.12)
   for k in 2:
    deck.box(Vector3(s*x*.53,3.63+.21*k,z+.94),Vector3(x-.87,.067,.094),accent,Vector3.ZERO,.106)
   deck.box(Vector3(s*(x-1.06),2.4,z+.39),Vector3(.136,4.72,.13),trim)
   deck.box(Vector3(s*(x-1.06),2.4,z+.48),Vector3(.067,4.71,.054),accent,Vector3.ZERO,.13)
  for k in 9:
   deck.box(Vector3(face,5.+k*.41,z+2.69),Vector3(.36,.085,.11),accent,Vector3.ZERO,.107)
  deck.bevel(Vector3(0,3.74,z+3.77),Vector3(7.22,.23,.11),.084,accent,.12)
  stamp(lot.node,deck.finish(material),Vector3.ZERO,290)
 var feature=i%7 if i>4 else [3,2,1,0,5][i]
 if home:
  # Alternating tile roofs and roof gardens with a screened loggia.
  if feature in [0,1,2,6]:
   for k in [-1,1]:
    var slope=.28+.035*(i%4)
    var span=r.y+.8
    var roof_y=y+.45+span*tan(slope)*.5
    var tile=["ab4f35","5a696c","996045"][i%3]
    b.box(Vector3(center.x,roof_y,center.y+k*span*.5),Vector3(2*r.x+2,.42,span/cos(slope)),tile,Vector3(k*slope,0,0))
    for lane in range(-int(r.x),int(r.x)+1):
     b.box(Vector3(center.x+lane,roof_y+.22,center.y+k*span*.5),Vector3(.125,.11,span/cos(slope)),tile,Vector3(k*slope,0,0))
    b.box(Vector3(center.x+k*(r.x-.14),y+.97,center.y),Vector3(.32,1.92,r.y*1.29),stone)
  else:
   for k in [-1,1]:
    b.box(Vector3(center.x,y+.6,center.y+k*r.y),Vector3(2*r.x,.99,.15),stone)
    for j in 6:
     b.box(Vector3(center.x+r.x*k*.82,y+1.2,center.y-2+j*.83),Vector3(.24,2.41,.16),trim)
    b.box(Vector3(center.x+r.x*k*.82,y+2.41,center.y),Vector3(3.15,.18,5.43),trim)
 elif feature in [0,2,3,5]:
  # Faceted glass bay creates a curved profile down one edge of the tower.
  var radius=minf(x,z)*.35
  var rotunda=Vector3((x-radius)*side,5.19,z-1.45)
  var h=lot.height-5.19+(2.54 if feature==2 else -1.35)
  for j in 10:
   var angle=(j-4.5)*PI/10.
   var rot=Vector3(0,angle,0)
   var rim=rotunda+Vector3(0,0,radius).rotated(Vector3.UP,angle)
   b.box(rim+Vector3.UP*h*.5,Vector3(radius*.34,h,.29),GLASS[(style+1)%8],rot,.46)
   b.box(rim+Vector3.UP*h*.5+Vector3(.15*radius,0,.16).rotated(Vector3.UP,angle),Vector3(.14,h,.21),trim,rot)
   for f in [0.,h*.5,h]:
    b.box(rim+Vector3.UP*f-Vector3(0,0,radius*.5).rotated(Vector3.UP,angle),Vector3(radius*.376,.38,radius+1.1),stone,rot)
 elif feature==4:
  for k in range(7):
   b.box(Vector3(center.x,y+.94+k*1.57,center.y),Vector3(r.x*(1.98-.16*k),1.76,r.y*(1.98-.17*k)),stone if k%2 else GLASS[style],Vector3(0,k*.074,0),.9 if k%2 else .46)
 var crown=rng.randf_range(.8,2.4) if home else rng.randf_range(3.3,8.3)
 b.box(Vector3(center.x,y+crown*.5,center.y),Vector3(r.x*.94,crown,r.y*.82),trim)
 for j in 3:
  b.box(Vector3(center.x,y+crown*.2+j*.29,center.y+r.y*.42),Vector3(r.x,.12,.38),stone)
 if high and family in [1,4,5]:
  var spire=rng.randf_range(8.,28.)
  b.box(Vector3(center.x,y+crown+spire*.5,center.y),Vector3(.35,spire,.35),trim)
  b.box(Vector3(center.x,y+crown+spire,center.y),Vector3(.5,.6,.5),"fb543f",Vector3.ZERO,.15)
 if home:
  var end=(x-4)*side
  for j in 9:
   b.box(Vector3(end+j*.65*-side,8.65,z+1.5),Vector3(.23,.29,4.85),trim)
  for j in [0,8]:
   b.box(Vector3(end+j*.65*-side,4.3,z+3.6),Vector3(.35,8.6,.35),stone)
  b.box(Vector3(end-2.6*side,5.02,z+1.75),Vector3(6.15,.39,4.2),stone)
 else:
  for j in range(2+family):
   var dx=side*(x-.58-j*.54)
   b.box(Vector3(dx,lot.height*.51,z+.64),Vector3(.16,lot.height*.99,.88),trim)
  if i%3==0:lettering(upper,title,Vector3(center.x,y+crown*.64,center.y+r.y*.42+.29),.031,450.)
 stamp(upper,b.finish(material),Vector3.ZERO,1500)
 approach(lot,world)
 var garden=stamp(lot.node,courtyard(style,home,i%2),Vector3(0,0,z),235)
 garden.scale.x=x/16.
 if home:stamp(lot.node,pool(style),Vector3(-x*.23,0,-z-3.9),180)
 return lot

func section(count,style,family,home):
 var id=[count,style,family,home]
 if cache.has(id):return cache[id]
 var b=Parts.new()
 var z=12.
 var x=16.
 var h=count*3.65
 var stone=STONE[style]
 var trim=METAL[style]
 var glass=GLASS[style]
 b.box(Vector3(0,h*.5,0),Vector3(x*2,h,z*2),glass,Vector3.ZERO,.46)
 var terrace=home or family in [1,3,5]
 for i in count:
  var depth=1.68 if terrace else .41
  var at=i*3.65
  b.box(Vector3(0,at,0),Vector3(x*2+depth,.26,z*2+depth),stone)
  if terrace:
   var length=12. if family%2 else 24.
   var dx=0. if length>15 else (8. if i%2 else -8.)
   b.box(Vector3(dx,at,z+.91),Vector3(length,.24,2.4),stone)
   b.box(Vector3(dx,at+.69,z+2.),Vector3(length,1.05,.098),"629195",Vector3.ZERO,.56)
   b.box(Vector3(dx,at+1.24,z+2.),Vector3(length,.083,.15),trim)
  if i%5==0:b.box(Vector3(0,at+.17,0),Vector3(x*2+.69,.13,z*2+.72),trim)
 for s in [-1,1]:
  for k in range(-3,4):
   b.box(Vector3(k*5.14,h*.5,s*(z+.17)),Vector3(.18 if family%2 else .58,h,.4),stone if home else trim)
  for k in range(-2,3):
   b.box(Vector3(s*(x+.17),h*.5,k*5.7),Vector3(.49,h,.34 if family<3 else 1.1),trim)
  if family in [0,2,4]:
   b.box(Vector3(s*13.8,h*.5,z+.23),Vector3(2.8,h,.81),stone)
   b.box(Vector3(s*14.92,h*.5,z+.72),Vector3(.088,h,.1),ACCENT[style],Vector3.ZERO,.19)
 b.box(Vector3(0,h,0),Vector3(33.6,.41,25.6),stone)
 cache[id]=b.finish(material)
 return cache[id]

func courtyard(style,home,flip):
 var id=["garden",style,home,flip]
 if cache.has(id):return cache[id]
 var b=Parts.new()
 b.box(Vector3(0,-.15,4),Vector3(33,.36,8),"496639",Vector3.ZERO,.82)
 b.box(Vector3(0,.065,4),Vector3(4,.091,8.1),"c7bba3",Vector3.ZERO,.82)
 for side in [-1,1]:
  for j in 8:
   b.box(Vector3(side*1.92,.123,j+.45),Vector3(.067,.02,.9),"726051")
  for k in range(2):
   var offset=side*(6.+6.7*k)
   b.box(Vector3(offset,.28,5.1),Vector3(4.3,.51,2.05),STONE[style])
   for j in 8:
    var a=j*2.4+flip
    var loc=Vector3(offset+sin(a)*1.61,.84+.15*cos(a*3.),5.1+.55*cos(a))
    b.box(loc,Vector3(.84,.74,.83),["275c32","598236","456d32"][j%3],Vector3(.25,a,.28))
    b.box(loc+Vector3.UP*.41,Vector3(.3,.16,.29),"ff7857" if style%2 else "efce5f",Vector3(.09,a,.22))
  b.box(Vector3(side*3.1,.51,6.94),Vector3(.18,.99,.18),"354247")
  b.box(Vector3(side*3.1,1.,6.94),Vector3(.21,.16,.21),"ffd9a2",Vector3.ZERO,.14)
 cache[id]=b.finish(material)
 return cache[id]

func pool(style):
 var key="pool"+str(style)
 if cache.has(key):return cache[key]
 var b=Parts.new()
 b.box(Vector3(0,.01,0),Vector3(13,.31,6.9),STONE[style])
 b.box(Vector3(0,.175,0),Vector3(11.97,.04,5.98),"138ba1",Vector3.ZERO,.55)
 for s in [-1,1]:
  b.box(Vector3(7.4,.37,s*1.45),Vector3(2.45,.42,1.02),"ead4a6")
  b.box(Vector3(8.4,.77,s*1.45),Vector3(1.15,.21,1.03),ACCENT[style],Vector3(0,0,.91))
 cache[key]=b.finish(material)
 return cache[key]

# Follow the contour to the curb without extending a flat deck over a slope.
func approach(lot,w):
 var b=Parts.new()
 var width=1.73 if lot.house else 2.65
 var pos=w.buildings.front_door(lot,8.)
 var length=0.
 for j in 18:
  var gap=w.road(pos)-4.83
  if gap<.32:break
  var step=minf(1.,gap)
  var next=w.buildings.front_door(lot,8.+length+step)
  if w.buildings.near_lot(next,.28):break
  var y0=w.level(pos)
  var y1=w.level(next)
  var rot=Vector3(atan2(y0-y1,step),0,0)
  var center=Vector3(0,(y0+y1)*.5-lot.node.position.y-.042,lot.half.y+8+length+step*.5)
  var span=Vector2(step,y0-y1).length()
  b.box(center,Vector3(width*2,.18,span+.015),"c9bdae",rot,.82)
  for side in [-1,1]:
   b.box(center+Vector3((width+.07)*side,.04,0),Vector3(.14,.15,span+.012),METAL[lot.style],rot)
   if j%6==1 and gap>2:
    b.box(center+Vector3((width+.36)*side,.49,0),Vector3(.15,1.02,.15),"34454b")
    b.box(center+Vector3((width+.36)*side,1,0),Vector3(.17,.14,.17),"ffe4b8",Vector3.ZERO,.13)
  pos=next
  length+=step
 if length>0:stamp(lot.node,b.finish(material),Vector3.ZERO,186.)
