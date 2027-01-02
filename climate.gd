extends RefCounted

# Name, cloud cover, wind, precipitation, air temperature, fog, lightning.
const PRESETS=[
 ["Fair",.22,.22,0,19,.00053,0],["Cloudless",.01,.08,0,27,.00036,0],
 ["High cirrus",.14,.38,0,21,.00048,0],["Trade winds",.33,.61,0,24,.00063,0],
 ["Broken clouds",.55,.42,0,17,.00071,0],["Overcast",.94,.29,0,12,.0013,0],
 ["Sea haze",.36,.1,0,16,.0031,0],["Coastal fog",.78,.06,0,8,.009,0],
 ["Dense fog",.88,.03,0,5,.024,0],["Drizzle",.69,.21,.22,11,.0024,0],
 ["Sun shower",.35,.19,.37,23,.0014,0],["Steady rain",.85,.44,.56,14,.0027,0],
 ["Downpour",1,.69,.94,13,.0048,0],["Squall",.89,.96,.79,11,.0037,0],
 ["Thunderstorm",.99,.83,1,17,.0052,1],["Dry lightning",.71,.5,0,25,.0014,1],
 ["Gale",.73,1,.13,9,.002,0],["Freezing fog",.73,.17,0,-4,.012,0],
 ["Frost",.06,.11,0,-9,.0009,0],["Flurries",.47,.36,.25,-2,.0017,0],
 ["Snowfall",.83,.28,.64,-6,.0034,0],["Heavy snow",.95,.45,1,-9,.006,0],
 ["Blizzard",1,1,1,-14,.013,0],["Sleet",.94,.6,.72,1,.003,0],
 ["Hail",1,.75,.9,4,.004,1],["Thaw",.29,.19,.08,10,.0016,0],
 ["Heatwave",.04,.28,0,36,.0011,0],["Spring mist",.45,.12,.09,13,.005,0],
 ["Tropical storm",1,1.35,1.,26,.0041,1],["Pacific swell",.22,1.05,0,21,.00061,0],
 ["Monsoon",.94,.72,.86,27,.0036,0],["Sunbreaks",.41,.44,.14,18,.00041,0],
 ["Alpine powder",.65,.36,.49,-11,.0026,0],["Offshore breeze",.075,.52,0,24,.00033,0]]
var index=0
var hour=9.4
var remaining=105.
var snow=0.
var wet=0.
var night=0.
var sun=Vector3.UP
var daylight=1.
var storm=8.
var flash=0.
var rate=.02
var air=19.
var wind=.22
var rain=0.
var clouds=.22
var mist=.00053
var drift=0.
var auto_weather=true

func choose(i,snap=false):
 index=posmod(i,PRESETS.size())
 remaining=randf_range(90,178)
 if snap:
  var a=PRESETS[index]
  clouds=a[1]
  wind=a[2]
  rain=a[3]
  air=a[4]
  mist=a[5]

func advance(dt):
 hour=fposmod(hour+dt*rate,24.)
 remaining-=dt
 if remaining<=0 and auto_weather:choose(randi_range(0,PRESETS.size()-1))
 var preset=PRESETS[index]
 var f=1.-exp(-dt*.25)
 clouds=lerpf(clouds,preset[1],f)
 wind=lerpf(wind,preset[2],f)
 rain=lerpf(rain,preset[3],f)
 air=lerpf(air,preset[4],f)
 mist=lerpf(mist,preset[5],f)
 var angle=TAU*(hour-6.)/24.
 sun=Vector3(cos(angle),sin(angle),-.45*sin(angle)).normalized()
 daylight=smoothstep(-.12,.16,sun.y)
 night=1.-smoothstep(-.1,.12,sun.y)
 var cold=1.-smoothstep(-.6,2.,air)
 var melt=min(snow,dt*maxf(0.,air)*(.00043+.00089*daylight))
 snow=clampf(snow+rain*cold*dt*.027-melt,0,1)
 var dry=maxf(0,air)*(.00019+.0005*daylight)*(1.-rain)
 wet=clampf(wet+dt*(rain*(1.-cold)*.09-dry)+melt*1.5,0,1)
 drift+=dt*(.0009+.002*wind)
 flash=maxf(0,flash-dt)
 storm-=dt
 if storm<=0:
  storm=randf_range(7.,23.)
  if preset[6]:flash=.14

func tick(game,dt):
 advance(dt)
 var world=game.world
 var direction=sun if sun.y>=0 else -sun
 var light=game.get_node("Moon")
 light.look_at(light.global_position-direction,Vector3.UP)
 var dusk=1.-smoothstep(.03,.46,abs(sun.y))
 var solar=Color("fff6df").lerp(Color("ff9956"),dusk)
 light.light_color=solar.lerp(Color("a3c2f8"),night)
 light.light_energy=(.18*night+1.04*(1.-.26*snow)*daylight*smoothstep(.0,.34,sun.y))*(1.-clouds*.84)+flash*11.
 var env=world.env
 # Compensate for the extra light returned by fresh snow in full sun.
 env.tonemap_exposure=(.68+.63*night)*(1.-.43*snow*daylight*(1.-clouds)*smoothstep(.15,.78,sun.y))
 env.ambient_light_color=Color("71859e").lerp(Color("bcd0df"),daylight)
 env.ambient_light_energy=.192+daylight*(.044-.06*clouds)
 env.fog_density=mist*(.78+.22*clouds)
 env.fog_light_color=Color("0a1626").lerp(Color("baceda").lerp(Color("fac391"),dusk*.61),daylight)
 world.swell=.95+wind*1.91
 world.wind=wind
 world.land.set_shader_parameter("showers",rain*smoothstep(-1.,3.,air))
 game.factory.paint_shader.set_shader_parameter("night",night)
 game.factory.paint_shader.set_shader_parameter("wet",wet)
 for material in [env.sky.sky_material,world.sea.material_override]:
  material.set_shader_parameter("sun_dir",sun)
  material.set_shader_parameter("cover",clouds)
  material.set_shader_parameter("day",daylight)
  material.set_shader_parameter("drift",drift)
 world.sea.material_override.set_shader_parameter("swell",world.swell)
 world.buildings.material.set_shader_parameter("night",night)
 for material in [world.land,world.buildings.material]+world.plants:
  material.set_shader_parameter("snow",snow)
  material.set_shader_parameter("wet",wet)
 for plant in world.plants:
  plant.set_shader_parameter("wind",wind)
  plant.set_shader_parameter("daylight",daylight)
 for lamp in world.lights:
  lamp.visible=night>.02
  lamp.light_energy=night*3.9
 world.buildings.tick(game.p,dt,night)
 if world.coast.airports.inside(game.p):world.buildings.indoor=true
