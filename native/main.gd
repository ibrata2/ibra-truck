extends Node3D

const CITIES=["بغداد","نينوى","دهوك","أربيل","السليمانية","حلبجة","كركوك","صلاح الدين","ديالى","الأنبار","كربلاء","بابل","واسط","النجف","القادسية","ميسان","ذي قار","المثنى","البصرة"]
const POINTS=[Vector2(251,198),Vector2(160,79),Vector2(206,35),Vector2(247,65),Vector2(295,93),Vector2(325,127),Vector2(218,108),Vector2(186,147),Vector2(289,162),Vector2(113,184),Vector2(178,224),Vector2(237,239),Vector2(306,221),Vector2(194,268),Vector2(258,271),Vector2(355,259),Vector2(316,302),Vector2(244,324),Vector2(377,320)]
const ARC=["أول نقلة","أسواق الفرات","قوافل الصحراء","طريق الشمال","بين الجبال","صندوق الزجاج","ليل الموانئ","سباق دجلة","تحدي المحافظات","تاج العراق"]
const TALK=["أبو علي: شغّلها على مهلك، هاي أول أمانة بإيدك.","أم زيد: السوق ينتظرنا، لا تتأخر.","حيدر: إذا هب الغبار خفّف قبل المنعطف.","آزاد: انتبه، الطريق يصعد من هنانا.","آزاد: حمولة ثقيلة، احسب حساب البريك.","نور: الزجاج غالي، دير بالك عليه.","أبو علي: أضواء الميناء تدلّك.","حيدر: البرق متحدّيك، ورّيه شطارتك.","نور: بعد شوية ونكمّل خط العراق.","أبو علي: آخر عشر نقلات وتستلم مفاتيح الشركة!"]
const GOODS=["تمور","حنطة","رمان","أثاث","حديد","زجاج","سمچ مبرد","أجهزة","رز عنبر","مكائن"]
const ORDER=[11,14,17,16,18,15,12,8,5,4,3,2,1,6,7,9,10,13,0]
var data={"city":0,"cash":0,"story":0,"level":0,"trips":0,"color":"ee622c","night":false,"sound":true,"high":true,"cam":0}
var ui=CanvasLayer.new()
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var world=Node3D.new()
var art=Image.create(384,384,false,Image.FORMAT_RGBA8)
var tex:ImageTexture
var ink=Color.GOLD
var prev=Vector2i(-1,-1)
var undo=[]
var to=18
var mode=0
var goal=0
var pay=0
var chapter=0
var cargo=""
var driving=false
var paused=false
var distance=0.0
var speed=0.0
var lane=0
var lateral=0.0
var tail=0.0
var integrity=100
var rival=0.0
var rival_lane=-1
var rival_x=-4.0
var rival_v=0.0
var cooldown=0.0
var stick=0
var slip=0.0
var time=0.0
var cars=[]
var held={}
var truck
var enemy
var wheels=[]
var dust
var hud
var meter
var notice
var engine=AudioStreamPlayer.new()
var effect
var road=[]
var objects=[]
var mats={}
var result=""
var sky_image
var lightbar=[]
var pad
var surface
var warning=""
func _ready():
 TranslationServer.set_locale("ar")
 if FileAccess.file_exists("user://iraq.save"):
  var saved=JSON.parse_string(FileAccess.get_file_as_string("user://iraq.save"))
  if saved is Dictionary:data.merge(saved,true)
 if FileAccess.file_exists("user://paint.png"):art.load("user://paint.png")
 else:
  for j in 8:
   var a=Vector2.from_angle(j*PI/4)
   for k in 124:art.fill_rect(Rect2i(Vector2i(Vector2(189,189)+a*k),Vector2i(7,7)),Color.GOLD)
  art.fill_rect(Rect2i(160,160,64,64),Color.ORANGE_RED)
 tex=ImageTexture.create_from_image(art)
 for node in [world,cam,sun,ui,engine]:add_child(node)
 cam.current=true
 cam.far=550
 lighting()
 sound_setup()
 home()

func save():
 var f=FileAccess.open("user://iraq.save",FileAccess.WRITE)
 if f:f.store_string(JSON.stringify(data))

func sound_setup():
 var audio=AudioStreamWAV.new()
 var bytes=PackedByteArray()
 for i in 22050:
  var a=TAU*i/22050.0
  bytes.append(int(35*sin(a*48)+16*sin(a*96)+9*sin(a*147))&255)
 audio.data=bytes
 audio.mix_rate=22050
 audio.loop_mode=AudioStreamWAV.LOOP_FORWARD
 audio.loop_end=22050
 engine.stream=audio
 engine.volume_db=-18

