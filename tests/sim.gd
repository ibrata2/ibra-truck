extends SceneTree
func _init():
	var road := Road.new()
	road.build(5000.0, 2027, [[-150.0, 450.0]])
	var s := TruckSim.new()
	s.road = road
	s.s = 1000.0
	s.lane = 1
	s.d = Road.lane_center(1)
	s.in_gas = 1.0
	for i in 600:
		s.step(1.0 / 60.0)
		if i % 60 == 0:
			print("t=", i / 60, " v=", snappedf(s.v, 0.01), " rpm=", int(s.rpm), " gear=", s.gear, " shift=", snappedf(s.shift_t, 0.01), " fuel=", snappedf(s.fuel, 0.001))
	quit()
