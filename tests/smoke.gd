extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 assert(g.page=="home")
 g.activate()
 assert(g.page=="garage")
 g.activate()
 assert(g.page=="track")
 g.activate()
 assert(g.page=="race")
 var p=g.p
 var b=g.cars[1]
 g.cast(p,0)
 assert(is_equal_approx(b.hp,100-10.0/b.armour) and b.stun>0 and p.energy==60)
 g.cast(p,1)
 assert(p.guard==0)
 p.cd=0
 g.cast(p,1)
 g.hurt(p,99)
 assert(p.hp==100)
 g.reset()
 g.hurt(p,1000)
 g.clock=1
 g._physics_process(.016)
 assert(g.page=="results" and g.prize==0)
 g.go("race")
 p.s=g.length*2
 p.gate=8
 g.clock=55
 g._physics_process(.016)
 assert(g.page=="results" and g.rank==1 and g.prize==400)
 var file=ConfigFile.new()
 assert(file.load(g.profile)==OK and file.get_value("driver","credits")==g.cfg.credits)
 print("PASS menus combat shield cooldown defeat victory rewards save")
 g.shutdown()