func lighting():
 var node=WorldEnvironment.new()
 add_child(node)
 node.environment=env
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var mat=PanoramaSkyMaterial.new()
 sky_image=Image.create(512,256,false,Image.FORMAT_RGBAF)
 for y in 256:
  for x in 512:
   var top=Color("2766b2").lerp(Color("ffdab0"),pow(minf(1,y/128.0),2))
   if y>128:top=Color("976a48")
   var glare=exp(-Vector2(x-326,y-96).length_squared()/42.0)*13
   sky_image.set_pixel(x,y,Color(top.r+glare,top.g+glare*.84,top.b+glare*.5))
 mat.panorama=ImageTexture.create_from_image(sky_image)
 env.sky.sky_material=mat
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
 sun.rotation_degrees=Vector3(-40,-35,0)
 sun.light_angular_distance=1.4
 sun.directional_shadow_max_distance=85
 apply_light()

func apply_light():
 var dark=data.night or (mode==1 and chapter==6)
 env.background_energy_multiplier=.16 if dark else 1.0
 sun.light_energy=.26 if dark else 1.45
 sun.light_color=Color("aaccff") if dark else Color("ffecd5")
 sun.shadow_enabled=data.high
 env.fog_enabled=true
 env.fog_density=.004 if to==9 else .002
 env.fog_light_color=Color("263755") if dark else Color("ebc99d")
 env.volumetric_fog_enabled=data.high and RenderingServer.get_current_rendering_method()=="forward_plus"
 env.volumetric_fog_density=.009 if to==9 else .002
 env.glow_enabled=data.high and RenderingServer.get_current_rendering_method()=="forward_plus"

func clear_ui():
 for n in ui.get_children():
  ui.remove_child(n)
  n.queue_free()
 held.clear()

func place(n,x,y,w,h,parent=ui):
 parent.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 return n

func panel(x,y,w,h,c):
 var p=ColorRect.new()
 p.color=Color(c)
 p.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return place(p,x,y,w,h)

func font(n,sz):
 var f=SystemFont.new()
 f.font_names=PackedStringArray(["Tahoma","Noto Sans Arabic","Geeza Pro","Arial","DejaVu Sans"])
 n.add_theme_font_override("font",f)
 n.add_theme_font_size_override("font_size",sz)
 n.text_direction=Control.TEXT_DIRECTION_RTL

func label(txt,x,y,w,h,sz=24,col="fff6dd"):
 var l=Label.new()
 l.text=txt
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.add_theme_color_override("font_color",Color(col))
 l.add_theme_color_override("font_outline_color",Color("091727"))
 l.add_theme_constant_override("outline_size",4)
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 font(l,sz)
 return place(l,x,y,w,h)

func button(txt,x,y,w,h,cb,accent=false,sz=23):
 var b=Button.new()
 font(b,sz)
 b.text=txt
 b.focus_mode=Control.FOCUS_NONE
 for state in ["normal","hover","pressed"]:
  var style=StyleBoxFlat.new()
  style.bg_color=Color("ee752d" if accent else "173a4b") if state=="normal" else Color("b95024" if accent else "296176")
  style.set_corner_radius_all(10)
  b.add_theme_stylebox_override(state,style)
 if cb.is_valid():b.pressed.connect(cb)
 return place(b,x,y,w,h)

