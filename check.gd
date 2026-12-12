extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	var e = InputEventKey.new()
	e.keycode = KEY_SPACE
	e.pressed = true
	g._input(e)
	g.spawn = 10
	g.rock(g.ship-Vector2(0,35),42,Vector2.ZERO)
	g._process(0.016)
	print(g.score," points, fragments ",g.rocks.size())
	for i in 3:
		g.rocks.clear()
		g.shield = 0
		g.rock(g.ship,18,Vector2.ZERO)
		g._process(0.016)
	print("lives ",g.lives," mode ",g.mode)
	g._input(e)
	print("restart ",g.lives," score ",g.score)
	quit()
