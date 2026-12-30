extends SceneTree
func touch(g,id,pos,on):
 var e=InputEventScreenTouch.new()
 e.index=id
 e.position=pos
 e.pressed=on
 g._input(e)
func _initialize():
 run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 g.go("race")
 g.cfg.layout=0
 var d=g.pedals
 g.clock=1
 touch(g,0,d.GAS.get_center(),true)
 touch(g,1,d.LEFT.get_center(),true)
 for i in 60: g._physics_process(1.0/60)
 assert(g.p.v>10 and g.p.x<1 and d.axis<-.9)
 touch(g,1,d.LEFT.get_center(),false)
 touch(g,1,d.RIGHT.get_center(),true)
 for i in 20: g._physics_process(1.0/60)
 assert(d.axis>.9)
 touch(g,0,d.GAS.get_center(),false)
 touch(g,0,d.BRAKE.get_center(),true)
 for i in 60: g._physics_process(1.0/60)
 assert(g.p.v<0)
 for mode in [1,2]:
  touch(g,2,d.SWITCH.get_center(),true)
  assert(g.cfg.layout==mode and d.fingers.is_empty())
  touch(g,1,d.HUB+Vector2.RIGHT*72,true)
  d.update(mode,.2)
  assert(d.axis>.7)
  touch(g,1,d.HUB,false)
  d.update(mode,.2)
  assert(d.axis==0)
 g.cfg.layout=0
 g.save()
 var mouse=InputEventMouseButton.new()
 mouse.position=d.GAS.get_center()
 mouse.button_index=1
 mouse.pressed=true
 g._input(mouse)
 assert(d.down(d.GAS))
 mouse.pressed=false
 g._input(mouse)
 touch(g,3,d.AUTO.get_center(),true)
 assert(d.cruise)
 touch(g,0,d.BRAKE.get_center(),true)
 g._physics_process(.016)
 assert(!d.cruise)
 g.go("pause")
 assert(!d.down(d.GAS))
 print("PASS throttle, simultaneous steering, brake/reverse, wheel, tilt drag, mouse, pause")
 g.shutdown()
