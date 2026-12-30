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
const Dynamics=preload("res://scripts/handling.gd")
const Rivals=preload("res://scripts/opponents.gd")
const MODES=["BATTLE RACE","TIME ATTACK","SURVIVAL ARENA","ESCAPE","CAREER"]
const TRACKS=["DUST VALLEY","NEON DISTRICT","FROZEN EDGE","IRON DISTRICT","WILD TERRITORY","SKYLINE CIRCUIT"]
var studio=preload("res://scripts/studio.gd").new()
var splash=1.35
var transition=0.0
var course
var loaded=-1
var warning=""
var storm=false
var shut=false
var gate_height=5.2
var mode=0
var won=false
var note=""
var arena=preload("res://scripts/arena.gd").new()
var ghost=preload("res://scripts/ghost.gd").new()
var cfg={track=0,cup=0,armour=0,tyres=0,tank=0,spring=0,impact=2,spoiler=1,rims=0,layout=0,credits=0,best=0.0,level=0,paint=0,model=0,power=0,difficulty=1,quality=1,resolution=0,music=4,motor=6,effects=7,motion=1}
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
 if pedals.handheld: cfg.quality=0
 if "test" in args or "bench" in args or "smoke" in args or "preview" in args: profile="user://test.cfg"
 var file=ConfigFile.new()
 if file.load(profile)==OK:
  for key in cfg:
   var value=file.get_value("driver",key,cfg[key])
   if typeof(value)==typeof(cfg[key]) and value>=0 and value<={track=5,cup=6,armour=3,tyres=3,tank=3,spring=3,impact=3,spoiler=1,rims=2,layout=3,level=5,paint=4,model=5,power=6,difficulty=2,quality=2,resolution=2,motion=1,music=10,motor=10,effects=10}.get(key,100000000): cfg[key]=value
  var remap=file.get_value("input","keys",defaults)
  if remap is Array and remap.size()==9 and remap.all(func(k): return k is int and k>0): keys=remap
 load_track()
 add_child(studio)
 studio.build(self)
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
 for id in ["motor","music","slide","pulse","hit","shift","boost","wind","win","loss","rain"]:
  var a=AudioStreamPlayer.new()
  if OS.has_feature("web"): a.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
  add_child(a)
  sounds[id]=a
  a.stream=load("res://assets/"+id+".wav")
  if DisplayServer.get_name()=="headless": a.volume_db=-80
  elif id in ["motor","music","slide","wind","rain"]:
   a.finished.connect(func(): a.play())
   a.play()
 settings()
 reset()
 if args or DisplayServer.get_name()=="headless": splash=0
 if "bench" in args:
  cfg.track=0
  for i in 6:
   if ("track"+str(i)) in args: cfg.track=i
  cfg.quality=1 if "medium" in args else 0
  cfg.layout=1 if "wheel" in args else 0
  settings()
 if "bench" in args or "test" in args: go("race")
func load_track():
 if loaded==cfg.track: return
 if course:
  remove_child(course)
  course.queue_free()
 loaded=cfg.track
 course=load("res://scripts/world.gd").new()
 add_child(course)
 course.build(loaded)
 length=course.length
 curve=course.curve
 sun=course.sun
 sun.shadow_enabled=cfg.quality>0
 update_course(0)
