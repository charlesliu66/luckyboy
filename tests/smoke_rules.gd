extends SceneTree


func _initialize() -> void:
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	var main := packed_scene.instantiate()
	root.add_child(main)
	await process_frame

	var fixed_grid := [
		"minion", "luban", "zhang_fei", "hou_yi", "minion",
		"daji", "blue_buff", "li_bai", "red_buff", "arthur",
		"tyrant", "arthur", "zhang_fei", "cai_wenji", "luban",
		"minion", "blue_buff", "sun_wukong", "red_buff", "minion"
	]
	main.current_grid.clear()
	for symbol_id in fixed_grid:
		main.current_grid.append(symbol_id)
	main.relics_owned.clear()
	main.target = 35

	var result: Dictionary = main._resolve_grid()
	if not _require(result.base_total == 74, "Expected fixed board base_total to be 74, got %s." % result.base_total):
		return
	if not _require(result.combo == 2, "Expected fixed board combo to be 2, got %s." % result.combo):
		return
	if not _require(result.final_total == 89, "Expected fixed board final_total to be 89, got %s." % result.final_total):
		return

	main.relics_owned.append("po_jun")
	var po_jun_result: Dictionary = main._resolve_grid()
	if not _require(po_jun_result.final_total == 104, "Expected Po Jun final_total to be 104, got %s." % po_jun_result.final_total):
		return

	print("SMOKE_RULES_OK base=%s combo=%s final=%s po_jun=%s" % [
		result.base_total,
		result.combo,
		result.final_total,
		po_jun_result.final_total
	])
	quit(0)


func _require(condition: bool, message: String) -> bool:
	if condition:
		return true

	push_error(message)
	print("SMOKE_RULES_FAIL %s" % message)
	quit(1)
	return false
