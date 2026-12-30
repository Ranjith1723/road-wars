extends RefCounted
const NAMES=["APEX / STREET","VORTEX / MUSCLE","ION / SUPERCAR","RIDGE / OFF-ROAD","BASTION / ARMOURED","NOVA / HYPER"]
# m/s, initial acceleration, lateral response, braking, armour, nitro, energy, kg
const SPECS=[
 [66,16,1.0,29,1.0,100,100,1330],
 [71,18,.86,26,1.16,110,90,1650],
 [77,17,1.08,31,.86,91,95,1260],
 [62,15,.96,27,1.24,115,114,1730],
 [60,14,.82,25,1.58,120,135,2080],
 [81,19,1.04,33,.79,130,85,1190]]
static func configure(c,id,up):
 var a=SPECS[id]
 c.merge({kind=id,cap=a[0]+up.level,thrust=a[1]+.65*up.level,
  turn=a[2]+.05*up.tyres,stop=a[3]+up.tyres,armour=a[4]+.12*up.armour,
  tank=a[5]+12*up.tank,cell=a[6],mass=a[7]+30*up.armour,spring=1+.1*up.spring,
  gear=1,shift=0.0,rpm=.15,pitch=0.0,roll=0.0,travel=0.0,bounce=0.0,
  yaw=0.0,sliding=false,lit=false,boost_lock=false},true)
 c.nitro=float(c.tank)
 c.energy=float(c.cell)
static func step(c,dt,gas,brake,steer,hand,nitro,bend,traction):
 var health=.64+.0036*c.hp
 var grip=clampf(traction+(.21 if c.kind==3 and traction<.95 else 0)+(.35 if c.grip>0 else 0),.35,1.1)
 var old=c.v
 var ratio=absf(c.v)/c.cap
 c.shift=maxf(0,c.shift-dt)
 var gear=c.gear
 if c.v<-.2: gear=-1
 elif gear<1: gear=1
 elif c.shift<=0:
  if gear<6 and ratio>gear*.159: gear+=1
  elif gear>1 and ratio<(gear-1)*.159-.048: gear-=1
 if gear!=c.gear: c.shift=.115
 c.gear=gear
 c.rpm=clampf(.18+.82*ratio/(maxi(1,gear)*.16),.18,1.08)
 if !nitro or c.nitro>15: c.boost_lock=false
 if c.nitro<1: c.boost_lock=true
 var burn=nitro and !c.boost_lock
 c.lit=(burn or c.boost>0) and gas and !brake and c.stun<=0 and c.v>=0
 c.sliding=hand and absf(c.v)>10
 c.nitro=clampf(c.nitro+dt*(-24 if burn and c.lit else (14 if c.sliding else 3)),0,c.tank)
 var drag=(.55+c.thrust*ratio*ratio*.88)*1330.0/c.mass
 if brake:
  c.v=maxf(-13,c.v-dt*(c.stop*grip if c.v>0 else 8))
 else:
  c.v=move_toward(c.v,0,dt*drag)
  if gas and c.stun<=0:
   var power=c.thrust*health*(1.06-.025*maxi(1,gear))*(.28 if c.shift>0 else 1.0)
   c.v+=dt*(power*minf(1,grip*1.2)+(22 if c.lit else 0))
 if hand: c.v=move_toward(c.v,0,dt*10)
 var limit=c.cap*(.81+.19*health)*(.78+.22*grip)
 if c.v>limit and !brake and !c.lit: c.v=move_toward(c.v,limit,dt*14)
 c.v=minf(c.v,limit+19)
 var slip=bend*c.v*.46/grip
 var turn=steer*minf(absf(c.v)*.61,13-absf(c.v)*.058)*c.turn*health
 if c.v<0: turn=-turn
 var lateral=turn*(1.43 if c.sliding else 1.0)+slip
 var force=(lateral-c.dx)*(3.2 if c.sliding else 8.5)*grip*c.spring
 c.dx+=clampf(force,-105,105)*dt
 c.yaw=lerpf(c.yaw,-turn*(.044 if c.sliding else .019),dt*8)
 c.roll=lerpf(c.roll,clampf(-force*.001-.04*bend,-.055,.055)/c.spring,dt*6)
 c.pitch=lerpf(c.pitch,clampf((c.v-old)/dt*.0015,-.048,.026),dt*7)
 var road=sin(c.s*.67)*(.008+.05*(1-grip))*minf(1,absf(c.v)/18)
 c.bounce+=((road-c.travel)*175*c.spring-c.bounce*17)*dt
 c.travel+=c.bounce*dt
 c.x+=c.dx*dt