func update_course(t):
 warning=""
 var storm_now=loaded==0 and fmod(t,36)>22 and fmod(t,36)<32
 storm=storm_now
 if loaded==0: course.env.fog_density=lerpf(course.env.fog_density,.008 if storm else .00165,.025)
 course.weather.emitting=page=="race" and mode!=2 and (storm or loaded in [1,2])
 if p: course.weather.position=frame(p.s+12).origin+Vector3.UP*7
 for i in course.gates.size():
  var gate=course.gates[i]
  gate.x=[-4.5,4.5,-4.5][i]+sin(t*.86+i)*1.45
  gate.node.transform=frame(gate.s).translated_local(Vector3(gate.x,.54,0))
  if p and fposmod(gate.s-p.s,length)<135: warning="BARRIER   /   KEEP "+("RIGHT" if gate.x<0 else "LEFT")
 var locked=false
 for c in cars:
  if !c.has("s") or c.done or (mode==1 and c!=p): continue
  var distance=wrapf(course.shortcut-22-c.s,-length*.5,length*.5)
  if distance> -8 and distance<145: locked=true
 if !locked: shut=fmod(t+loaded*4,19)>12
 gate_height=move_toward(gate_height,.57 if shut else 5.2,.135)
 course.shutter.transform=frame(course.shortcut-22).translated_local(Vector3(-4,gate_height,0))
 if p:
  if fposmod(course.shortcut-23-p.s,length)<128: warning="CUT CLOSED   /   KEEP RIGHT" if shut else "SPLIT   /   LEFT CUT   •   RIGHT SAFE"
  if loaded==5 and fposmod(course.launch-p.s,length)<112: warning="JUMP AHEAD"
  if storm and !warning: warning="DUST STORM"
func settings():
 sun.shadow_enabled=cfg.quality>0
 get_viewport().msaa_3d=[0,1,2][cfg.quality]
 if !pedals.handheld: get_window().size=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][cfg.resolution]
 for id in sounds:
  sounds[id].volume_db=linear_to_db(.045*cfg["music" if id in ["win","loss"] else (id if id in cfg else "effects")])
 if p:
  p.paint.albedo_color=Color(colors[cfg.paint])
  p.node.scale=Vector3(1+[0,.075,0,.025,.068,0][cfg.model],1+[0,.06,0,.15,.12,0][cfg.model],1)
  p.wing.visible=bool(cfg.spoiler)
  p.rim.albedo_color=Color(["989caa","20202c","efb443"][cfg.rims])
func reset():
 note=""
 shut=false
 gate_height=5.2
 won=false
 if ghost.car: ghost.car.hide()
 if arena.stage: arena.stage.hide()
 if page=="race":
  if mode==1: ghost.reset(self)
  if mode==2:
   if !arena.stage: arena.build(self)
   arena.stage.show()
   arena.radius=49
   arena.ring.scale=Vector3(49,1,49)
 for o in oils: o.node.queue_free()
 oils.clear()
 for i in 4:
  var c=cars[i]
  c.merge({s=-20.0+i*6,x=[1.8,-2.0,4.3,-4.6][i],v=0.0,dx=0.0,hp=100.0,nitro=100.0,energy=100.0,cd=0.0,guard=0.0,stun=0.0,boost=0.0,grip=0.0,immune=0.0,gate=0,fx=0.0,done=false},true)
  Dynamics.configure(c,cfg.model if !i else [0,1,0,2][i],cfg if !i else {level=0,tyres=0,spring=0,tank=0,armour=0})
  c.height=0.0
  c.vy=0.0
  c.route=0
  c.style=posmod(i-1+cfg.difficulty*2+loaded,5)
  if mode==3 and i: c.s=-22-i*5
  c.ring.hide()
  c.node.show()
  pose(c,0,false,false)
  if mode==2 and page=="race": arena.place(c,i)
  if mode==1 and i and page=="race": c.node.hide()
 update_course(0)
 clock=-3.5
 rank=4
func pose(c,dt,boost,brake):
 c.node.transform=frame(c.s).translated_local(Vector3(c.x,.025+c.height,0))
 c.node.rotate_object_local(Vector3.UP,c.yaw)
 c.body.position.y=c.travel-.01
 c.body.rotation=Vector3(c.pitch,0,c.roll)
 c.wing.rotation=c.body.rotation
 c.wing.position.y=c.travel
 if c==p: c.node.scale=Vector3(1+[0,.075,0,.025,.068,0][cfg.model],1+[0,.06,0,.15,.12,0][cfg.model],1)
 for w in c.wheels: w.rotation.x-=dt*c.v/.358
 for j in c.jets: j.visible=boost
 c.tail.albedo_color=Color("ff5643" if brake else "bd002b")
 c.ring.visible=c.fx>0 or c.guard>0
 c.ring.position=c.node.position+Vector3.UP*.61
 c.ring.scale=Vector3.ONE*(2.7 if c.guard>0 else maxf(.1,22-36*c.fx))
