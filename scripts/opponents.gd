extends RefCounted
const STYLES=["Hunter","Sentinel","Apex","Sprinter","Wildcard"]
static func plan(g,c,i,bend,grip):
 var style=c.style
 var look=g.frame(c.s+maxf(25,c.v*.85))
 var corner=g.frame(c.s+12).basis.z.cross(look.basis.z).y
 var lane=clampf(-bend*9+corner*4+(i-2)*2.5,-5,5)
 if style==4: lane+=sin(g.clock*1.6)*2
 if style==2: lane=clampf(-bend*12+corner*5,-4,4)
 var close=false
 var jam=false
 for b in g.cars:
  if b==c or b.done: continue
  var gap=wrapf(b.s-c.s,-g.length*.5,g.length*.5)
  if absf(gap)<15: close=true
  if gap>0 and gap<clampf(10+(c.v-b.v)*1.5,12,37) and absf(b.x-lane)<2.7:
   lane=b.x+(-3.1 if b.x>0 else 3.1)
   jam=gap<6 and absf(c.x-b.x)<2
  if style==1 and gap<0 and gap> -10: lane=lerpf(lane,b.x,.4)
 for o in g.oils:
  if o.s>c.s and o.s-c.s<36 and absf(o.x-lane)<3: lane=-4 if o.x>0 else 4
 for gate in g.course.gates:
  if fposmod(gate.s-c.s,g.length)<maxf(39,c.v*1.6):
   lane=2.5 if gate.x<0 else -2.5
 if absf(fposmod(c.s,g.length)-g.course.shortcut+35)<65:
  lane=3.4 if g.shut or style==1 else -3.4
 if g.clock>5:
  if c.hp<35: g.cast(c,2)
  elif close: g.cast(c,[3,1,0,4,6][style])
  elif grip<.8: g.cast(c,5)
 var turn=maxf(absf(bend),absf(corner)*.72)
 var speed=c.cap*[.76,.9,1.0][g.cfg.difficulty]-turn*[35,31,26,23,30][style]-(1-grip)*14
 var steer=clampf((clampf(lane,-5.2,5.2)-c.x)*.51-c.dx*.036-bend*.8,-1,1)
 return [steer,c.v<speed+1,c.v>maxf(25,speed+2) or jam,c.v>37 and turn<.083 and c.nitro>18 and c.v<speed+1]

