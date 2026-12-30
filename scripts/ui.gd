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
 if g.splash>0 or g.page=="loading":
  rect(0,0,1280,720,ink)
  var progress=1-g.splash/1.35
  rect(324,423,632*progress,6,gold)
  txt(323,350,"ROAD WARS",102)
  txt(330,401,"B A T T L E    R A C I N G" if g.page!="loading" else "LOADING   /   "+g.MODES[g.mode],25,ice)
  return
 if g.page!="race":
  if g.transition>0: rect(0,0,1280,720,Color(0,0,0,g.transition*2))
  rect(0,0,482,720,ink)
  rect(55,60,74,7,gold)
  txt(53,107,"R W    /    B A T T L E   R A C I N G",19,ice)
  var title={"career":"CAREER","modes":"GAME MODES","access":"CAMERA","tune":"WORKSHOP","controls":"KEY BINDINGS","home":"ROAD WARS","garage":"GARAGE","track":"CIRCUIT","settings":"SETTINGS","credits":"CREDITS","pause":"PAUSED","results":"VICTORY" if g.won else ("DEFEAT" if !p.done or g.mode in [1,2,3] else "FINISH   #"+str(g.rank))}
  txt(50,179,title[g.page],50 if g.page in ["controls","modes","tune"] else 61)
  for i in g.rows().size():
   var on=i==g.cursor
   rect(54,239+i*52,392,46,gold if on else Color("273047"))
   txt(72,270+i*52,g.rows()[i],21,ink if on else Color.WHITE)
  match g.page:
   "career": txt(54,420,"CUPS WON   %d / 6"%g.cfg.cup)
   "tune": txt(54,632,"UPGRADES    /    200 CR EACH",17,gold)
   "results":
    txt(54,458,g.note)
    txt(54,409,"%.2f SEC     +%d CR"%[g.clock,g.prize],26,gold)
   "track":
    txt(54,470,"THE PIT" if g.mode==2 else g.TRACKS[g.cfg.track],21,ice)
    txt(54,505,["2 LAPS   /   4 CARS","2 LAPS   /   BEAT YOUR GHOST","LAST CAR STANDING","1 LAP   /   ESCAPE IN 52 SEC","WIN TO ADVANCE"][g.mode])
   "credits":
    txt(54,374,"ROAD WARS   /   Godot 4.5.1")
    txt(54,420,"Vehicle & environment credits")
    txt(54,457,"Music   /   OpenAI Sound")
    txt(54,493,"458 Italia   /   vicent091036   CC BY 4.0",18)
    txt(54,526,"Landscape   /   Poly Haven   CC0",18)
   "garage","tune":
    if g.page=="garage": txt(54,630,"DRAG TO ROTATE   /   TAP TO CHANGE",17)
    var a=g.Dynamics.SPECS[g.cfg.model]
    rect(531,590,697,94,ink)
    txt(553,623,"%d KM/H    •    %.1f M/S²    •    %d KG"%[(a[0]+g.cfg.level)*3.6,a[1]+.65*g.cfg.level,a[7]+30*g.cfg.armour],22,ice)
    txt(553,660,"GRIP  %.2f     BRAKE  %d     ARMOUR  %.2f     N2O  %d     CELL  %d"%[a[2]+g.cfg.tyres*.05,a[3]+g.cfg.tyres,a[4]+.12*g.cfg.armour,a[5]+12*g.cfg.tank,a[6]],17)
    if g.mode==4: txt(544,72,"CAREER FLEET   %d / 6"%mini(6,1+g.cfg.cup),22,gold)
   "home": txt(54,544,"DUST VALLEY   /   %.2f SEC"%g.cfg.best,20)
  if g.page=="controls" and g.pedals.handheld:
   for j in 6: txt(54,343+j*49,["Choose Arrows, Wheel or Tilt.","Tap Auto Gas to hold throttle.","Tap the power bar to activate.","Hold N2O for boost, Drift to slide.","For tilt, allow motion in the browser.","Use Center Tilt in a neutral position."][j],19)
   return
  if g.page=="controls":
   txt(54,218,"ESC   /   BACK",16,ice)
   return
  txt(54,680,"%d CR"%g.cfg.credits,24,ice)
  txt(247,679,"TAP TO SELECT" if g.pedals.handheld else "ENTER   /   SELECT",17)
  return
 rect(30,27,218,85,ink)
 txt(47,58,g.TRACKS[g.cfg.track] if g.mode!=2 else "THE PIT",17,gold)
 txt(47,96,["LAP   %d / 2"%clampi(ceili(p.s/g.length),1,2),"TIME TRIAL","SURVIVAL","ESCAPE","CUP %d"%(g.cfg.track+1)][g.mode],26)
 rect(1050,27,200,85,ink)
 txt(1067,65,["POS   %d / 4"%g.rank,"SOLO","%d ALIVE"%g.rank,"%.1f LEFT"%(52-g.clock),"POS   %d / 4"%g.rank][g.mode],26,gold)
 txt(1067,97,"%06.2f  SEC"%maxf(0,g.clock))
 rect(466,38,348,34,ink)
 for i in 25: rect(480+i*13,46,10,18,ice if p.nitro*25/p.tank>i else Color("394760"))
 txt(561,95,"NITRO" if g.pedals.handheld else OS.get_keycode_string(g.keys[5]).to_upper()+"   /   NITRO",18)
 var show=g.cfg.layout!=3
 if show: draw_set_transform(Vector2(36,-160),0,Vector2(.73,.73))
 draw_circle(Vector2(126,585),103,ink)
 if g.mode==2:
  draw_circle(Vector2(126,585),g.arena.radius*1.85,gold,false,2)
  for c in g.cars:
   if c.hp>0: draw_circle(Vector2(126,585)+Vector2(c.pos.x,c.pos.z)*1.85,6,ice if c==p else gold)
 else:
  for i in 90: draw_line(dot(i*g.length/90),dot((i+1)*g.length/90),Color.WHITE,3,true)
  if g.mode!=1:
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
 txt(1084,628,"KM/H    "+("R" if p.gear<0 else "G"+str(p.gear)),19,gold)
 draw_set_transform(Vector2.ZERO)
 g.pedals.draw(self,g.cfg.layout)
 rect(437,625,406,67,ink)
 txt(456,654,"HP  %d"%p.hp,19,gold)
 txt(558,654,("PB  %.2f"%g.ghost.best) if g.mode==1 else ("TAP" if g.pedals.handheld else OS.get_keycode_string(g.keys[6]))+"   /   "+g.powers[g.cfg.power]+"   "+("%.1f s"%p.cd if p.cd>0 else ("READY" if p.energy>=40 else "CHARGING")),19,ice)
 rect(455,669,p.hp*1.7,7,gold)
 rect(651,669,p.energy*170/p.cell,7,ice)
 if g.warning and g.mode!=2 and g.clock>1:
  rect(410,122,460,40,ink)
  txt(432,150,g.warning,20,gold)
 if g.mode==2 and g.p.pos.distance_to(g.arena.CENTER)>g.arena.radius:
  txt(475,213,"RETURN TO THE RING",27,gold)
 if g.clock<.8:
  txt(588,279,str(mini(3,ceili(-g.clock))) if g.clock<0 else "GO",int(86+19*fposmod(-g.clock,1)),gold)
 elif p.v<0 or p.stun>0: txt(509,214,"WRONG WAY" if p.v<0 else "DISRUPTED",35,gold)