func go(next):
 transition=.18
 splash=0
 studio.visible=next in ["garage","tune"]
 pedals.set_mode()
 page=next
 cursor=0
 if next in ["results","home"] and ghost.car: ghost.car.hide()
 if next=="results":
  smoke.emitting=false
  for jet in p.jets: jet.hide()
 if next=="results":
  cue("win" if won else "loss")
 elif next!="resume":
  sounds.win.stop()
  sounds.loss.stop()
 if next=="home": mode=0

 if next=="race": view=0
 if next in ["garage","tune"]: angle=3.93
 if next in ["race","home","track","garage"]:
  load_track()
  reset()
 if next!="race": course.weather.emitting=false
 if next=="results" and arena.stage and mode!=2: arena.stage.hide()
 listening=false
 if next=="resume": page="race"
 if next=="quit": shutdown()
func rows():
 match page:
  "home": return ["BATTLE RACE","GAME MODES","SETTINGS","CREDITS","STEERING   /   "+pedals.MODES[cfg.layout] if pedals.handheld else "QUIT"]
  "modes": return MODES+["BACK"]
  "career": return ["ENTER  /  "+TRACKS[mini(5,cfg.cup)],"BACK"]
  "tune": return ["RIMS    "+["SILVER","GRAPHITE","GOLD"][cfg.rims],"WING    "+["OFF","ON"][cfg.spoiler],"TYRES      %d / 3"%cfg.tyres,"SPRINGS      %d / 3"%cfg.spring,"ARMOUR      %d / 3"%cfg.armour,"NITRO      %d / 3"%cfg.tank,"BACK"]
  "access": return ["CAMERA MOTION   "+["OFF","ON"][cfg.motion],"SHAKE   "+["OFF","LOW","MEDIUM","HIGH"][cfg.impact],"BACK"]
  "garage": return ["CONTINUE",Dynamics.NAMES[cfg.model],"PAINT     "+["AZURE","EMBER","GOLD","IRIS","FROST"][cfg.paint],"ABILITY     "+powers[cfg.power],"ENGINE   %d / 5    %s"%[cfg.level,"MAX" if cfg.level==5 else "300 CR"],"CUSTOMIZE","BACK"]
  "track":
   var items=["START   /   "+MODES[mode]]
   if mode not in [2,4]: items.append(TRACKS[cfg.track])
   if mode!=1: items.append("RIVALS     "+["EASY","NORMAL","HARD"][cfg.difficulty])
   items.append("BACK")
   return items
  "settings": return ["QUALITY     "+["LOW","MEDIUM","HIGH"][cfg.quality],"STEERING   "+pedals.MODES[cfg.layout] if pedals.handheld else "DISPLAY     "+["720p","900p","1080p"][cfg.resolution],"MUSIC     "+str(cfg.music),"ENGINE     "+str(cfg.motor),"EFFECTS     "+str(cfg.effects),"ACCESSIBILITY","HOW TO DRIVE" if pedals.handheld else "CONTROLS","BACK"]
  "controls":
   if pedals.handheld: return ["BACK"]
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
  "home":
   if pedals.handheld and cursor==4:
    cycle_controls()
    return
   target=["garage","modes","settings","credits","quit"][cursor]
  "modes":
   if cursor==5: target="home"
   else:
    mode=cursor
    target="career" if mode==4 else "garage"
  "career":
   if !cursor:
    cfg.track=mini(5,cfg.cup)
    cfg.model=mini(cfg.model,mini(5,cfg.cup))
    target="garage"
   else: target="modes"
  "access":
   key=["motion","impact",""][cursor]
   limit=[2,4,0][cursor]
   if !key: target="settings"
  "tune":
   if cursor==6: target="garage"
   elif cursor<2:
    key=["rims","spoiler"][cursor]
    limit=[3,2][cursor]
   else:
    var upgrade=["tyres","spring","armour","tank"][cursor-2]
    if cfg[upgrade]<3 and cfg.credits>=200:
     cfg[upgrade]+=1
     cfg.credits-=200
  "garage":
   target=["track","","","","","tune","home"][cursor]
   key=["","model","paint","power","","",""][cursor]
   limit=[0,mini(6,cfg.cup+1) if mode==4 else 6,5,7,0,0,0][cursor]
   if cursor==4 and cfg.credits>=300 and cfg.level<5:
    cfg.level+=1
    cfg.credits-=300
  "track":
   target="race" if cursor==0 else ("garage" if cursor==rows().size()-1 else "")
   if cursor==1 and mode not in [2,4]:
    key="track"
    limit=6
   if cursor==(1 if mode in [2,4] else 2) and mode!=1:
    key="difficulty"
    limit=3
  "settings":
   if pedals.handheld and cursor==1:
    cycle_controls()
    return
   key=["quality","resolution","music","motor","effects","","",""][cursor]
   limit=[3,3,11,11,11,2,0,0][cursor]
   if !key: target=["access","controls","home"][cursor-5]
  "controls":
   if pedals.handheld: target="settings"
   else: listening=true
  "pause": target=["resume","race","home"][cursor]
  "results": target=["race","home"][cursor]
  "credits": target="home"
 if key: cfg[key]=posmod(cfg[key]+dir,limit)
 if key=="track":
  if DisplayServer.get_name()!="headless":
   page="loading"
   await RenderingServer.frame_post_draw
   if page!="loading": return
   page="track"
  load_track()
  reset()
 settings()
 save()
 cue("pulse")
 if target=="race" and DisplayServer.get_name()!="headless":
  page="loading"
  await RenderingServer.frame_post_draw
  if page!="loading": return
 if target: go(target)
