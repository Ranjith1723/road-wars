extends RefCounted
const MODES=["ARROWS","WHEEL","TILT","HIDDEN"]
const GAS=Rect2(1138,558,108,133)
const BRAKE=Rect2(1013,590,108,101)
const LEFT=Rect2(34,577,110,108)
const RIGHT=Rect2(158,577,110,108)
const HUB=Vector2(151,601)
const SWITCH=Rect2(30,124,218,40)
const AUTO=Rect2(1013,537,108,43)
var cruise=false
var fingers={}
var axis=0.0
var sensor=false
var neutral=0.0
func clear():
 cruise=false
 fingers.clear()
 axis=0
func set_mode():
 clear()
 var a=Input.get_accelerometer()
 sensor=a.length()>1
 neutral=a.x
func down(area):
 for pos in fingers.values():
  if area.has_point(pos): return true
 return false
func pointer(id,pos,pressed,initial,mode):
 if !pressed:
  fingers.erase(id)
  return false
 if mode!=3 and initial and AUTO.has_point(pos):
  cruise=!cruise
  return false
 if initial and SWITCH.has_point(pos): return true
 if mode!=3 and (initial or fingers.has(id)): fingers[id]=pos
 return false
func event(e,mode):
 if e is InputEventScreenTouch: return pointer(e.index,e.position,e.pressed,true,mode)
 if e is InputEventScreenDrag: return pointer(e.index,e.position,true,false,mode)
 if e.device==InputEvent.DEVICE_ID_EMULATION: return false
 if e is InputEventMouseButton and e.button_index==1: return pointer(-1,e.position,e.pressed,true,mode)
 if e is InputEventMouseMotion: return pointer(-1,e.position,e.button_mask&1,false,mode)
 return false
func update(mode,dt):
 var target=0.0
 if mode==0: target=float(down(RIGHT))-float(down(LEFT))
 if mode==2:
  var a=Input.get_accelerometer()
  if a.length()>1:
   if !sensor: set_mode()
   target=clampf((a.x-neutral)/4.2,-1,1)
 if mode in [1,2]:
  for pos in fingers.values():
   if pos.x<340 and pos.y>468:
    target=clampf((pos.x-HUB.x)/87,-1,1)
 if absf(target)<.07: target=0
 axis=move_toward(axis,target,dt*8)
func draw(h,mode):
 h.rect(30,124,218,40,h.ink)
 h.txt(46,151,"‹    "+MODES[mode]+"    ›",20,h.ice)
 if mode==3: return
 h.draw_rect(AUTO,h.ice if cruise else h.ink)
 h.txt(1028,565,"AUTO GAS",16,h.ink if cruise else h.ice)
 for area in [GAS,BRAKE]:
  var tint=h.ice if area==GAS else Color("ff765c")
  var active=down(area) or area==GAS and cruise
  h.draw_rect(area,tint if active else Color("08121fd9"))
  h.draw_rect(area,tint,false,2)
  var x=area.position.x
  for j in 4: h.rect(x+18,area.position.y+15+j*9,72,3,h.ink if active else Color("718398"))
  h.txt(x+19,area.end.y-19,"GAS" if area==GAS else "BRAKE",21,h.ink if active else tint)
 if mode==0:
  for area in [LEFT,RIGHT]:
   var center=area.get_center()
   var side=-1 if area==LEFT else 1
   h.draw_circle(center,51,h.ink)
   h.draw_circle(center,49,h.ice if down(area) else Color("abc1d0"),false,3,true)
   h.draw_polyline(PackedVector2Array([center+Vector2(-11*side,-19),center+Vector2(10*side,0),center+Vector2(-11*side,19)]),h.ice,7,true)
 else:
  h.draw_circle(HUB,85,Color("071020b0"))
  h.draw_circle(HUB,78,Color("cbd3db"),false,9,true)
  for v in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
   h.draw_line(HUB,HUB+v.rotated(axis*1.28)*76,h.ink,16,true)
  h.draw_circle(HUB,24,h.ink)
  h.draw_arc(HUB,78,-1.72+axis*1.28,-1.42+axis*1.28,14,h.gold,10,true)
  h.txt(136,607,"RW",18)
  if mode==2: h.txt(37,496,"TILT ACTIVE" if sensor else "NO SENSOR  /  DRAG",17,h.gold)

