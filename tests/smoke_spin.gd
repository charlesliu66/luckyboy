extends SceneTree


func _initialize() -> void:
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	var main := packed_scene.instantiate()
	root.add_child(main)

	await process_frame
	await main._spin()
	await _wait_until_resolved(main)

	if main.gold < 0:
		push_error("Glory/gold should never be negative after an engagement.")
		quit(1)
		return

	print("SMOKE_OK gold=%s spins_left=%s bag=%s" % [main.gold, main.spins_left, main.symbol_bag.size()])
	quit(0)


func _wait_until_resolved(main: Node) -> void:
	for frame in range(120):
		if not main.resolving:
			return
		await process_frame