func cycle_controls():
 cfg.layout=(cfg.layout+1)%(3 if pedals.handheld else 4)
 pedals.set_mode()
 save()
func _input(e):
 if !p: return
 if splash>0 and e.is_pressed():
  splash=0
  return
 if page=="race" and pedals.handheld:
  var button=pedals.action(e)
  if button==pedals.PAUSE:
   go("pause")
   return
  if button==pedals.VIEW:
   view=(view+1)%5
   return
  if button==pedals.RESET:
   recover()
   return
  if button==pedals.CAL and cfg.layout==2:
   pedals.calibrate()
   return
  if button==pedals.POWER and clock>=0:
   cast(p,cfg.power)
   return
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
 if e is InputEventJoypadButton: k={0:KEY_ENTER,1:KEY_ESCAPE,2:keys[6],3:keys[8],4:keys[7],6:KEY_ESCAPE,11:KEY_UP,12:KEY_DOWN}.get(e.button_index,0)
 if listening:
  if k==KEY_ESCAPE: listening=false
  elif k and e is InputEventKey:
   var other=keys.find(k)
   if other>=0: keys[other]=keys[cursor]
   keys[cursor]=k
   listening=false
   save()
  return
 if k==KEY_ESCAPE and page in ["access","controls"]:
  go("settings")
 elif k==KEY_ESCAPE:
  go("pause" if page=="race" else ("resume" if page=="pause" else "home"))
 elif page=="race":
  if k==KEY_F2: cycle_controls()
  if k==keys[8]: view=(view+1)%5
  if k==keys[7]: recover()
  if k==keys[6] and clock>=0: cast(p,cfg.power)
 elif rows():
  if k in [KEY_UP,KEY_W]: cursor=posmod(cursor-1,rows().size())
  if k in [KEY_DOWN,KEY_S]: cursor=(cursor+1)%rows().size()
  if k in [KEY_ENTER,KEY_SPACE,KEY_RIGHT,KEY_LEFT]: activate(-1 if k==KEY_LEFT else 1)
  if e is InputEventMouseButton and e.button_index==1:
   var row=floori((e.position.y-239)/52)
   if e.position.x>=48 and e.position.x<=453 and row>=0 and row<rows().size():
    cursor=row
    activate()
func recover():
 p.v=0
 p.x=0
 p.dx=0
 p.yaw=0
 p.stun=0
 p.immune=0
 if mode==2:
  p.heading=atan2(p.pos.x,p.pos.z)
  p.immune=0
