extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 for i in 8:
  g.cfg.track=i%6
  g.mode=2 if i==6 else 0
  g.go("race")
  g.clock=1
  if i==7:
   g.go("garage")
  for j in 18: await process_frame
  await RenderingServer.frame_post_draw
  var img=root.get_texture().get_image()
  img.resize(640,360)
  img.save_png("res://builds/view%d.png"%i)
  print("Captured ",i)
 g.shutdown()
