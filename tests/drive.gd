extends SceneTree
func _initialize():
 call_deferred("test")
func test():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.garage()
 g.remember()
 g.settings()
 g.home()
 g.mode=1
 g.home()
 g.start()
 g.set_physics_process(false)
 for i in 2:
  var e=InputEventScreenTouch.new()
  e.pressed=true
  e.index=i
  e.position=Vector2(1130 if i==0 else 244,590)
  g._input(e)
 for i in 70:g._physics_process(1.0/60)
 assert(g.speed>0 and g.lateral>3.9)
 print("INPUT ",g.speed," ",g.lateral)
 g.pause_game()
 g.start()
 g.cars.clear()
 for j in 4000:
  g.step(.033,true,false)
  if not g.driving:break
 assert(g.data.story==1 and g.data.city==11 and g.data.cash>0)
 print("DELIVERED ",g.data)
 g.mode=2
 g.start()
 g.held[0]=3
 for i in 140:g._physics_process(.033)
 assert(g.distance>60)
 print("FREE ",g.distance)
 g.free()
 await process_frame
 quit()
