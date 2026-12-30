extends Node3D
var curve=Curve3D.new()
var length=0.0
var sun
func frame(s):
 return curve.sample_baked_with_rotation(fposmod(s,length),true)
func mat(hex,metal=0.0,lit=false):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(hex)
 m.metallic=metal
 m.roughness=.31 if metal else .87
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED if lit else BaseMaterial3D.SHADING_MODE_PER_PIXEL
 return m
func part(parent,mesh,m,p=Vector3.ZERO):
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n
func box(parent,m,x,y,z,w,h,d):
 var b=BoxMesh.new()
 b.size=Vector3(w,h,d)
 return part(parent,b,m,Vector3(x,y,z))
func quad(st,a,b,c,d):
 for i in [0,1,2,0,2,3]:
  st.set_uv([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN][i])
  st.add_vertex([a,b,c,d][i])
func surface():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 return st
func finish(parent,st,m):
 st.generate_normals()
 st.index()
 return part(parent,st.commit(),m)
# Cross-sections follow the windscreen rail, roof crown and rear deck.
func hardtop(parent,paint,glass):
 var shell=surface()
 var windows=surface()
 var rings=[[-.46,1.174,.64,.79],[-.28,1.239,.646,.852],[-.07,1.278,.662,.88],[.2,1.285,.665,.895],[.46,1.261,.659,.92],[.7,1.198,.635,.935],[.96,1.111,.615,.945],[1.23,1.005,.578,.926]]
 var last=[]
 for i in rings.size():
  var r=rings[i]
  var row=[]
  for j in 25:
   var t=(j-12)/12.0
   row.append(Vector3(t*r[2],r[1]-.063*t*t-.025*pow(t,8),r[0]+(.12*t*t if i<2 else 0.0)))
  if last:
   for j in 24:
    var mesh=windows if i>=5 and j>=2 and j<22 else shell
    quad(mesh,last[j],row[j],row[j+1],last[j+1])
   for edge in [0,24]:
    var k=-1 if edge==0 else 1
    var a=last[edge]
    var b=row[edge]
    var low1=Vector3(k*.808,rings[i-1][3]-.045,a.z-(.43 if i==1 else 0.0))
    var low2=Vector3(k*.808,r[3]-.045,b.z)
    if i==1: quad(shell,a,a+Vector3.BACK*.045,low1+Vector3.BACK*.055,low1)
    quad(windows if i<5 else shell,a,b,low2,low1)
  last=row
 finish(parent,shell,paint).layers=2
 finish(parent,windows,glass).layers=2
func vehicle(color):
 var n=Node3D.new()
 add_child(n)
 var model=preload("res://assets/coupe.gltf").instantiate()
 n.add_child(model)
 model.position.y=-.01
 var paint=mat(color,.62)
 paint.clearcoat_enabled=true
 paint.clearcoat=.85
 paint.roughness=.145
 paint.clearcoat_roughness=.085
 var tail=mat("fa182c",0,true)
 var wing=Node3D.new()
 wing.visible=color!="ff3921"
 n.add_child(wing)
 var wheels=[]
 var jets=[]
 var glass=mat("121928",.72)
 glass.roughness=.105
 if color!="fcca11": hardtop(model,paint,glass)
 var rim=mat("989caa",.74)
 var dark=mat("191c24",.36)
 box(wing,dark,0,1.16,1.98,1.97,.047,.24)
 for k in [-1,1]:
  box(wing,dark,k*.6,1.035,1.98,.04,.23,.14)
  box(wing,dark,k*.965,1.17,1.98,.028,.115,.31)
 for obj in model.find_children("*","Node3D"):
  if obj.name in ["wheel_rr","wheel_rl","wheel_fr","wheel_fl"]:
   var axle=Node3D.new()
   n.add_child(axle)
   axle.global_position=obj.global_position
   obj.reparent(axle)
   wheels.append(axle)
  if obj is MeshInstance3D:
   obj.layers=2
   if obj.name in ["brake","wheel","tire"]: obj.material_override=dark
   if obj.name=="body": obj.material_override=paint
   if obj.name=="glass": obj.material_override=glass
   if obj.name=="lights_red": obj.material_override=tail
   if obj.name=="lights": obj.material_override=mat("d7ebff",0,true)
   if obj.name.begins_with("rim_"): obj.material_override=rim
   if obj.name in ["trim","yellow_trim","plastic_gray","grills","leather","blue","centre"]: obj.material_override=dark
 for side in [-1,1]:
  jets.append(part(n,SphereMesh.new(),mat("58eaff",0,true),Vector3(side*.18,.34,2.66)))
  jets.back().scale=Vector3(.37,.13,1.35)
 var shadow=PlaneMesh.new()
 shadow.size=Vector2(3.1,5.95)
 var shade=ShaderMaterial.new()
 shade.shader=preload("res://scripts/contact.gdshader")
 var contact=part(n,shadow,shade,Vector3(0,.035,0))
 contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

 return {node=n,body=model,rim=rim,wheels=wheels,jets=jets,tail=tail,paint=paint,wing=wing}
