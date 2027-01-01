extends RefCounted
# Body groups: compact, saloon, GT, exotic, SUV, utility, luxury, track.
const LINES=[
 ["Toyota","Yaris/Corolla/Camry/GR86/Supra/Land Cruiser","001224",[170,190,215,226,250,210]],
 ["Honda","Fit/Civic/Accord/CR-V/S2000/NSX","001423",[165,202,210,188,242,307]],
 ["Ford","Fiesta/Focus/Fusion/Mustang GT/F-150/GT","001253",[170,198,210,250,180,347]],
 ["Volkswagen","Polo/Golf GTI/Passat/Arteon/Tiguan/Touareg","001144",[179,250,229,245,204,238]],
 ["BMW","120i/M2/M3/M4/M5/X6 M","021214",[225,280,290,290,305,290]],
 ["Mercedes-Benz","A 35/C 63/E 63/S 680/AMG GT/G 63","011624",[250,280,300,250,318,240]],
 ["Audi","A3/RS 3/RS 5/RS 6/Q8/R8","012143",[210,280,280,305,250,330]],
 ["Nissan","Micra/Leaf/Altima/370Z/GT-R/Patrol","001274",[156,157,215,250,315,210]],
 ["Chevrolet","Spark/Malibu/Camaro/Corvette Z06/Tahoe/Silverado","012345",[155,210,290,312,185,180]],
 ["Dodge","Dart/Charger/Challenger/Viper/Durango/Demon","112747",[188,307,320,331,250,326]],
 ["Porsche","718 Cayman/911 Carrera/911 Turbo S/Taycan/Cayenne/918 Spyder","227143",[275,293,330,260,286,345]],
 ["Ferrari","Roma/Portofino/488 GTB/SF90/812 Superfast/LaFerrari","223733",[320,320,330,340,340,350]],
 ["Lamborghini","Gallardo/Huracán/Aventador/Revuelto/Urus/Sián","333743",[325,325,350,350,305,355]],
 ["Bugatti","EB110/Veyron/Chiron/Divo/Bolide/Mistral","333773",[351,407,420,380,380,420]],
 ["Bentley","Continental GT/Flying Spur/Bentayga/Mulsanne/Bacalar/Batur","664622",[335,333,306,305,322,336]],
 ["Rolls-Royce","Ghost/Phantom/Wraith/Dawn/Cullinan/Spectre","666646",[250,250,250,250,250,250]],
 ["McLaren","570S/600LT/720S/Artura/P1/Senna","373337",[328,328,341,330,350,335]],
 ["Aston Martin","Vantage/DB11/DB12/DBS/DBX/Valkyrie","222247",[314,322,325,340,310,354]],
 ["Hyundai","i10/i20/Elantra/Sonata/Tucson/Santa Fe","001144",[150,175,205,220,194,210]],
 ["Mazda","2/3/6/MX-5/RX-7/CX-5","001224",[174,212,220,219,250,200]]]
var cars=[]
func _init():
 for row in LINES:
  var names=row[1].split("/")
  for j in 6:
   var k=int(row[2][j])
   var top=row[3][j]
   var price=[12500,27000,57000,212000,39000,43000,165000,285000][k]
   var power=[4.,5.,7.,9.,5.,4.3,6.7,10.][k]
   var steer=[1.68,1.45,1.69,1.86,1.28,1.17,1.34,1.96][k]
   var tune=1.+.025*j+.02*(cars.size()%5)
   cars.append([row[0]+" "+names[j],k,roundi(price*tune*pow(top/205.,1.6)),[top/3.6,power*tune*top/240.,steer*tune],(6.+power*.63)*tune])
 cars.append(["Solana City Bus",8,92000,[27.,3.2,.84],7.4])
 cars.append(["Sentinel Tank",9,335000,[19.,4.8,1.08],8.6])

func heavy(b,k):
 if k==8:
  b.box(Vector3(0,1.63,0),Vector3(2.41,2.62,7.8),"22abc4")
  b.box(Vector3(0,2.12,0),Vector3(2.45,1.17,7.83),"152e42")
  for s in [-1,1]:
   for i in 10:
    b.box(Vector3(s*1.24,2.12,i*.81-3.7),Vector3(.075,1.25,.1),"cde8eb")
   b.box(Vector3(0,1.37,3.92*s),Vector3(2.38,.2,.075),"ff9e40")
  b.box(Vector3(0,3.08,0),Vector3(1.85,.33,5.1),"d6e4dd")
 else:
  b.box(Vector3(0,.95,0),Vector3(2.9,1.17,5.35),"51634b")
  b.box(Vector3(0,1.75,0),Vector3(2.2,.9,2.3),"667349",Vector3(.08,0,0))
  b.box(Vector3(0,1.97,-2.52),Vector3(.22,.24,4.7),"424f3a")
  for s in [-1,1]:
   b.box(Vector3(1.31*s,.5,0),Vector3(.62,.98,5.19),"252a24")
   for i in 15:b.box(Vector3(1.62*s,.48,-2.38+i*.34),Vector3(.09,.84,.24),"485040")

func airplane(root,i,factory):
 var b=preload("res://geometry.gd").new()
 var paint="fff8e9" if i==2 else "388fc7"
 factory.shell(root,Vector3(0,1.58,0),Vector3(.98,.99,6.44),paint,.22)
 factory.shell(root,Vector3(0,1.59,-4.37),Vector3(.83,.79,2.14),paint,.23)
 factory.shell(root,Vector3(0,1.99,-4.52),Vector3(.772,.51,1.44),"183249",.12)
 factory.shell(root,Vector3(0,1.94,-3.63),Vector3(.891,.65,1.72),paint,.24)
 b.box(Vector3(0,3.04,4.81),Vector3(.21,3,1.72),"ee603a",Vector3(.46,0,0))
 for s in [-1,1]:
  b.box(Vector3(4*s,1.39,.28),Vector3(8,.18,1.98),paint,Vector3(0,-s*.18,s*.043))
  b.box(Vector3(1.62*s,2.3,4.23),Vector3(3.47,.13,1.37),paint,Vector3(0,-s*.24,0))
  factory.shell(root,Vector3(2.3*s,1.06,-.22),Vector3(.57,.55,1.72),paint,.3)
  factory.shell(root,Vector3(2.3*s,1.06,-1.57),Vector3(.429,.426,.22),"22272c",.24)
  factory.shell(root,Vector3(2.3*s,1.06,-1.78),Vector3(.119,.119,.172),"6c7d92",.22)
  for j in 9:
   var z=j*.73-3.6
   factory.shell(root,Vector3(.921*sqrt(1.-z*z/42)*s,1.9,z),Vector3(.097,.212,.176),"223a50",.08)
  for j in [-3,1]:
   b.box(Vector3(.68*s,.59,j),Vector3(.078,.67,.094),"515767")
   factory.shell(root,Vector3(.68*s,.25,j),Vector3(.124,.259,.26),"222831",.45)
  b.box(Vector3(7.85*s,1.84,1.05),Vector3(.14,.75,1.18),"da5027",Vector3(.15,0,-s*.22))
 var node=MeshInstance3D.new()
 node.mesh=b.finish(factory.finish)
 root.add_child(node)
 if i==3:root.scale=Vector3.ONE*1.36
