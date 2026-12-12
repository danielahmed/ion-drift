extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await create_timer(0.2).timeout
	print(AudioServer.get_output_device_list())
	for key in g.effects:
		g.play_fx(key)
		var peak = -200.0
		for i in 12:
			await create_timer(0.01).timeout
			peak = maxf(peak,AudioServer.get_bus_peak_volume_left_db(0,0))
		print(key," peak ",peak)
		g.effects[key].stop()
		await create_timer(0.12).timeout
	quit()
