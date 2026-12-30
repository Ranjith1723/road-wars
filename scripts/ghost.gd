extends RefCounted
var path=""
var samples=PackedVector3Array()
var record=PackedVector3Array()
var best=0.0
var car
func reset(g):
 path=g.profile+"."+str(g.cfg.track)+".ghost"
 samples.clear()
 record.clear()
 best=0
 if FileAccess.file_exists(path):
  var f=FileAccess.open(path,FileAccess.READ)
  if f:
   var data=f.get_var(false)
   if data is Array and data.size()==2 and data[0] is float and data[0]>0 and data[1] is PackedVector3Array and data[1].size()>2:
    best=data[0]
    samples=data[1]
 if car==null:
  car=preload("res://assets/coupe.gltf").instantiate()
  g.add_child(car)
  var m=g.mat("43ddff49",0,true)
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  for mesh in car.find_children("*","MeshInstance3D"):
   mesh.material_override=m
   mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 car.hide()
func tick(g):
 if record.size()<24000 and (record.is_empty() or g.clock-record[-1].x>=.095):
  record.append(Vector3(g.clock,g.p.s,g.p.x))
 if samples.size()<2 or g.clock>best:
  car.hide()
  return
 var idx=clampi(samples.bsearch(Vector3(g.clock,0,0)),1,samples.size()-1)
 var a=samples[idx-1]
 var b=samples[idx]
 var v=a.lerp(b,clampf((g.clock-a.x)/maxf(.001,b.x-a.x),0,1))
 car.transform=g.frame(v.y).translated_local(Vector3(v.z,.04,0))
 car.visible=true
func finish(g):
 if g.p.done and (best==0 or g.clock<best):
  record.append(Vector3(g.clock,g.p.s,g.p.x))
  var f=FileAccess.open(path,FileAccess.WRITE)
  if f:
   f.store_var([g.clock,record])
   best=g.clock

