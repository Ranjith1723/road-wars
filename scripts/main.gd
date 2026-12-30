extends "res://scripts/world.gd"
var sparks=CPUParticles3D.new()
var smoke=CPUParticles3D.new()
var cars=[]
var p
var cam=Camera3D.new()
var ui=preload("res://scripts/ui.gd").new()
var page="home"
var cursor=0
var clock=0.0
var angle=3.78
var view=0
var rank=4
var prize=0
var shake=0.0
var sounds={}
var pedals=preload("res://scripts/pedals.gd").new()
var cfg={layout=0,credits=0,best=0.0,level=0,paint=0,model=0,power=0,difficulty=1,quality=1,resolution=0,music=4,motor=6,effects=7,motion=1}
var colors=["009bff","ff3921","fcca11","a631ff","ebefff"]
var powers=["EMP","SHIELD","REPAIR","SHOCKWAVE","TURBO","GRIP","OIL"]
var oils=[]
var args=OS.get_cmdline_user_args()
var times=[]
var last=0
var controls=["Throttle","Brake","Left","Right","Drift","Nitro","Ability","Reset","Camera"]
var defaults=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_SPACE,KEY_SHIFT,KEY_E,KEY_R,KEY_C]
var keys=defaults.duplicate()
var listening=false
var bench=0
var start=0
var profile="user://driver.cfg"
func save():
 var file=ConfigFile.new()
 for key in cfg: file.set_value("driver",key,cfg[key])
 file.set_value("input","keys",keys)
 file.save(profile)
func _ready():
 get_tree().auto_accept_quit=false
 if "test" in args or "bench" in args or "smoke" in args or "preview" in args: profile="user://test.cfg"
 var file=ConfigFile.new()
 if file.load(profile)==OK:
  for key in cfg:
   var value=file.get_value("driver",key,cfg[key])
   if typeof(value)==typeof(cfg[key]) and value>=0 and value<={layout=3,level=5,paint=4,model=1,power=6,difficulty=2,quality=2,resolution=2,motion=1,music=10,motor=10,effects=10}.get(key,100000000): cfg[key]=value
  var remap=file.get_value("input","keys",defaults)
  if remap is Array and remap.size()==9 and remap.all(func(k): return k is int and k>0): keys=remap
 build()
 add_child(cam)
 add_child(ui)
 ui.game=self
 for i in 4:
  var c=vehicle(colors[i])
  cars.append(c)
  var tor=TorusMesh.new()
  tor.inner_radius=.93
  tor.outer_radius=1
  c.ring=part(self,tor,mat("46ffff",0,true))
  c.ring.visible=false
 p=cars[0]
 for effect in [sparks,smoke]:
  p.node.add_child(effect)
  effect.emitting=false
  effect.position=Vector3(0,.31,1.89)
  effect.amount=42
  effect.lifetime=.46
  effect.direction=Vector3.BACK
  effect.spread=60
  effect.initial_velocity_min=3
  effect.initial_velocity_max=13 if effect==sparks else 5
  effect.gravity=Vector3.UP*2
  effect.one_shot=effect==sparks
  effect.explosiveness=.86 if effect==sparks else 0
  effect.mesh=SphereMesh.new()
  effect.mesh.radius=.04 if effect==sparks else .24
  effect.mesh.height=.15 if effect==sparks else .48
  effect.material_override=mat("ffbd36" if effect==sparks else "dcd4cd42",0,true)
  effect.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 for id in ["motor","music","slide","pulse","hit"]:
  var a=AudioStreamPlayer.new()
  add_child(a)
  sounds[id]=a
  a.stream=load("res://assets/"+id+".wav")
  if DisplayServer.get_name()=="headless": a.volume_db=-80
  elif id in ["motor","music","slide"]:
   a.finished.connect(func(): a.play())
   a.play()
 settings()
 reset()
 if "bench" in args:
  cfg.quality=1 if "medium" in args else 0
  cfg.layout=1 if "wheel" in args else 0
  settings()
 if "bench" in args or "test" in args: go("race")