func hurt(c,amount):
 if c.guard>0 or c.immune>0: return
 c.hp=maxf(0,c.hp-amount/c.armour)
 c.immune=.62
 c.v*=1-.24*clampf(1330.0/c.mass,.6,1.15)
 if c==p:
  sparks.restart()
  shake=.26
  cue("hit")
func cast(c,id):
 if mode==1 or c.done or c.hp<=0: return
 if c.cd>0 or c.energy<40 or c.stun>0: return
 c.energy-=40
 c.cd=7
 c.fx=.58
 c.ring.material_override.albedo_color=Color(["67f4ff","519aff","75ff85","ffaa31","ff5933","ffe281","bd73ff"][id])
 if c==p:
  sounds.pulse.pitch_scale=.72+id*.115
  cue("pulse")
 match id:
  1: c.guard=4
  2: c.hp=minf(100,c.hp+32)
  4: c.boost=3
  5: c.grip=6
  6:
   var o=SphereMesh.new()
   var n=part(self,o,mat("160f26",.6))
   n.transform=frame(c.s-4).translated_local(Vector3(c.x,.045,0))
   if mode==2: n.position=c.pos+c.node.basis.z*4+Vector3.UP*.04
   n.scale=Vector3(4,.02,5)
   oils.append({node=n,s=c.s-4,x=c.x,life=10,owner=c.node})
  _:
   for b in cars:
    if b!=c and !b.done and b.guard<=0 and b.node.position.distance_to(c.node.position)<(38 if id==0 else 20):
     hurt(b,10 if id==0 else 19)
     b.stun=1.35 if id==0 else .4
     if id==3:
      b.dx=15 if b.x>c.x else -15
      if mode==2: b.pos+=(b.pos-c.pos).normalized()*4
func cue(id):
 if DisplayServer.get_name()!="headless": sounds[id].play()
func held(k): return Input.is_key_pressed(k)
func near_gate(c):
 for gate in course.gates:
  if fposmod(gate.s-c.s,length)<80: return true
 return false
func timers(c,dt):
 for key in ["guard","cd","boost","stun","grip","immune","fx"]: c[key]=maxf(0,c[key]-dt)
 c.energy=minf(c.cell,c.energy+dt*4)