func woodlands():
 var layers=[[],[]]
 var bush=preload("res://assets/wild_rooibos_bush.gltf").instantiate()
 var shrubs=bush.find_children("*","MeshInstance3D")
 var trunks=surface()
 var bark=mat("69452e")
 for i in (32 if OS.has_feature("web") else 76):
  var origin=randf()*length
  var side=[1,-1].pick_random()
  var density=randf_range(.47,1.01)
  for j in 8:
   var f=frame(origin+randf_range(-20,20))
   var dist=randf_range(11.4,25)
   var base=f*Vector3(side*dist,-.22-(dist-8)*.105,0)
   var h=randf_range(6.0,14.0)*density
   var rot=randf()*TAU
   for k in 2:
    var b=Basis(Vector3.UP,rot+k*PI*.5)
    layers[k].append(Transform3D(b.scaled(Vector3.ONE*h),base+Vector3.UP*h*.48))
    var span=b.x*h*.007
    var top=base+Vector3.UP*h*.55
    quad(trunks,base-span,base+span,top+span*.55,top-span*.55)
   var shrub=part(self,shrubs.pick_random().mesh,null)
   dist=randf_range(9.7,13.9)
   shrub.position=f*Vector3(side*dist,-.06-(dist-8)*.105,0)
   shrub.rotation.y=rot
   shrub.scale=Vector3.ONE*randf_range(1.2,3.2)
   shrub.visibility_range_end=86
   shrub.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 bush.free()
 finish(self,trunks,bark)
 for k in 2:
  var leaf=mat("c4bfad",0,true)
  leaf.albedo_texture=[preload("res://assets/pine0.png"),preload("res://assets/pine1.png")][k]
  leaf.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  leaf.alpha_scissor_threshold=.36
  var plane=QuadMesh.new()
  plane.size=Vector2(.5,1)
  plane.material=leaf
  var cluster=MultiMeshInstance3D.new()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=plane
  mm.instance_count=layers[k].size()
  for j in mm.instance_count: mm.set_instance_transform(j,layers[k][j])
  cluster.multimesh=mm
  add_child(cluster)
func shoulder():
 var pieces=[]
 for scene in [preload("res://assets/quiver_tree_01.gltf"),preload("res://assets/shrub_01.gltf"),preload("res://assets/namaqualand_rocks_01.gltf")]:
  var parent=scene.instantiate()
  for m in parent.find_children("*","MeshInstance3D"): pieces.append(m.mesh)
  parent.free()
 for i in (200 if OS.has_feature("web") else 620):
  var id=randi_range(2,5) if i>=330 else (0 if i<80 else 1)
  var dist=randf_range(13.7,19.5)
  var f=frame(randf()*length)
  var obj=part(self,pieces[id],null)
  obj.transform=f.translated_local(Vector3(dist*[-1,1].pick_random(),-.09-(dist-8)*.105,0))
  obj.rotate_object_local(Vector3.UP,randf()*TAU)
  obj.scale=Vector3.ONE*randf_range(.7,1.7)*[1.4,2.0,6.2][mini(id,2)]
  obj.visibility_range_end=120 if id else 175
  obj.lod_bias=.22
  obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func cliffs():
 var scenes=[preload("res://assets/namaqualand_cliff_01.gltf"),preload("res://assets/namaqualand_cliff_02.gltf")]
 for i in 96:
  for k in [-1,1]:
   if randf()<.43: continue
   var id=randi()%2
   var cliff=scenes[id].instantiate()
   add_child(cliff)
   var f=frame(i*length/96)
   var size=randf_range(1.3,3.1) if id==0 else randf_range(.8,1.6)
   cliff.transform=f.translated_local(Vector3(k*(11+size*3),-4.3,0))
   cliff.rotate_object_local(Vector3.UP,-k*PI/2+randf_range(-.18,.18))
   cliff.scale=Vector3(size,size*randf_range(1.18,1.7),size)
   for m in cliff.find_children("*","MeshInstance3D"):
    m.visibility_range_end=112 if OS.has_feature("web") else 205
    m.lod_bias=.32