func home():
 driving=false
 paused=false
 engine.stop()
 clear_ui()
 world.visible=false
 panel(0,0,4000,2500,"081926")
 panel(20,20,670,680,"0b2737")
 var shape=Polygon2D.new()
 shape.polygon=PackedVector2Array([Vector2(18,215),Vector2(104,154),Vector2(101,117),Vector2(134,99),Vector2(134,63),Vector2(174,55),Vector2(198,18),Vector2(224,24),Vector2(246,12),Vector2(263,32),Vector2(284,31),Vector2(282,61),Vector2(318,75),Vector2(314,100),Vector2(342,112),Vector2(328,140),Vector2(307,166),Vector2(335,195),Vector2(334,211),Vector2(383,253),Vector2(382,280),Vector2(412,321),Vector2(413,346),Vector2(376,333),Vector2(351,367),Vector2(293,379),Vector2(250,363),Vector2(157,295),Vector2(50,261)])
 shape.position=Vector2(12,40)
 shape.scale=Vector2(1.53,1.62)
 shape.color=Color("236458")
 ui.add_child(shape)
 if mode==1 and data.story>=100:mode=0
 chapter=mini(9,int(data.story/10.0))
 if mode==1:to=ORDER[int(data.story)%19]
 if to==data.city:to=(int(data.city)+1)%19
 var line=Line2D.new()
 line.default_color=Color.GOLD
 line.width=3
 line.points=PackedVector2Array([POINTS[data.city],POINTS[to]])
 shape.add_child(line)
 for i in 19:
  var p=shape.to_global(POINTS[i])
  var id=i
  button(CITIES[i],p.x-48,p.y-19,96,38,func():
   if id!=data.city:
    mode=0
    to=id
    result=""
    home(),i==to or i==data.city,16)
 label("دروب العراق",710,15,545,83,52,"ffb555")
 label("المحطة • "+CITIES[data.city]+"     |     "+str(int(data.cash))+" د.ع",710,100,545,46)
 for i in 3:
  var id=i
  button(["نقل","القصة","حر"][i],718+i*180,164,168,57,func():
   mode=id
   result=""
   home(),i==mode)
 goal=int(1100+POINTS[data.city].distance_to(POINTS[to])*8)
 cargo=GOODS[chapter if mode==1 else (to+int(data.trips))%10]
 pay=roundi(goal/100.0)*4000
 label("من "+CITIES[data.city]+" إلى "+CITIES[to],705,230,556,56,32)
 label(("المرحلة %d • "%[data.story+1]+ARC[chapter]) if mode==1 else ("قيادة بلا نهاية" if mode==2 else "عقد توصيل"),710,288,545,46,25,"79eaca")
 label((cargo+"   •   "+str(goal)+" م   •   "+str(pay)+" د.ع") if mode!=2 else "بدون منافس أو ضرر",710,339,545,48)
 label(("تحدي الفصل • اسبق البرق حتى تتأهل" if (int(data.story)+1)%10==0 else TALK[chapter]) if mode==1 else "ثبّت البنزين وبدّل المسار بالأسهم",700,395,570,45,19)
 button("انطلق",718,460,528,70,start,true,30)
 button("الكراج",718,545,254,58,garage)
 button("الإعدادات",985,545,261,58,settings)
 label(result if result!="" else "القصة  %d / 100   •   رحلاتك  %d"%[data.story,data.trips],693,623,580,63,19,"ffca66")
 label("خريطة المسارات • المسافات مختصرة",45,647,610,46,19)

func settings():
 clear_ui()
 panel(0,0,4000,2400,"091c2a")
 label("الإعدادات",390,30,500,80,40)
 for i in 3:
  var key=["night","high","sound"][i]
  button(["الليل","المؤثرات العالية","صوت المحرك"][i]+("  ✓" if data[key] else "  —"),400,135+i*85,480,70,func():
   data[key]=not data[key]
   save()
   settings(),data[key])
 label("الحاسبة • الأسهم أو WASD   |   الكاميرا C   |   توقف Esc",150,404,980,56)
 label("اسحب على لوحة الكراج للرسم، والتقدم ينحفظ تلقائياً",140,477,1000,50)
 button("رجوع",400,580,480,72,home,true)

func garage():
 clear_ui()
 panel(0,0,4000,2500,"081926")
 label("كراج دروب العراق",310,9,660,80,41)
 panel(98,115,416,416,data.color)
 panel(114,131,384,384,"102e43")
 pad=TextureRect.new()
 pad.texture=tex
 place(pad,114,131,384,384)
 pad.gui_input.connect(paint_input)
 label("ارسم شعارك على باب المقطورة",40,545,530,64)
 for i in 6:
  var tint=Color(["f89824","f04046","21bbaa","ffffff","22232d","5398ef"][i])
  var b=button("",600+i*99,134,85,65,func():ink=tint)
  b.get_theme_stylebox("normal").bg_color=tint
 button("صبغ الهيكل بلون الفرشاة",600,225,580,60,func():
  data.color=ink.to_html(false)
  garage())
 button("تراجع",600,302,180,60,func():
  if undo.size():
   art=undo.pop_back()
   tex.update(art))
 button("مسح",795,302,180,60,func():
  remember()
  art.fill(Color.TRANSPARENT)
  tex.update(art))
 button("استيراد",990,302,190,60,import_art)
 button("محرك %d / 5  •  تطوير بـ ٥٠ ألف"%data.level,600,397,580,65,func():
  if data.cash>=50000 and data.level<5:
   data.cash-=50000
   data.level+=1
   save()
   garage())
 label("الرصيد "+str(int(data.cash))+" د.ع",600,477,580,55)
 button("حفظ ورجوع",600,554,580,76,func():
  art.save_png("user://paint.png")
  save()
  home(),true)

