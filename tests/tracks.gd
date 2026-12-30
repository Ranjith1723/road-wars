extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 for i in 6:
  g.cfg.track=i
  g.go("race")
  assert(g.loaded==i and g.length>1100 and g.course.gates.size()==3)
  g.clock=2
  g.pedals.cruise=true
  for j in 6000:
   if g.page!="race": break
   g._physics_process(1./60)
  print("Course ",i," ",int(g.length)," gates ",g.cars.map(func(c):return c.gate)," hp ",g.p.hp)
  assert(g.cars.slice(1).all(func(c):return c.gate>=9))
  await process_frame
 print("PASS six layouts")
 g.shutdown()