const District=preload("res://scripts/district.gd")
var weather
var env
var gates=[]
var shutter
var shortcut=0.0
var launch=0.0
func build(id=0):

 var world=WorldEnvironment.new()
 env=Environment.new()
 world.environment=env
 add_child(world)
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sky=PanoramaSkyMaterial.new()
 sky.panorama=preload("res://assets/sky.hdr")
 sky.energy_multiplier=1.48
 env.sky.sky_material=sky
 env.adjustment_enabled=true
 env.adjustment_saturation=1.13
 env.adjustment_contrast=1.05
 env.fog_enabled=true
 env.fog_light_color=Color("d3c6bd")
 env.fog_density=.00165
 env.fog_sky_affect=.18
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("bbc4ec")
 env.ambient_light_energy=.78
 sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-37,131,0)
 sun.light_color=Color("fff1dd")
 sun.light_energy=1.96
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=72
 if id==0:
  sun.rotation_degrees.x=-27
  sun.light_color=Color("ffdcc2")
 elif id==1:
  sky.energy_multiplier=.034
  sun.light_energy=.36
  sun.light_color=Color("9498ff")
  env.fog_light_color=Color("232446")
  env.ambient_light_color=Color("9393de")
  env.glow_enabled=true
 elif id==2:
  env.fog_light_color=Color("deecff")
  env.fog_density=.005
  sun.light_color=Color("d4ecff")
  sun.light_energy=1.42
 elif id==4:
  env.fog_light_color=Color("82bba2")
  env.fog_density=.003
 for i in 161:
  var a=TAU*i/160
  var r=[210,203,193,210,187,237][id]+[42,25,37,21,31,26][id]*sin([3,4,3,5,4,2][id]*a)+[18,13,14,9,12,16][id]*cos(5*a)
  curve.add_point(Vector3(r*cos(a),[6,2,11,1,5,8][id]*sin(2*a),-r*sin(a)*[1.23,1.15,1.32,1.1,1.16,1.07][id]))
 length=curve.get_baked_length()
 box(self,mat(["c98254","151729","fbffff","54535a","435433","83abc9"][id]),0,-60 if id==5 else -17,0,2000,1,2000)
 weather=District.atmosphere(self,id)
 var asphalt=ShaderMaterial.new()
 asphalt.shader=preload("res://scripts/road.gdshader")
 asphalt.set_shader_parameter("pavement",preload("res://assets/worn_asphaltDiffuse.jpg"))
 asphalt.set_shader_parameter("grain",preload("res://assets/worn_asphaltnor_gl.jpg"))
 asphalt.set_shader_parameter("zone",id)
 var ground=stone(["e1b18a","252034","ffffff","837263","759f55","8395bc"][id])
 if id==2: ground=mat("c6d1ec")
 var mats=[asphalt,ground,mat("fff0c6"),mat("d35229"),mat("98a2af",.46)]
 var batches=[]
 for m in mats: batches.append(surface())
 for i in 480:
  var f=frame(i*length/480)
  var g=frame((i+1)*length/480)
  strip(batches[0],f,g,-8,0,8,0)
  for k in [-1,1]:
   if id!=5: strip(batches[1],f,g,k*8,-.01,k*55,-5)
   strip(batches[2],f,g,k*7,.02,k*7.17,.02)
   if i%3==0: strip(batches[2],f,g,k*2.5,.02,k*2.62,.02)
   strip(batches[2+i%2],f,g,k*7.3,.02,k*8,.02)
   strip(batches[4],f,g,k*8,.39,k*7.93,.51)
   strip(batches[4],f,g,k*7.93,.51,k*8,.63)
   strip(batches[4],f,g,k*8,.63,k*7.93,.76)
   strip(batches[4],f,g,k*7.93,.76,k*8,.86)
   for a in [0,.5]:
    qpost(batches[4],f,g,k,a)
   strip(batches[4],f,g,k*8,.86,k*8.16,.86)
   if i%12==0:
    var pole=box(self,mats[4],0,0,0,.18,4,.18)
    pole.transform=f.translated_local(Vector3(k*8.4,2,0))
    box(pole,mats[3],0,1.2,0,.9,2,.14)
    for j in 2: box(pole,mats[2],0,.9+j*.52,.08,.89,.16,.05).rotation.z=.4*k
  if i%120==0:
   var sign=box(self,mats[4],0,0,0,17,1.65,.5)
   sign.transform=f.translated_local(Vector3(0,6,0))
   for k in [-1,1]: box(sign,mats[4],k*8,-3,0,.39,6,.39)
   var label=Label3D.new()
   sign.add_child(label)
   label.position.z=.27
   label.font_size=180
   label.text="///   ROAD WARS    •    "+("FINISH" if !i else "GATE 0"+str(i/120))
   label.modulate=Color("ffb330")
 for i in mats.size(): finish(self,batches[i],mats[i])
 var bounce=ReflectionProbe.new()
 bounce.size=Vector3(840,100,840)
 bounce.max_distance=160
 bounce.intensity=.91
 bounce.position=frame(50).origin+Vector3.UP*2
 bounce.origin_offset=Vector3.ZERO
 bounce.cull_mask=1
 if OS.has_feature("web"): bounce.free()
 else: add_child(bounce)
 seed(4321)
 District.passages(self,id)
 shortcut=length*.32
 launch=length*.74
 var amber=mat("ff951c",0,true)
 for fraction in [.22,.58,.85]:
  var obstacle=box(self,mat("222938"),0,0,0,3.3,1.08,.72)
  for i in range(-3,4): box(obstacle,amber,i*.44,0,.37,.22,1,.04).rotation.z=-.28
  gates.append({node=obstacle,s=fraction*length,x=0.0})
 shutter=box(self,mat("222935"),0,0,0,7.8,1.14,.6)
 for i in range(-8,9): box(shutter,amber,i*.432,0,.318,.21,1.1,.066).rotation.z=-.4
 for x in [-8,0]:
  var support=box(self,mats[4],0,0,0,.19,6,.31)
  support.transform=frame(shortcut-22).translated_local(Vector3(x,3,0))
 var fork=surface()
 for i in range(46):
  var f=frame(shortcut-23+i)
  var g=frame(shortcut-22+i)
  strip(fork,f,g,0,.03,0,.7)
  strip(fork,f,g,-.14,.7,.14,.7)
  if i%6==0: box(self,amber,0,0,0,.28,.86,.45).transform=f.translated_local(Vector3(0,.43,0))
 finish(self,fork,mats[4])
 if id==5:
  for i in 14:
   var step=box(self,mat("637491"),0,0,0,15,.25,1.15)
   step.transform=frame(launch-14+i).translated_local(Vector3(0,.135*i,0))
   step.rotate_object_local(Vector3.RIGHT,.135)
 if id in [1,3,5]:
  District.city(self,id)
  return
 cliffs()
 shoulder()
 for i in range(0,86,3 if OS.has_feature("web") else 1):
  var f=frame(i*length/86)
  for k in [-1,1]:
   var mountain=preload("res://assets/namaqualand_cliff_02.gltf").instantiate()
   add_child(mountain)
   mountain.transform=f.translated_local(Vector3(k*randf_range(51,72),-13,0))
   mountain.rotate_object_local(Vector3.UP,-k*PI/2+randf_range(-.24,.24))
   mountain.scale=Vector3(randf_range(2.1,3.4),randf_range(2,6),3.8)
   for m in mountain.find_children("*","MeshInstance3D"):
    m.lod_bias=.085
    m.visibility_range_end=300
    m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 woodlands()
 if id==4: woodlands()
 if id==2:
  var frost=mat("e2edff")
  for mesh in find_children("drone_rock*","MeshInstance3D",true,false):
   mesh.material_override=frost
func stone(color):
 var m=mat(color)
 m.albedo_texture=load("res://assets/quarry_wallDiffuse.jpg")
 m.normal_enabled=true
 m.normal_texture=load("res://assets/quarry_wallnor_gl.jpg")
 m.uv1_triplanar=true
 m.uv1_scale=Vector3(.08,.11,.08)
 return m
func qpost(st,f,g,k,a):
 var p=f.interpolate_with(g,a)
 quad(st,p*Vector3(8.08*k,-.1,0),p*Vector3(8.08*k,.85,0),p*Vector3(8.08*k,.85,.17),p*Vector3(8.08*k,-.1,.17))
func strip(st,f,g,x,y,u,v):
 var a=Vector3(x,y,0)
 var b=Vector3(u,v,0)
 quad(st,f*a,f*b,g*b,g*a)