func drive(c,i,dt):
 timers(c,dt)
 var bend=frame(c.s).basis.z.cross(frame(c.s+23).basis.z).y
 var gas=pedals.cruise or pedals.down(pedals.GAS) or held(keys[0]) or held(KEY_UP) or Input.get_joy_axis(0,5)>.2 or "test" in args or "bench" in args
 var brake=pedals.down(pedals.BRAKE) or held(keys[1]) or held(KEY_DOWN) or Input.get_joy_axis(0,4)>.2
 var steer=float(held(keys[3]) or held(KEY_RIGHT))-float(held(keys[2]) or held(KEY_LEFT))+Input.get_joy_axis(0,0)
 if !i and brake: pedals.cruise=false
 steer=clampf(steer+pedals.axis,-1,1)
 var drift=pedals.down(pedals.DRIFT) or held(keys[4]) or Input.is_joy_button_pressed(0,0)
 var nitro=pedals.down(pedals.NITRO) or held(keys[5]) or Input.is_joy_button_pressed(0,10)
 var friction=[1.,.87,.62,1.,.77,1.][loaded]
 if absf(c.x)>6.1 or storm: friction*=.78
 var along=fposmod(c.s,length)
 var split=along-course.shortcut
 if absf(split)<24 and c.x<0: friction*=.83
 if i:
  var plan=Rivals.plan(self,c,i,bend,friction)
  steer=plan[0]
  gas=plan[1]
  brake=plan[2]
  nitro=plan[3]
  if mode==3:
   var gap=p.s-c.s
   if absf(split)>100 and !near_gate(c): steer=clampf((p.x-c.x)*.5-c.dx*.04,-1,1)
   brake=gap< -8
   gas=!brake
   nitro=gap>21 and absf(bend)<.16
  drift=false
  if c.hp<=0:
   c.hp=65
   c.v=0
   c.stun=2
 var prior=c.gear
 var was_lit=c.lit
 Dynamics.step(c,dt,gas,brake,steer,drift,nitro,bend,friction)
 if !i:
  if prior!=c.gear: cue("shift")
  if !was_lit and c.lit: cue("boost")
 if absf(c.x)>6.86:
  c.x=sign(c.x)*6.84
  if absf(c.dx)>3: hurt(c,7)
  c.dx*=-.65
  c.v*=.984
 var factor=1.
 if absf(split)<24:
  if !c.route:
   if shut and c.x<0 and c.v>=0:
    hurt(c,12)
    c.dx=15
    c.v=-5
    c.s=course.shortcut-25+floorf(c.s/length)*length
   else: c.route=-1 if c.x<0 else 1
   if absf(c.x)<.95: hurt(c,6)
  if c.route and c.x*c.route<1.04:
   c.x=c.route*1.05
   c.dx=c.route*absf(c.dx)*.35
  if c.route<0: factor=1.14
 else: c.route=0
 for gate in course.gates:
  if absf(along-gate.s)<2.7 and absf(c.x-gate.x)<2.52 and c.height<1:
   hurt(c,11)
   c.dx=8 if gate.x<0 else -8
 if loaded==5:
  var ramp=along-course.launch
  if ramp>=-14 and ramp<0 and c.v>0:
   c.height=.135*(ramp+14)
   c.vy=c.v*.15
  else:
   c.vy-=dt*21
   c.height=maxf(0,c.height+c.vy*dt)
   if c.height==0: c.vy=0
 c.s+=dt*c.v*factor
 if c.s>=length*c.gate/4: c.gate+=1
 if c.gate>=(5 if mode==3 else 9): c.done=true
 for o in oils:
  if o.owner!=c.node and absf(o.s-c.s)<3 and absf(o.x-c.x)<2.5 and c.guard<=0:
   c.stun=1
   c.dx=12
   o.life=0
 pose(c,dt,c.lit,brake)
 if !i:
  sounds.motor.pitch_scale=.58+c.rpm*1.38
  smoke.emitting=drift and c.v>12
  sounds.slide.stream_paused=!(drift and c.v>12)
func _physics_process(dt):
 if page!="race": return
 pedals.update(cfg.layout,dt)
 clock+=dt
 if clock<0: return
 if mode!=2: update_course(clock)
 for o in oils.duplicate():
  o.life-=dt
  if o.life<=0:
   o.node.queue_free()
   oils.erase(o)
 if mode==2:
  arena.tick(self,dt)
  return
 if mode==1: ghost.tick(self)
 rank=1
 for i in (1 if mode==1 else 4):
  var c=cars[i]
  if !c.done: drive(c,i,dt)
  elif i: c.node.hide()
  if i and (c.done or c.s>p.s): rank+=1
  for j in i:
   var b=cars[j]
   if !b.done and !c.done and absf(wrapf(c.s-b.s,-length/2,length/2))<4.4 and absf(b.x-c.x)<2:
    var k=1 if b.x>c.x else -1
    b.dx=k*8*c.mass/b.mass
    c.dx=-k*8*b.mass/c.mass
    hurt(b,8)
    hurt(c,8)
 if p.done or p.hp<=0 or (mode==3 and clock>52): finish_race()
func finish_race():
 won=p.done and rank==1 and p.hp>0
 if mode==1:
  won=p.done and (ghost.best==0 or clock<ghost.best)
  ghost.finish(self)
  note="BEST    %.2f SEC"%ghost.best
 elif mode==3:
  won=p.done and p.hp>0 and clock<=52
  note="ESCAPED" if won else "INTERCEPTED"
 elif mode==4:
  if won and cfg.cup==cfg.track: cfg.cup=mini(6,cfg.cup+1)
  note="CHAMPION" if cfg.cup==6 else "CUPS     %d / 6"%cfg.cup
 prize=(400 if won else (100 if p.done else 0)) if mode in [1,2,3] else ((5-rank)*100 if p.done else 0)
 cfg.credits+=prize
 if mode==0 and cfg.track==0 and p.done and (!cfg.best or clock<cfg.best): cfg.best=clock
 save()
 go("results")
 if "test" in args:
  print("RESULT ",clock," ",rank," ",prize," ",cars.map(func(c):return [c.s,c.gate,c.hp]))
  shutdown()
