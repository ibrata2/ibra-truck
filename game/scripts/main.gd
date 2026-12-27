extends Node
## يبدّل بين القائمة والرحلة

const MenuScript := preload("res://scripts/menu.gd")
const DriveScript := preload("res://scripts/drive.gd")

var current: Node


var _old_ticks := 60


## الفيزياء مال التريلات مضبوطة على 60 بالثانية (IBRA DRIVE يشتغل 120)
func _enter_tree() -> void:
	_old_ticks = Engine.physics_ticks_per_second
	Engine.physics_ticks_per_second = 60


func _exit_tree() -> void:
	Engine.physics_ticks_per_second = _old_ticks


func _ready() -> void:
	if Game.arg("drive") != "" or Game.arg("s") != "" or Game.arg("test") != "" or Game.arg("legends-test") != "":
		if Game.arg("free") != "":
			Game.trip = Contracts.make_trip("dates", "", "afternoon", "clear", "free")
		elif Game.arg("chapter") != "":
			Game.trip = Contracts.chapter_trip(int(Game.arg("chapter")))
		elif Game.arg("cargo") != "":
			Game.trip = Contracts.make_trip(Game.arg("cargo"), "abu_jasim", Game.arg("time", "afternoon"), Game.arg("weather", "clear"), "delivery")
		goto_drive()
	else:
		goto_menu()
	if Game.arg("shot") != "" and Game.arg("drive") == "" and Game.arg("s") == "":
		_menu_shot()


func _swap(n: Node) -> void:
	if current:
		current.queue_free()
	current = n
	add_child(n)


func goto_menu() -> void:
	var n := Node3D.new()
	n.set_script(MenuScript)
	_swap(n)


func goto_contracts() -> void:
	goto_menu()
	await get_tree().process_frame
	current.call("show_contracts")


func goto_garage() -> void:
	goto_menu()
	await get_tree().process_frame
	current.call("show_garage")


func goto_drive() -> void:
	var n := Node3D.new()
	n.set_script(DriveScript)
	_swap(n)


func _menu_shot() -> void:
	await get_tree().create_timer(float(Game.arg("shot-time", "3"))).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(Game.arg("shot"))
	print("SHOT menu")
	get_tree().quit()
