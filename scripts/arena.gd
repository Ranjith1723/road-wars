extends RefCounted
const CENTER=Vector3(0,24,0)
var stage
var radius=49.0
var ring
func build(g):
 stage=Node3D.new()
 g.add_child(stage)
 stage.position=CENTER
 var floor_mesh=CylinderMesh.new()
 floor_mesh.top_radius=52
 floor_mesh.bottom_radius=52
 floor_mesh.radial_segments=100
 var floor_mat=g.mat("808898")
 floor_mat.albedo_texture=load("res://assets/worn_asphaltDiffuse.jpg")
 floor_mat.uv1_scale=Vector3(14,14,1)
 g.part(stage,floor_mesh,floor_mat,Vector3.DOWN)
 var rail=g.mat("253340",.54)
 var stripe=g.mat("ffba39",0,true)
 for i in 80:
  var a=TAU*i/80
  var wall=g.box(stage,rail,51*sin(a),1,51*cos(a),4.12,2,.5)
  wall.rotation.y=a
  g.box(wall,stripe,0,.55,-.27,3.7,.25,.1)
  if i%5==0:
   g.box(wall,rail,0,5,1,.46,12,.46)
   g.box(wall,stripe,0,9,1,4.2,.62,.7)
   var sign=Label3D.new()
   wall.add_child(sign)
   sign.position=Vector3(0,3.8,.55)
   sign.rotation.y=PI
   sign.font_size=320
   sign.modulate=Color("ffaf23")
   sign.text="///   PIT   %02d"%(i/5+1)
 for r in [9,24,40]:
  var lane=TorusMesh.new()
  lane.inner_radius=r-.09
  lane.outer_radius=r
  lane.rings=100
  g.part(stage,lane,g.mat("c9c9bb"))
 var t=TorusMesh.new()
 t.inner_radius=.989
 t.outer_radius=1
 ring=g.part(stage,t,g.mat("ff531c",0,true))
 ring.position.y=.09
func place(c,i):
 var a=PI*.5*i
 c.pos=CENTER+Vector3(sin(a),0,cos(a))*30
 c.heading=a
 c.node.transform=Transform3D(Basis(Vector3.UP,a),c.pos)
 c.v=0
 c.x=0
 c.dx=0
func tick(g,dt):
 radius=maxf(7,49-maxf(0,g.clock-14)*.72)
 ring.scale=Vector3(radius,1,radius)
 var alive=0
 for i in 4:
  var c=g.cars[i]
  if c.hp<=0:
   c.done=true
   c.node.hide()
   c.ring.hide()
   continue
  alive+=1
  var steer=float(g.held(g.keys[3]) or g.held(KEY_RIGHT))-float(g.held(g.keys[2]) or g.held(KEY_LEFT))+g.pedals.axis+Input.get_joy_axis(0,0)
  var gas=g.pedals.cruise or g.pedals.down(g.pedals.GAS) or g.held(g.keys[0]) or g.held(KEY_UP) or Input.get_joy_axis(0,5)>.2
  var brake=g.pedals.down(g.pedals.BRAKE) or g.held(g.keys[1]) or g.held(KEY_DOWN) or Input.get_joy_axis(0,4)>.2
  var hand=g.pedals.down(g.pedals.DRIFT) or g.held(g.keys[4]) or Input.is_joy_button_pressed(0,0)
  var boost=g.pedals.down(g.pedals.NITRO) or g.held(g.keys[5]) or Input.is_joy_button_pressed(0,10)
  if i:
   var target=CENTER
   var best=INF
   for other in g.cars:
    if other==c or other.hp<=0: continue
    var d=c.pos.distance_to(other.pos)
    if d<best:
     best=d
     target=other.pos
   if c.pos.distance_to(CENTER)>radius-4: target=CENTER
   var diff=c.pos-target
   var delta=wrapf(atan2(diff.x,diff.z)-c.heading,-PI,PI)
   steer=clampf(-delta*2,-1,1)
   gas=c.v<[25,32,40][g.cfg.difficulty]
   brake=c.v>13 and absf(delta)>1
   hand=false
   boost=absf(delta)<.12 and best>22
   if best<[11,15,18][g.cfg.difficulty]: g.cast(c,[0,3,0,1][i])
  elif brake: g.pedals.cruise=false
  g.timers(c,dt)
  g.Dynamics.step(c,dt,gas,brake,clampf(steer,-1,1),hand,boost,0,1.)
  c.x=0
  c.heading-=dt*clampf(steer,-1,1)*clampf(c.v/6,-1,1)*(2.8 if hand else 1.95)
  c.pos+=Basis(Vector3.UP,c.heading)*Vector3.FORWARD*c.v*dt
  var dist=c.pos.distance_to(CENTER)
  if dist>49:
   c.pos=CENTER+(c.pos-CENTER).normalized()*48.8
   g.hurt(c,6)
   c.v*=-.41
  if dist>radius or g.clock>90: c.hp=maxf(0,c.hp-10*dt)
  for o in g.oils:
   if c.node!=o.owner and c.pos.distance_to(o.node.position)<3 and c.guard<=0:
    c.stun=1
    c.heading+=.9
    o.life=0
  for j in i:
   var b=g.cars[j]
   if b.hp<=0 or c.pos.distance_to(b.pos)>3.65: continue
   var normal=(c.pos-b.pos).normalized()
   c.pos+=normal*.35
   b.pos-=normal*.35
   var damage=6+(absf(c.v)+absf(b.v))*.35
   g.hurt(c,damage*b.mass/c.mass)
   g.hurt(b,damage*c.mass/b.mass)
   b.v*=-.3
   c.v*=-.3
  g.pose(c,dt,c.lit,brake)
  if !i:
   g.smoke.emitting=c.sliding
   g.sounds.slide.stream_paused=!c.sliding
  c.node.transform=Transform3D(Basis(Vector3.UP,c.heading),c.pos)
  c.ring.position=c.pos+Vector3.UP*.6
 g.sounds.motor.pitch_scale=.58+g.p.rpm*1.38
 g.rank=alive
 if g.p.hp<=0 or alive<=1:
  g.p.done=g.p.hp>0
  g.finish_race()

