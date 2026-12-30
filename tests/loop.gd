extends SceneTree
func _initialize(): run.call_deferred()
func press(g,key):
 var e=InputEventKey.new()
 e.keycode=key
 e.pressed=true
 g._input(e)
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 press(g,KEY_ENTER)
 assert(g.page=="garage")
 press(g,KEY_ENTER)
 assert(g.page=="track")
 press(g,KEY_ENTER)
 await process_frame
 await process_frame
 assert(g.page=="race")
 g.clock=.01
 for i in 5:
  press(g,KEY_C)
  await process_frame
  assert(g.cam.position.is_finite() and g.view==(i+1)%5)
 press(g,KEY_ESCAPE)
 assert(g.page=="pause")
 press(g,KEY_ESCAPE)
 assert(g.page=="race")
 for id in 7:
  g.reset()
  var p=g.p
  var before=p.energy
  if id==2: p.hp=33
  g.cast(p,id)
  assert(p.energy==before-40 and p.cd==7)
  match id:
   0: assert(g.cars[1].stun>0)
   1: assert(p.guard==4)
   2: assert(p.hp==65)
   3: assert(absf(g.cars[1].dx)==15)
   4: assert(p.boost==3)
   5: assert(p.grip==6)
   6: assert(g.oils.size()==1)
 g.reset()
 g.clock=50
 g.p.gate=8
 g.p.s=g.length*2
 g._physics_process(.016)
 assert(g.page=="results")
 press(g,KEY_DOWN)
 press(g,KEY_ENTER)
 assert(g.page=="home")
 print("PASS input menu loop, camera cycle, pause, seven powers, results, return")
 g.shutdown()
