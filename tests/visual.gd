extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.data.night=false
 g.apply_light()
 var day=g.env.sky.sky_material.panorama
 g.data.night=true
 g.apply_light()
 assert(day!=g.env.sky.sky_material.panorama)
 assert(g.env.tonemap_mode==Environment.TONE_MAPPER_ACES)
 var hashes=[]
 for city in [9,2,18,9]:
  g.to=city
  g.start()
  var height=g.surface.get_shader_parameter("height_map").get_image()
  assert(height.has_mipmaps())
  hashes.append(hash(height.get_data()))
  assert(g.truck.get_child(1).mesh is ArrayMesh)
  assert(g.wheels.size()==8)
  assert(g.asphalt.get_shader_parameter("rough_normal")!=null)
  g.home()
  await process_frame
 assert(hashes[0]==hashes[3] and hashes[0]!=hashes[1] and hashes[1]!=hashes[2])
 print("Terrain and lighting checks passed ",hashes)
 g.free()
 await process_frame
 quit()