func settings():
 sun.shadow_enabled=cfg.quality>0
 get_viewport().msaa_3d=[0,1,2][cfg.quality]
 get_window().size=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][cfg.resolution]
 for id in sounds:
  sounds[id].volume_db=linear_to_db(.045*cfg[id if id in cfg else "effects"])
 if p:
  p.paint.albedo_color=Color(colors[cfg.paint])
  p.node.scale=Vector3(1+cfg.model*.075,1+cfg.model*.06,1)
  p.wing.visible=cfg.model==0
func reset():
 for o in oils: o.node.queue_free()
 oils.clear()
 for i in 4:
  var c=cars[i]
  c.merge({s=-20.0+i*6,x=[1.8,-2.0,4.3,-4.6][i],v=0.0,dx=0.0,hp=100.0,nitro=100.0,energy=100.0,cd=0.0,guard=0.0,stun=0.0,boost=0.0,grip=0.0,immune=0.0,gate=0,fx=0.0,done=false},true)
  c.ring.hide()
  pose(c,0,false,false)
 clock=-3.5
 rank=4
func pose(c,dt,boost,brake):
 c.node.transform=frame(c.s).translated_local(Vector3(c.x,.025+sin(c.s*.56)*.014,0))
 c.node.rotate_object_local(Vector3.UP,-c.dx*.023)
 c.node.rotate_object_local(Vector3.BACK,-c.dx*.006)
 if c==p: c.node.scale=Vector3(1+cfg.model*.075,1+cfg.model*.06,1)
 for w in c.wheels: w.rotation.x-=dt*c.v/.358
 for j in c.jets: j.visible=boost
 c.tail.albedo_color=Color("ff5643" if brake else "bd002b")
 c.ring.visible=c.fx>0 or c.guard>0
 c.ring.position=c.node.position+Vector3.UP*.61
 c.ring.scale=Vector3.ONE*(2.7 if c.guard>0 else maxf(.1,22-36*c.fx))
func go(next):
 pedals.set_mode()
 page=next
 cursor=0
 if next in ["race","home"]: reset()
 listening=false
 if next=="resume": page="race"
 if next=="quit": shutdown()
func rows():
 match page:
  "home": return ["BATTLE RACE","SETTINGS","CREDITS","QUIT"]
  "garage": return ["CONTINUE",["APEX   /   STREET","VORTEX   /   MUSCLE"][cfg.model],"PAINT     "+["AZURE","EMBER","GOLD","IRIS","FROST"][cfg.paint],"ABILITY     "+powers[cfg.power],"ENGINE   %d / 5    %s"%[cfg.level,"MAX" if cfg.level==5 else "300 CR"],"BACK"]
  "track": return ["START   /   DUST VALLEY","RIVALS     "+["EASY","NORMAL","HARD"][cfg.difficulty],"BACK"]
  "settings": return ["QUALITY     "+["LOW","MEDIUM","HIGH"][cfg.quality],"DISPLAY     "+["720p","900p","1080p"][cfg.resolution],"MUSIC     "+str(cfg.music),"ENGINE     "+str(cfg.motor),"EFFECTS     "+str(cfg.effects),"MOTION     "+["OFF","ON"][cfg.motion],"CONTROLS","BACK"]
  "controls":
   var options=[]
   for i in 9: options.append(controls[i].to_upper()+"     "+("PRESS KEY" if listening and i==cursor else OS.get_keycode_string(keys[i])))
   return options
  "pause": return ["RESUME","RESTART","MAIN MENU"]
  "results": return ["RACE AGAIN","MAIN MENU"]
  "credits": return ["BACK"]
 return []