func remember():
 undo.append(art.duplicate())
 if undo.size()>12:undo.pop_front()

func import_art():
 var fd=FileDialog.new()
 fd.access=FileDialog.ACCESS_FILESYSTEM
 fd.file_mode=FileDialog.FILE_MODE_OPEN_FILE
 fd.filters=PackedStringArray(["*.png,*.jpg,*.jpeg ; PNG JPG"])
 fd.use_native_dialog=true
 ui.add_child(fd)
 fd.file_selected.connect(func(path):
  var im=Image.load_from_file(path)
  if im and not im.is_empty():
   remember()
   im.convert(Image.FORMAT_RGBA8)
   im.resize(384,384)
   art=im
   tex.update(art))
 fd.popup_centered_ratio(.8)

func paint_input(e):
 if e is InputEventMouseButton or e is InputEventScreenTouch:
  if not e.pressed:
   prev=Vector2i(-1,-1)
   return
  remember()
  prev=Vector2i(e.position)
 elif not (e is InputEventMouseMotion or e is InputEventScreenDrag):return
 if prev.x<0:return
 var p=Vector2i(e.position.clamp(Vector2.ZERO,Vector2(383,383)))
 var steps=maxi(1,ceili(Vector2(prev).distance_to(p)))
 for i in steps+1:
  var point=Vector2(prev).lerp(Vector2(p),float(i)/steps)
  art.fill_rect(Rect2i(Vector2i(point)-Vector2i(4,4),Vector2i(9,9)).intersection(Rect2i(0,0,384,384)),ink)
 prev=p
 tex.update(art)

func mat(key):
 if mats.has(key):return mats[key]
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(key)
 if key=="a6bccc":
  m.metallic=.78
  m.roughness=.23
 if key in ["ff2727","ffb835","fefddd"]:
  m.emission_enabled=true
  m.emission=m.albedo_color
  m.emission_energy_multiplier=3.5
 if key=="508541":
  m.subsurf_scatter_enabled=true
  m.subsurf_scatter_strength=.48
 mats[key]=m
 return m

func mesh(parent,resource,pos,key):
 var item=MeshInstance3D.new()
 item.mesh=resource
 item.position=pos
 item.material_override=mat(key)
 parent.add_child(item)
 return item

func box(parent,pos,size,key):
 var b=BoxMesh.new()
 b.size=size
 return mesh(parent,b,pos,key)

func vehicle(big,paint,mine=false):
 var root=Node3D.new()
 world.add_child(root)
 var chrome="a6bccc"
 var black="131923"
 var body=Node3D.new()
 root.add_child(body)
 if big:
  box(root,Vector3(0,1.8,-4.8),Vector3(2.5,2.9,2.2),paint)
  box(root,Vector3(0,2.3,-4.8),Vector3(2.54,.85,2.24),"1c3545")
  box(root,Vector3(0,3.35,-4.8),Vector3(2.55,.27,2.28),chrome)
  box(body,Vector3(0,2.45,0),Vector3(2.62,3.12,7.2),paint)
  for j in 13:
   for side in [-1,1]:
    box(body,Vector3(side*1.32,2.45,j*.56-3.36),Vector3(.04,3,.05),chrome)
  box(body,Vector3(0,2.45,3.62),Vector3(2.45,2.91,.08),"143347")
  if mine:
   var q=QuadMesh.new()
   q.size=Vector2(2.25,2.25)
   var art_node=mesh(body,q,Vector3(0,2.49,3.68),black)
   var m=StandardMaterial3D.new()
   m.albedo_texture=tex
   m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   art_node.material_override=m
  for j in 9:
   var lamp=box(body,Vector3(j*.29-1.16,3.95,3.69),Vector3(.16,.09,.08),"ffb835")
   if mine:lightbar.append(lamp)
  for y in [.84,1.16,3.79]:
   box(body,Vector3(0,y,3.68),Vector3(2.69,.09,.13),chrome)
 else:
  box(body,Vector3(0,.68,0),Vector3(1.9,.74,4.1),paint)
  box(body,Vector3(0,1.27,0),Vector3(1.75,.6,2.43),"193247")
  box(body,Vector3(0,1.59,0),Vector3(1.8,.09,2.52),paint)
 for side in [-1,1]:
  box(body,Vector3(side*(1.02 if big else .7),.68,3.62 if big else 2.07),Vector3(.4,.18,.12),"ff2727")
  for z in ([-5,1.6,2.8] if big else [-1.35,1.35]):
   var c=CylinderMesh.new()
   c.top_radius=.56 if big else .38
   c.bottom_radius=c.top_radius
   c.height=.39
   c.radial_segments=16
   var wheel=mesh(root if z==-5 else body,c,Vector3(side*(1.14 if big else .84),c.top_radius,z),black)
   wheel.rotation.z=PI*.5
   box(wheel,Vector3.ZERO,Vector3(.13,.43,.55),chrome)
   if mine:wheels.append(wheel)
 if mine:
  var beam=SpotLight3D.new()
  beam.position=Vector3(0,2,-6)
  beam.rotation.x=-.18
  beam.spot_range=42
  beam.spot_angle=34
  beam.light_energy=9
  root.add_child(beam)
 return root

