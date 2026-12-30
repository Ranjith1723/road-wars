extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 g.mode=1
 g.go("race")
 g.ghost.best=0
 for j in 60:
  g.clock=1+j*.11
  g.p.s=j*5
  g._physics_process(.016)
 g.p.s=g.length*2
 g.p.gate=8
 g._physics_process(.016)
 assert(g.page=="results" and g.won)
 g.go("race")
 g.clock=2
 g._physics_process(.016)
 assert(g.ghost.car.visible and g.ghost.best>0)
 g.mode=2
 g.go("race")
 g.clock=.1
 for j in 150: g._physics_process(1./60)
 for i in [1,2,3]: g.cars[i].hp=0
 g._physics_process(.016)
 assert(g.page=="results" and g.won)
 g.mode=3
 g.go("race")
 g.clock=53
 g._physics_process(.016)
 assert(g.page=="results" and !g.won)
 g.go("race")
 g.clock=43
 g.p.s=g.length
 g.p.gate=4
 g._physics_process(.016)
 assert(g.won)
 g.mode=4
 g.cfg.cup=0
 g.cfg.track=0
 g.go("race")
 g.clock=62
 g.p.s=2*g.length
 g.p.gate=8
 g._physics_process(.016)
 assert(g.cfg.cup==1 and g.won)
 print("PASS ghost record and playback, arena, escape win / timeout, career unlock")
 g.shutdown()