func activate(dir=1):
 var target=""
 var key=""
 var limit=0
 match page:
  "home": target=["garage","settings","credits","quit"][cursor]
  "garage":
   target=["track","","","","","home"][cursor]
   key=["","model","paint","power","",""][cursor]
   limit=[0,2,5,7,0,0][cursor]
   if cursor==4 and cfg.credits>=300 and cfg.level<5:
    cfg.level+=1
    cfg.credits-=300
  "track":
   target=["race","","garage"][cursor]
   if cursor==1:
    key="difficulty"
    limit=3
  "settings":
   key=["quality","resolution","music","motor","effects","motion","",""][cursor]
   limit=[3,3,11,11,11,2,0,0][cursor]
   if !key: target="controls" if cursor==6 else "home"
  "controls": listening=true
  "pause": target=["resume","race","home"][cursor]
  "results": target=["race","home"][cursor]
  "credits": target="home"
 if key: cfg[key]=posmod(cfg[key]+dir,limit)
 settings()
 save()
 cue("pulse")
 if target: go(target)
func cycle_controls():
 cfg.layout=(cfg.layout+1)%4
 pedals.set_mode()
 save()
func _input(e):
 if !p: return
 if page=="race" and pedals.event(e,cfg.layout):
  cycle_controls()
  return
 if e is InputEventMouseMotion:
  if listening: return
  if page=="garage" and e.button_mask: angle-=e.relative.x*.01
  var idx=floori((ui.get_local_mouse_position().y-239)/52)
  if e.relative.length()>0 and ui.get_local_mouse_position().x<460 and idx>=0 and idx<rows().size(): cursor=idx
  return
 if !e.is_pressed() or e.is_echo(): return
 var k=e.keycode if e is InputEventKey else 0
 if e is InputEventJoypadButton: k={0:KEY_ENTER,1:KEY_ESCAPE,2:keys[6],3:keys[8],6:KEY_ESCAPE,11:KEY_UP,12:KEY_DOWN}.get(e.button_index,0)
 if listening:
  if k==KEY_ESCAPE: listening=false
  elif k and e is InputEventKey:
   var other=keys.find(k)
   if other>=0: keys[other]=keys[cursor]
   keys[cursor]=k
   listening=false
   save()
  return
 if k==KEY_ESCAPE and page=="controls":
  go("settings")
 elif k==KEY_ESCAPE:
  go("pause" if page=="race" else ("resume" if page=="pause" else "home"))
 elif page=="race":
  if k==KEY_F2: cycle_controls()
  if k==keys[8]: view=(view+1)%5
  if k==keys[7]:
   p.v=0
   p.x=0
   p.dx=0
  if k==keys[6] and clock>=0: cast(p,cfg.power)
 elif rows():
  if k in [KEY_UP,KEY_W]: cursor=posmod(cursor-1,rows().size())
  if k in [KEY_DOWN,KEY_S]: cursor=(cursor+1)%rows().size()
  if k in [KEY_ENTER,KEY_SPACE,KEY_RIGHT,KEY_LEFT]: activate(-1 if k==KEY_LEFT else 1)
  if e is InputEventMouseButton and e.button_index==1 and Rect2(48,239+cursor*52,405,50).has_point(ui.get_local_mouse_position()): activate()
func hurt(c,amount):
 if c.guard>0 or c.immune>0: return
 c.hp=maxf(0,c.hp-amount)
 c.immune=.62
 c.v*=.76
 if c==p:
  sparks.restart()
  shake=.26
  cue("hit")
func cast(c,id):
 if c.cd>0 or c.energy<40 or c.stun>0: return
 c.energy-=40
 c.cd=7
 c.fx=.58
 if c==p: cue("pulse")
 match id:
  1: c.guard=4
  2: c.hp=minf(100,c.hp+32)
  4: c.boost=3
  5: c.grip=6
  6:
   var o=SphereMesh.new()
   var n=part(self,o,mat("160f26",.6))
   n.transform=frame(c.s-4).translated_local(Vector3(c.x,.045,0))
   n.scale=Vector3(4,.02,5)
   oils.append({node=n,s=c.s-4,x=c.x,life=10,owner=c.node})
  _:
   for b in cars:
    if b!=c and b.guard<=0 and absf(b.s-c.s)<(38 if id==0 else 20):
     hurt(b,10 if id==0 else 19)
     b.stun=1.35 if id==0 else .4
     if id==3: b.dx=15 if b.x>c.x else -15
func cue(id):
 if DisplayServer.get_name()!="headless": sounds[id].play()