func terrain():
 var sand=PlaneMesh.new()
 sand.size=Vector2(370,480)
 sand.subdivide_width=120
 sand.subdivide_depth=170
 var floor_node=mesh(world,sand,Vector3(0,-.18,-190),"c29559")
 var m=ShaderMaterial.new()
 m.shader=load("res://sand.gdshader")
 floor_node.material_override=m
 surface=m
 var n=FastNoiseLite.new()
 n.frequency=.09
 var noise=n.get_image(256,256)
 var normal=noise.duplicate()
 normal.bump_map_to_normal_map(2.2)
 m.set_shader_parameter("detail",ImageTexture.create_from_image(noise))
 m.set_shader_parameter("normals",ImageTexture.create_from_image(normal))
 m.set_shader_parameter("north",to>=1 and to<=6)
 dust=GPUParticles3D.new()
 dust.amount=130 if data.high else 32
 dust.lifetime=.85
 var process=ParticleProcessMaterial.new()
 process.direction=Vector3(0,.35,1)
 process.spread=28
 process.initial_velocity_min=4
 process.initial_velocity_max=9
 process.gravity=Vector3(0,-3,0)
 process.scale_min=.06
 process.scale_max=.26
 process.color=Color("e7bf88")
 dust.process_material=process
 dust.draw_pass_1=BoxMesh.new()
 world.add_child(dust)
 var layer=CanvasLayer.new()
 layer.layer=-1
 world.add_child(layer)
 effect=ColorRect.new()
 layer.add_child(effect)
 effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 effect.mouse_filter=Control.MOUSE_FILTER_IGNORE
 effect.material=ShaderMaterial.new()
 effect.material.shader=load("res://speed.gdshader")

func scenery():
 for j in 52:
  var segment=Node3D.new()
  world.add_child(segment)
  road.append(segment)
  box(segment,Vector3(0,-.07,0),Vector3(14,.14,8.55),"343944")
  for a in [-1,1]:
   box(segment,Vector3(a*2,.016,0),Vector3(.14,.02,4),"ecead7")
   box(segment,Vector3(a*6.3,.016,0),Vector3(.14,.02,8.55),"efb943")
   if j%3==0:
    var p=Node3D.new()
    segment.add_child(p)
    p.position.x=a*10
    if j%12==0 and a==1:
     box(p,Vector3(0,2,0),Vector3(.18,4,.18),"a6bccc")
     box(p,Vector3(0,4.4,0),Vector3(6,1.9,.17),"076753")
     var sign=Label3D.new()
     p.add_child(sign)
     sign.text=CITIES[to]+" ↑"
     sign.font_size=80
     sign.pixel_size=.012
     sign.position=Vector3(0,4.4,.1)
    elif to==9 or j%4==2:
     box(p,Vector3(0,3,0),Vector3(.17,6,.17),"788797")
     box(p,Vector3(-a,6,0),Vector3(2.2,.16,.38),"fefddd")
    else:
     box(p,Vector3(0,2.8,0),Vector3(.43,5.6,.43),"79432b")
     for k in 7:
      var frond=box(p,Vector3(0,5.6,0),Vector3(.58,.19,4.8),"508541")
      frond.rotation=Vector3(.38,k*TAU/7,0)
    if j%2==0:
     var high=4+j%13
     box(segment,Vector3(a*24,high*.5,0),Vector3(10,high,12),"c19a72")