func _process(dt):
 ui.queue_redraw()
 sounds.music.stream_paused=page=="results"
 sounds.rain.stream_paused=page!="race" or loaded!=1 or mode==2
 sounds.wind.stream_paused=page!="race"
 sounds.wind.volume_db=linear_to_db(cfg.effects*(.015*absf(p.v)/60+(.029 if storm else 0.0)))
 sounds.motor.stream_paused=page!="race"
 if page!="race": sounds.slide.stream_paused=true
 splash=maxf(0,splash-dt)
 transition=maxf(0,transition-dt)
 if page=="pause": return
 var racing=page=="race"
 if !racing:
  for c in cars: c.ring.hide()
 for c in cars: c.node.visible=(racing and mode!=1 and !c.done) or c==p
 var f=frame(p.s)
 if mode==2 and (racing or page=="results"):
  f=p.node.transform
 var target=f*Vector3(p.x if mode!=2 else 0,1,0)
 if !racing:
  if studio.visible:
   p.node.transform=Transform3D(Basis.IDENTITY,studio.position+Vector3.UP*.022)
   p.node.scale=Vector3(1+[0,.075,0,.025,.068,0][cfg.model],1+[0,.06,0,.15,.12,0][cfg.model],1)
   target=studio.position+Vector3.UP
  angle+=dt*.22
  cam.fov=42
  cam.position=target+Vector3(sin(angle)*6.65,1.12,cos(angle)*6.65)
  cam.look_at(target-Vector3.UP*.3)
  cam.h_offset=-1.52
  if page=="results" and mode!=2:
   cam.position=target+f.basis*Vector3(-signf(p.x)*3,1.7,6)
   cam.look_at(target-Vector3.UP*.35)
 else:
  cam.h_offset=0
  shake=maxf(0,shake-dt)
  var offset=[Vector3(0,2.64,6.59),Vector3(0,2.1,5),Vector3(0,1.51,-.89),Vector3(4,4,7),Vector3(0,2,-6)][view]
  if clock<0: offset+=Vector3(-clock*.95,-clock*.57,-clock)
  var dest=f*(offset+Vector3(clampf(p.x-p.dx*.075-p.yaw*.85,-6,6),0,0))
  cam.position=cam.position.lerp(dest,1 if clock< -3.3 or view==2 or cam.position.distance_to(dest)>9 else 1-exp(-38*dt))
  if mode!=2: cam.position.y=maxf(cam.position.y,f.origin.y+offset.y+p.height)
  cam.position+=Vector3.UP*shake*randf_range(-.45,.45)*cfg.impact*.5
  if view!=2:
   var pos=f.affine_inverse()*cam.position
   if view==0: pos.z=offset.z
   if mode==2:
    var d=cam.position-arena.CENTER
    if Vector2(d.x,d.z).length()>49: pos.y=4.4
   elif absf(fposmod(p.s,length)-course.shortcut)<32 and absf(p.x)<2: pos.x=p.x
   pos.y=clampf(pos.y,1.45,4.65+p.height)
   pos.x=clampf(pos.x,-7.1,7.1)
   cam.position=f*pos
  if mode==2: cam.look_at(f*Vector3(0,.5,10 if view==4 else -10))
  else: cam.look_at(frame(p.s+(-10 if view==4 else 11))*Vector3(p.x,.21+p.height,0))
  if view==0: cam.rotate_object_local(Vector3.BACK,-p.dx*.003*cfg.motion)
  cam.fov=54+cfg.motion*absf(p.v)*.115
  if view==2:
   cam.position=p.node.transform*Vector3(0,1.14,-1.24)
   cam.look_at(cam.position-p.node.basis.z*18-Vector3.UP*.33)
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
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and pedals:
  pedals.clear()
  if page=="race" and pedals.handheld: go("pause")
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