func held(k): return Input.is_key_pressed(k)
func drive(c,i,dt):
 for key in ["guard","cd","boost","stun","grip","immune","fx"]: c[key]=maxf(0,c[key]-dt)
 c.energy=minf(100,c.energy+dt*4)
 var bend=frame(c.s).basis.z.cross(frame(c.s+23).basis.z).y
 var gas=pedals.cruise or pedals.down(pedals.GAS) or held(keys[0]) or held(KEY_UP) or Input.get_joy_axis(0,5)>.2 or "test" in args or "bench" in args
 var brake=pedals.down(pedals.BRAKE) or held(keys[1]) or held(KEY_DOWN) or Input.get_joy_axis(0,4)>.2
 var steer=float(held(keys[3]) or held(KEY_RIGHT))-float(held(keys[2]) or held(KEY_LEFT))+Input.get_joy_axis(0,0)
 if !i and brake: pedals.cruise=false
 steer=clampf(steer+pedals.axis,-1,1)
 var drift=held(keys[4]) or Input.is_joy_button_pressed(0,0)
 var nitro=held(keys[5]) or Input.is_joy_button_pressed(0,10)
 var cap=65+cfg.model*4+cfg.level
 if i:
  var lane=[0,-3,0,3][i]-bend*6
  cap=50+cfg.difficulty*6+i*2
  for b in cars:
   if b==c: continue
   if b.s>c.s and b.s-c.s<19 and absf(b.x-lane)<2.5: lane=b.x-3 if b.x>0 else b.x+3
   if absf(c.s-b.s)<14 and clock>5: cast(c,[0,1,0,3][i])
  steer=clampf((clampf(lane,-5,5)-c.x)*.45,-1,1)
  gas=true
  brake=c.v>cap-absf(bend)*40+3
  drift=false
  nitro=c.v>38 and absf(bend)<.085 and c.nitro>25
  if c.hp<=0:
   c.hp=65
   c.v=0
   c.stun=2
 var boost=(nitro and c.nitro>1 or c.boost>0) and c.stun<=0
 c.nitro=clampf(c.nitro+dt*(-24 if boost else (14 if drift and c.v>18 else 3)),0,100)
 var health=.69+.0031*c.hp
 var accel=(15 if !i else 11+i)*health
 if brake: c.v=maxf(-13,c.v-dt*(28 if c.v>0 else 9))
 elif gas and c.stun<=0: c.v+=dt*(accel*(1-pow(c.v/cap,2))+(21 if boost else 0))
 else: c.v=move_toward(c.v,0,dt*7)
 c.v=minf(c.v,cap+18)
 if drift: c.v=move_toward(c.v,0,dt*6)
 var slip=bend*c.v*.54 if !i and c.grip<=0 else 0.0
 var aim=steer*minf(absf(c.v)*.6,13-absf(c.v)*.058)*health*(1.46 if drift else 1.0)+slip
 c.dx=lerpf(c.dx,aim,minf(1,dt*(3 if drift else (14 if c.grip>0 else 8))))
 c.x+=dt*c.dx
 if absf(c.x)>6.86:
  c.x=sign(c.x)*6.84
  if absf(c.dx)>3: hurt(c,7)
  c.dx*=-.65
  c.v*=.984
 c.s+=dt*c.v
 if c.s>=length*c.gate/4: c.gate+=1
 if c.gate>=9: c.done=true
 for o in oils:
  if o.owner!=c.node and absf(o.s-c.s)<3 and absf(o.x-c.x)<2.5 and c.guard<=0:
   c.stun=1
   c.dx=12
   o.life=0
 pose(c,dt,boost,brake)
 if !i:
  sounds.motor.pitch_scale=.68+absf(c.v)*.013+fmod(absf(c.v),12)*.052
  smoke.emitting=drift and c.v>12
  sounds.slide.stream_paused=!(drift and c.v>12)