func start():
 for n in world.get_children():
  world.remove_child(n)
  n.queue_free()
 for list in [road,cars,lightbar,wheels]:list.clear()
 world.visible=true
 clear_ui()
 apply_light()
 terrain()
 scenery()
 truck=vehicle(true,data.color,true)
 enemy=vehicle(true,"bd243c")
 enemy.visible=mode!=2
 for i in 9:
  cars.append({"node":vehicle(false,["d2d7dc","f0b420","19698a"][i%3]),"z":95+i*68,"lane":randi_range(-1,1),"v":12+i*1.35,"hit":false})
 integrity=100
 speed=0
 distance=0
 lane=0
 lateral=0
 tail=0
 rival=15
 rival_lane=-1
 rival_x=-4
 rival_v=0
 cooldown=0
 slip=0
 time=0
 engine.stream_paused=false
 driving=true
 paused=false
 if data.sound:engine.play()
 show_hud()
 update_scene(0)

func show_hud():
 clear_ui()
 panel(20,12,1240,79,"071826dc")
 button("Ⅱ",32,24,75,54,pause_game)
 button("كاميرا",120,24,115,54,cycle)
 hud=label("",240,19,990,53,24)
 meter=ProgressBar.new()
 meter.show_percentage=false
 meter.max_value=goal
 place(meter,250,73,970,9)
 notice=label("ثبّت البنزين حتى تتحرك التريلة",280,128,720,65,30,"ffca63")
 for i in 4:
  var b=button(["◀","▶","بريك","بنزين"][i],[35,196,930,1091][i],550,148,126,Callable(),i==3,28)
  b.mouse_filter=Control.MOUSE_FILTER_IGNORE

func cycle():
 data.cam=(int(data.cam)+1)%3
 save()

func pause_game():
 paused=true
 engine.stream_paused=true
 clear_ui()
 panel(0,0,4000,2400,"06131dcc")
 button("متابعة",400,210,480,85,func():
  paused=false
  engine.stream_paused=false
  show_hud(),true)
 button("إعادة الرحلة",400,320,480,85,start)
 button("رجوع للخريطة",400,430,480,85,home)

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and driving and not paused:pause_game()

func _input(e):
 if not driving:return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE:
   if not paused:pause_game()
   else:
    paused=false
    engine.stream_paused=false
    show_hud()
   return
  if paused:return
  if e.keycode in [KEY_A,KEY_LEFT]:shift(-1)
  if e.keycode in [KEY_D,KEY_RIGHT]:shift(1)
  if e.keycode==KEY_C:cycle()
 if paused:return
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=-1):
  var id=e.index if e is InputEventScreenTouch else -1
  held.erase(id)
  if e.pressed:
   for j in 4:
    if Rect2([35,196,930,1091][j],550,148,126).has_point(e.position):
     held[id]=j
     if j<2:shift(-1 if j==0 else 1)

func shift(dir):
 lane=clampi(lane+dir,-1,1)

func bend(z):
 return 8*sin(z*.014)+3*sin(z*.027)

func update_scene(dt):
 var base=bend(distance)
 for i in road.size():
  var z=i*8-32-fmod(distance,8)
  var part=road[i]
  part.position=Vector3(bend(distance+z)-base,0,-z)
  part.rotation.y=-atan((bend(distance+z+4)-bend(distance+z-4))/8)
 for c in cars:
  c.node.position=Vector3(bend(c.z)-base+c.lane*4,0,distance-c.z)
  c.node.visible=c.z-distance<340
 truck.position.x=lateral
 truck.get_child(0).position.x=tail-lateral
 truck.get_child(0).rotation.y=(tail-lateral)*.14
 truck.rotation.z=(lateral-lane*4)*.015
 for wheel in wheels:wheel.rotate_object_local(Vector3.UP,-speed*dt/.56)
 for i in lightbar.size():lightbar[i].visible=(int(time*9)+i)%4!=0
 enemy.position=Vector3(bend(rival)-base+rival_x,0,distance-rival)
 enemy.rotation.z=(rival_x-rival_lane*4)*.018
 dust.position=Vector3(tail,.32,3.6)
 dust.amount_ratio=.27+.73*slip
 dust.emitting=speed>9 and (to==9 or abs(lateral-tail)>.36)
 surface.set_shader_parameter("meters",distance)
 effect.visible=data.high and speed>32
 if effect.visible:effect.material.set_shader_parameter("speed",clampf((speed-32)/20,0,1))
 cam.fov=64+speed*.27
 cam.position=[Vector3(lateral*.6,6.5,13),Vector3(lateral*.42,10,18),Vector3(lateral,2.5,-6.1)][int(data.cam)]
 cam.look_at(Vector3(bend(distance+26)-base+lateral*.64,1,-23))
 engine.pitch_scale=.68+speed*.037
 hud.text="%s   •   %d كم/س   •   الحمولة %d%%   •   "%[CITIES[to],speed*3.6,integrity]+(("%d م"%distance) if mode==2 else ("%d م   •   "%maxi(0,goal-int(distance))+("الأول" if distance>rival else "الثاني")))
 meter.value=distance if mode!=2 else fmod(distance,goal)
 notice.visible=time==0

