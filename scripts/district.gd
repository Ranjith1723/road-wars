extends RefCounted
static func city(g,id):
 var wall=g.mat("484e57",.43)
 var glow=g.mat("15ebff" if id!=3 else "f99528",0,true)
 var steel=g.mat("667180",.6)
 var freight=[]
 for hex in ["b54125","457590","c38f36","508777"]:
  var metal=ShaderMaterial.new()
  metal.shader=preload("res://scripts/iron.gdshader")
  metal.set_shader_parameter("tint",Color(hex))
  freight.append(metal)
 var palette=[]
 for color in ["2ecaff","fd4299","f3ca86","9496ff"]:
  var m=ShaderMaterial.new()
  m.shader=preload("res://scripts/facade.gdshader")
  m.set_shader_parameter("neon",Color(color))
  m.set_shader_parameter("night",1.0 if id==1 else .12)
  palette.append(m)
 for i in 112:
  var f=g.frame(g.length*i/112)
  if id==5:
   var base=g.box(g,wall,0,0,0,16,.64,g.length/112+2)
   base.transform=f.translated_local(Vector3(0,-.43,0))
   if i%2==0: g.box(base,steel,0,-25,0,5,50,4)
  for k in [-1,1]:
   var h=randf_range(18,96) if id!=3 else randf_range(7,19)
   var dist=randf_range(23,45) if id!=5 else randf_range(32,69)
   var width=randf_range(9,19)
   var depth=randf_range(10,21)
   var tower=g.box(g,palette.pick_random() if id!=3 else wall,0,0,0,width,h+45,depth)
   tower.transform=f.translated_local(Vector3(k*dist,(h-45)*.5,0))
   tower.visibility_range_end=350
   if id==3:
    for n in 3:
     var ledge=g.box(tower,steel,-k*width*.5,-h*.5+22+n*3,0,.51,.26,depth)
     ledge.visibility_range_end=115
     var window=g.box(ledge,glow,-k*.27,.42,0,.042,.36,depth*.87)
     window.visibility_range_end=115
    if i%3==0:
     var pipe=CylinderMesh.new()
     pipe.top_radius=1.12
     pipe.bottom_radius=1.8
     pipe.height=32
     g.part(tower,pipe,steel,Vector3(0,(h+45)*.5+6,0))
    for j in 2:
     var container=g.box(g,freight.pick_random(),0,0,0,3,2.6,9)
     container.transform=f.translated_local(Vector3(k*12,j*2.62+.85,0))
     container.visibility_range_end=140
   else:
    g.box(tower,glow,-k*width*.5,0,depth*.47,.34,h+45,.41)
   if i%3==0:
    var light=g.box(g,steel,0,0,0,.15,7,.15)
    light.transform=f.translated_local(Vector3(k*8.6,3.45,0))
    g.box(light,glow,-k*1.35,3.5,0,2.84,.11,.25)
   if id==1 and i%5==0:
    var board=g.box(g,wall,0,0,0,6,2,.35)
    board.transform=f.translated_local(Vector3(k*12,5,0))
    var label=Label3D.new()
    label.text=["VECTOR","APEX","NOVA","NEON"][i%4]
    label.modulate=Color("ff46ab" if k<0 else "3cfaff")
    label.position.z=.2
    label.font_size=263
    board.add_child(label)
static func passages(g,id):
 var wall=g.mat("384050",.36)
 var light=g.mat("49eeff" if id==1 else "ffcb71",0,true)
 if id==0:
  for j in [71,215,348]:
   var shack=g.box(g,wall,0,0,0,9,4,16)
   shack.transform=g.frame(j*g.length/480).translated_local(Vector3(15,1,0))
   g.box(shack,g.mat("994a36"),0,2.1,0,11,.21,18).rotation.z=-.1
   for slot in [-5,0,5]: g.box(shack,g.mat("261e1e"),-4.51,.25,slot,.08,2.25,3.4)
   g.box(shack,wall,0,4,0,.21,6,.21)
   var sign=g.box(shack,g.mat("873526"),0,6.3,0,6,2,.17)
   var label=Label3D.new()
   label.text="GAS   /   07"
   label.font_size=212
   label.position.z=.1
   sign.add_child(label)
 if id in [1,2,3]:
  for j in range(295,329):
   var f=g.frame(j*g.length/480)
   var slab=g.box(g,wall,0,0,0,20,.75,g.length/480+1.5)
   slab.transform=f.translated_local(Vector3(0,7,0))
   for k in [-1,1]:
    if id!=3 or j%4==0: g.box(slab,wall,k*9,-3.5,0,1,7.5,g.length/480+1.5)
    if j%3==0: g.box(slab,light,k*4,-.44,0,3,.1,.34)
 if id==4:
  var timber=g.mat("986c48")
  for j in range(166,199):
   for t in 5:
    var plank=g.box(g,timber,0,0,0,15,.065,g.length/2400-.04)
    plank.transform=g.frame((j+t*.2)*g.length/480).translated_local(Vector3(0,.008,0))
  for j in [47,183,360]:
   var fall=g.box(g,g.mat("8ed3e9"),0,0,0,1,29,8)
   fall.transform=g.frame(j*g.length/480).translated_local(Vector3(-14,10,0))
   var spray=CPUParticles3D.new()
   fall.add_child(spray)
   spray.amount=340
   spray.position.y=14
   spray.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
   spray.emission_box_extents=Vector3(.75,.2,4)
   spray.lifetime=1.5
   spray.gravity=Vector3.DOWN*30
   spray.mesh=BoxMesh.new()
   spray.mesh.size=Vector3(.24,2.6,.1)
   spray.material_override=g.mat("d6faff",0,true)
static func atmosphere(g,id):
 var weather=CPUParticles3D.new()
 g.add_child(weather)
 weather.amount=650
 weather.lifetime=1.4
 weather.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 weather.emission_box_extents=Vector3(19,8,28)
 weather.gravity=Vector3(-2,-7,0)
 weather.mesh=BoxMesh.new()
 weather.mesh.size=[Vector3(.21,.025,.02),Vector3(.012,.52,.012),Vector3(.065,.065,.065)][mini(id,2)]
 weather.material_override=g.mat(["dcaa65","96aacf","faffff"][mini(id,2)],0,true)
 weather.emitting=false
 return weather

