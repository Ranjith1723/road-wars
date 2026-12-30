extends Control
var game
var ink=Color("0a1021ee")
var gold=Color("ffbc32")
var ice=Color("47efff")
var font=SystemFont.new()
func _ready():
 font.font_names=["Bahnschrift","Arial"]
 font.font_weight=800
func txt(x,y,s,size=22,color=Color.WHITE):
 draw_string_outline(font,Vector2(x,y),str(s),0,-1,size,4,Color("07102199"))
 draw_string(font,Vector2(x,y),str(s),0,-1,size,color)
func rect(x,y,w,h,c): draw_rect(Rect2(x,y,w,h),c)
func dot(s):
 var v=game.frame(s).origin
 return Vector2(126+v.x*.28,585+v.z*.28)
func _draw():
 var g=game
 var p=g.p
 if !p: return
 if g.page!="race":
  rect(0,0,482,720,ink)
  rect(55,60,74,7,gold)
  txt(53,107,"R W    /    B A T T L E   R A C I N G",19,ice)
  var title={"controls":"KEY BINDINGS","home":"ROAD WARS","garage":"GARAGE","track":"CIRCUIT","settings":"SETTINGS","credits":"CREDITS","pause":"PAUSED","results":"VICTORY" if g.rank==1 and p.done else ("WRECKED" if !p.done else "FINISH   #"+str(g.rank))}
  txt(50,179,title[g.page],50 if g.page=="controls" else 61)
  for i in g.rows().size():
   var on=i==g.cursor
   rect(54,239+i*52,392,46,gold if on else Color("273047"))
   txt(72,270+i*52,g.rows()[i],21,ink if on else Color.WHITE)
  match g.page:
   "results": txt(54,409,"%.2f SEC     +%d CR"%[g.clock,g.prize],26,gold)
   "track": txt(54,446,"2 LAPS    /    %.2f KM    /    4 CARS"%(g.length*.002))
   "credits":
    txt(54,374,"ROAD WARS   /   Godot 4.5.1")
    txt(54,420,"Vehicle & environment credits")
    txt(54,457,"Music   /   OpenAI Sound")
    txt(54,493,"458 Italia   /   vicent091036   CC BY 4.0",18)
    txt(54,526,"Landscape   /   Poly Haven   CC0",18)
   "garage": txt(54,595,"DRAG TO ROTATE   /   ←  →  CHANGE",17)
   "home": txt(54,512,"BEST    %.2f SEC"%g.cfg.best,20)
  if g.page=="controls":
   txt(54,218,"ESC   /   BACK",16,ice)
   return
  txt(54,680,"%d CR"%g.cfg.credits,24,ice)
  txt(247,679,"ENTER   /   SELECT",17)
  return
 rect(30,27,218,85,ink)
 txt(47,58,"DUST VALLEY",20,gold)
 txt(47,96,"LAP   %d / 2"%clampi(ceili(p.s/g.length),1,2),30)
 rect(1050,27,200,85,ink)
 txt(1067,65,"POS   %d / 4"%g.rank,32,gold)
 txt(1067,97,"%06.2f  SEC"%maxf(0,g.clock))
 rect(466,38,348,34,ink)
 for i in 25: rect(480+i*13,46,10,18,ice if p.nitro>i*4 else Color("394760"))
 txt(561,95,OS.get_keycode_string(g.keys[5]).to_upper()+"   /   NITRO",18)
 var show=g.cfg.layout!=3
 if show: draw_set_transform(Vector2(36,-160),0,Vector2(.73,.73))
 draw_circle(Vector2(126,585),103,ink)
 for i in 90: draw_line(dot(i*g.length/90),dot((i+1)*g.length/90),Color.WHITE,3,true)
 for c in g.cars: draw_circle(dot(c.s),5,gold)
 draw_circle(dot(p.s),7,ice)
 if show: draw_set_transform(Vector2(278,-115),0,Vector2(.78,.78))
 var center=Vector2(1138,575)
 draw_circle(center,111,ink)
 draw_arc(center,101,2.36,7.07,80,Color("43556a"),9,true)
 draw_arc(center,101,2.36,2.36+absf(p.v)*.055,80,ice,9,true)
 for i in 31:
  var v=Vector2.from_angle(2.36+i*.157)
  draw_line(center+v*87,center+v*94,Color.WHITE,2)
 txt(1086,591,"%03d"%int(absf(p.v)*3.6),60)
 txt(1084,628,"KM/H    G%d"%mini(6,1+int(absf(p.v)/12)),19,gold)
 draw_set_transform(Vector2.ZERO)
 g.pedals.draw(self,g.cfg.layout)
 rect(437,625,406,67,ink)
 txt(456,654,"HP  %d"%p.hp,19,gold)
 txt(558,654,OS.get_keycode_string(g.keys[6])+"   /   "+g.powers[g.cfg.power]+"   "+("%.1f s"%p.cd if p.cd>0 else ("READY" if p.energy>=40 else "CHARGING")),19,ice)
 rect(455,669,p.hp*1.7,7,gold)
 rect(651,669,p.energy*1.7,7,ice)
 if g.clock<.8:
  txt(588,279,str(ceili(-g.clock)) if g.clock<0 else "GO",91,gold)
 elif p.v<0 or p.stun>0: txt(509,214,"WRONG WAY" if p.v<0 else "DISRUPTED",35,gold)