func _physics_process(dt):
 if not driving or paused:return
 var axis=Input.get_joy_axis(0,JOY_AXIS_LEFT_X)
 var next_stick=signi(roundi(axis))
 if next_stick!=0 and next_stick!=stick:shift(next_stick)
 stick=next_stick
 var gas=held.values().has(3) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>.3
 var braking=held.values().has(2) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_SPACE) or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_LEFT)>.3
 step(dt,gas,braking)
 if driving:update_scene(dt)

func step(dt,gas,braking):
 var weight=1.2 if cargo in ["حديد","مكائن"] else 1.0
 var sandy=to==9 and abs(lateral)>2.9 and sin(distance*.051)>.15
 slip=move_toward(slip,1.0 if sandy else 0.0,dt*2.6)
 speed=clampf(speed+dt*(-20/weight if braking else (7+data.level)/weight if gas else -4)-slip*dt*5,0,42+data.level*2)
 if gas or time>0:
  time+=dt
  if mode!=2:drive_rival(dt)
 else:return
 distance+=speed*dt
 lateral=move_toward(lateral,lane*4,dt*(6.4-speed*.022-slip*1.3)/weight)
 tail=lerpf(tail,lateral,minf(1,dt*6))
 for c in cars:
  c.z+=c.v*dt
  if c.z<distance-25 or c.z>distance+730:
   c.z=distance+randf_range(360,600)
   c.lane=randi_range(-1,1)
   c.hit=false
  if not c.hit and abs(c.z-distance)<6 and abs(c.lane*4-tail)<2.16:
   c.hit=true
   speed*=.41
   if mode!=2:integrity-=25 if cargo=="زجاج" else 20
 if integrity<=0:
  result="تلفت الحمولة • حاول مرة ثانية"
  home()
 elif distance>=goal and mode!=2:
  if mode==1 and (int(data.story)+1)%10==0 and rival>distance:
   result="تحدي الفصل • لازم تسبق البرق"
   home()
   return
  var reward=roundi(pay*integrity*.01)+(20000 if distance>=rival else 0)
  data.cash+=reward
  data.city=to
  data.trips+=1
  if mode==1:data.story+=1
  result="وصلت إلى "+CITIES[to]+" • ربحت "+str(reward)+" د.ع"
  if data.story==100 and mode==1:result="مبروك! ختمت القصة وصرت مدير الشركة"
  save()
  home()

func drive_rival(dt):
 cooldown=maxf(0,cooldown-dt)
 var target=29.0+(chapter*.8 if mode==1 else 2.0)
 var gaps=[120.0,120.0,120.0]
 var limits=[target,target,target]
 for c in cars:
  var gap=c.z-rival
  if gap>=-12 and gap<gaps[c.lane+1]:
   gaps[c.lane+1]=maxf(0,gap)
   limits[c.lane+1]=c.v
 var index=rival_lane+1
 if gaps[index]<38 and cooldown<=0:
  for other in [index-1,index+1]:
   if other>=0 and other<3 and gaps[other]>gaps[index]+14 and gaps[other]>20:
    rival_lane=other-1
    cooldown=1.3
    break
 if gaps[index]<21:target=limits[index]*.93
 rival_x=move_toward(rival_x,rival_lane*4,dt*5)
 rival_v=move_toward(rival_v,target,dt*(15 if target<rival_v else 6))
 rival+=rival_v*dt
