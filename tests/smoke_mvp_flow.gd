extends SceneTree

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const EXPECTED_CELLS := 20
const SPIN_TIMEOUT_FRAMES := 420


func _initialize() -> void:
	var choose_main := _instantiate_main()
	if choose_main == null:
		return

	await process_frame
	if not _require(choose_main.current_grid.size() == EXPECTED_CELLS, "Main scene should roll a full 5x4 grid on load."):
		return

	var initial_spins: int = choose_main.spins_left
	if not (await _run_spin_and_wait(choose_main, "reward-choice flow")):
		return

	if not _require(choose_main.spins_left == initial_spins - 1, "A spin should consume exactly one remaining engagement."):
		return
	if not _require(choose_main.rewards.size() == 3, "A normal spin should create three reward choices."):
		return

	var bag_before_choice: int = choose_main.symbol_bag.size()
	choose_main._choose_reward(0)
	await process_frame
	if not _require(choose_main.symbol_bag.size() == bag_before_choice + 1, "Choosing a symbol reward should add one entry to the bag."):
		return

	var choose_spins_after: int = choose_main.spins_left
	var choose_bag_after: int = choose_main.symbol_bag.size()
	choose_main.queue_free()
	await process_frame

	var skip_main := _instantiate_main()
	if skip_main == null:
		return

	await process_frame
	if not _require(skip_main.current_grid.size() == EXPECTED_CELLS, "Second main scene should load for skip flow."):
		return

	var skip_initial_spins: int = skip_main.spins_left
	if not (await _run_spin_and_wait(skip_main, "skip flow")):
		return
	if not _require(skip_main.spins_left == skip_initial_spins - 1, "Skip flow spin should also consume exactly one remaining engagement."):
		return

	var gold_before_skip: int = skip_main.gold
	skip_main._skip_reward()
	await process_frame
	if not _require(skip_main.gold == gold_before_skip + 3, "Skipping a reward should grant 3 glory/gold."):
		return

	print("SMOKE_MVP_OK choose_spins=%s choose_bag=%s skip_spins=%s skip_gold=%s" % [
		choose_spins_after,
		choose_bag_after,
		skip_main.spins_left,
		skip_main.gold
	])
	quit(0)


func _instantiate_main() -> Node:
	var packed_scene := load(MAIN_SCENE_PATH) as PackedScene
	if packed_scene == null:
		_fail("Could not load %s." % MAIN_SCENE_PATH)
		return null

	var main := packed_scene.instantiate()
	root.add_child(main)
	return main


func _run_spin_and_wait(main: Node, label: String) -> bool:
	await main._spin()
	for frame in range(SPIN_TIMEOUT_FRAMES):
		await process_frame
		if not main.resolving:
			return true

	_fail("Timed out waiting for spin to resolve in %s." % label)
	return false


func _require(condition: bool, message: String) -> bool:
	if condition:
		return true

	_fail(message)
	return false


func _fail(message: String) -> void:
	push_error(message)
	print("SMOKE_MVP_FAIL %s" % message)
	quit(1)