func _physics_process(dt):
 if page!="race": return
 pedals.update(cfg.layout,dt)
 clock+=dt
 if clock<0: return
 for o in oils.duplicate():
  o.life-=dt
  if o.life<=0:
   o.node.queue_free()
   oils.erase(o)
 rank=1
 for i in 4:
  var c=cars[i]
  if !c.done: drive(c,i,dt)
  if i and (c.done or c.s>p.s): rank+=1
  for j in i:
   var b=cars[j]
   if !b.done and !c.done and absf(wrapf(c.s-b.s,-length/2,length/2))<4.4 and absf(b.x-c.x)<2:
    var k=1 if b.x>c.x else -1
    b.dx=k*8
    c.dx=-k*8
    hurt(b,8)
    hurt(c,8)
 if p.done or p.hp<=0:
  prize=(5-rank)*100 if p.done else 0
  cfg.credits+=prize
  if p.done and (!cfg.best or clock<cfg.best): cfg.best=clock
  save()
  go("results")
  if "test" in args:
   print("RESULT ",clock," ",rank," ",prize," ",cars.map(func(c):return [c.s,c.gate,c.hp]))
   shutdown()
func _process(dt):
 ui.queue_redraw()
 sounds.motor.stream_paused=page!="race"
 if page!="race": sounds.slide.stream_paused=true
 if page=="pause": return
 var racing=page=="race"
 if !racing:
  for c in cars: c.ring.hide()
 for c in cars: c.node.visible=racing or c==p
 var f=frame(p.s)
 var target=f*Vector3(p.x,1,0)
 if !racing:
  angle+=dt*.22
  cam.fov=42
  cam.position=target+Vector3(sin(angle)*6.65,1.12,cos(angle)*6.65)
  cam.look_at(target-Vector3.UP*.3)
  cam.h_offset=-1.52
 else:
  cam.h_offset=0
  shake=maxf(0,shake-dt)
  var offset=[Vector3(0,2.64,6.59),Vector3(0,2.1,5),Vector3(0,1.51,-.89),Vector3(4,4,7),Vector3(0,2,-6)][view]
  if clock<0: offset+=Vector3(-clock*.95,-clock*.57,-clock)
  var dest=f*(offset+Vector3(clampf(p.x-p.dx*.06,-6,6),0,0))
  cam.position=cam.position.lerp(dest,1 if clock< -3.3 or view==2 or cam.position.distance_to(dest)>9 else 1-exp(-38*dt))
  cam.position+=Vector3.UP*shake*randf_range(-.45,.45)*cfg.motion
  if view==0:
   var pos=f.affine_inverse()*cam.position
   pos.z=offset.z
   pos.x=clampf(pos.x,-7.1,7.1)
   cam.position=f*pos
  cam.look_at(frame(p.s+(-10 if view==4 else 11))*Vector3(p.x,.21,0))
  if view==0: cam.rotate_object_local(Vector3.BACK,-p.dx*.003*cfg.motion)
  cam.fov=54+cfg.motion*absf(p.v)*.115
 if "preview" in args and Engine.get_process_frames()>=35:
  capture()
  shutdown()
 if "bench" in args:
  bench+=1
  if bench==40:
   clock=0
   start=Time.get_ticks_msec()
  if bench==240: capture()
  if bench==245 and "quick" in args: shutdown()
  if bench>40: times.append(Time.get_ticks_usec()-last)
  last=Time.get_ticks_usec()
  if bench==1240:
   times.sort()
   print("p99 ms ",times[1188]/1000.0)
   print("FPS ",1200000.0/(Time.get_ticks_msec()-start)," ",get_viewport().size)
   shutdown()
func capture():
 var img=get_viewport().get_texture().get_image()
 img.resize(1280,720)
 img.save_png(OS.get_executable_path().get_base_dir()+"/check.png" if OS.has_feature("template") else ProjectSettings.globalize_path("res://builds/check.png"))


func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and pedals: pedals.clear()
 if what==NOTIFICATION_WM_CLOSE_REQUEST: shutdown()
func shutdown():
 set_process(false)
 set_physics_process(false)
 for a in sounds.values():
  a.stream_paused=false
  a.stop()
  a.stream=null
 await get_tree().create_timer(.18,true,false,true).timeout
 get_tree().quit()

