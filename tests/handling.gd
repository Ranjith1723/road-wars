extends SceneTree
const D=preload("res://scripts/handling.gd")
func _initialize():
 var results=[]
 for i in 6:
  var c={v=0.0,x=0.0,s=0.0,dx=0.0,hp=100,grip=0,stun=0,boost=0}
  D.configure(c,i,{level=0,tyres=0,armour=0,spring=0,tank=0})
  for j in 480:
   D.step(c,1./60,true,false,0,false,false,0,1.)
   c.s+=c.v/60
  assert(c.gear>=4 and c.v>44)
  var copy=c.duplicate()
  D.step(copy,.016,false,true,1,false,false,0,.55)
  D.step(c,.016,false,true,1,false,false,0,1.)
  assert(copy.v>c.v and c.roll!=0 and c.pitch!=0)
  results.append(snappedf(c.v,.1))
  D.step(c,.016,true,false,1,true,true,0,1.)
  assert(c.sliding and c.lit and c.nitro<c.tank)
  for j in 240: D.step(c,1./60,false,true,0,false,false,0,1.)
  assert(c.gear==-1 and c.v<0)
 print("PASS handling, gears, grip, transfer, boost, drift, reverse ",results)
 quit()

