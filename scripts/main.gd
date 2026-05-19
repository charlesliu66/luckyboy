extends Control

const GRID_COLUMNS := 5
const GRID_ROWS := 4
const SPINS_PER_ROUND := 6
const FINAL_ROUND := 8
const CELL_SIZE := Vector2(92, 76)

var rng := RandomNumberGenerator.new()

var symbol_defs := {
	"minion": {
		"name": "兵线",
		"short": "兵",
		"color": Color(0.68, 0.68, 0.72),
		"value": 1,
		"tags": ["resource", "lane"],
		"description": "+1 推进。同列射手让兵线额外 +1。"
	},
	"blue_buff": {
		"name": "蓝 BUFF",
		"short": "蓝",
		"color": Color(0.18, 0.48, 1.0),
		"value": 0,
		"tags": ["resource", "jungle", "buff"],
		"description": "+1 连携。相邻法师或刺客时额外 +2 荣耀值。"
	},
	"red_buff": {
		"name": "红 BUFF",
		"short": "红",
		"color": Color(0.95, 0.18, 0.12),
		"value": 2,
		"tags": ["resource", "jungle", "buff"],
		"description": "+2 荣耀值。相邻射手或战士时额外 +2。"
	},
	"tyrant": {
		"name": "暴君",
		"short": "龙",
		"color": Color(0.75, 0.37, 1.0),
		"value": 5,
		"tags": ["resource", "objective", "control"],
		"description": "+5 荣耀值。周围有 3 个以上英雄时额外 +5。"
	},
	"arthur": {
		"name": "亚瑟",
		"short": "亚",
		"color": Color(0.78, 0.62, 0.32),
		"value": 2,
		"tags": ["hero", "warrior", "front"],
		"description": "+2 荣耀值。相邻坦克或辅助时额外 +2。"
	},
	"daji": {
		"name": "妲己",
		"short": "妲",
		"color": Color(0.95, 0.35, 0.82),
		"value": 1,
		"tags": ["hero", "mage", "burst"],
		"description": "+1 荣耀值。相邻控制类符号时额外 +4。"
	},
	"luban": {
		"name": "鲁班七号",
		"short": "鲁",
		"color": Color(1.0, 0.76, 0.18),
		"value": 1,
		"tags": ["hero", "marksman"],
		"description": "+1 荣耀值。同排每有一个前排英雄，额外 +2。"
	},
	"li_bai": {
		"name": "李白",
		"short": "李",
		"color": Color(0.55, 0.78, 1.0),
		"value": 0,
		"tags": ["hero", "assassin"],
		"description": "相邻蓝 BUFF 或野区资源时 +6 荣耀值。"
	},
	"zhang_fei": {
		"name": "张飞",
		"short": "张",
		"color": Color(0.38, 0.78, 0.36),
		"value": 1,
		"tags": ["hero", "tank", "front", "control"],
		"description": "+1 荣耀值。相邻射手结算时额外 +2。"
	},
	"cai_wenji": {
		"name": "蔡文姬",
		"short": "蔡",
		"color": Color(0.46, 0.95, 0.74),
		"value": 1,
		"tags": ["hero", "support"],
		"description": "+1 荣耀值。相邻英雄越多收益越高。"
	},
	"sun_wukong": {
		"name": "孙悟空",
		"short": "悟",
		"color": Color(1.0, 0.5, 0.18),
		"value": 2,
		"tags": ["hero", "assassin", "burst"],
		"description": "+2 荣耀值。连携达到 x1.4 后额外 +5。"
	},
	"hou_yi": {
		"name": "后羿",
		"short": "后",
		"color": Color(0.9, 0.85, 0.28),
		"value": 2,
		"tags": ["hero", "marksman"],
		"description": "+2 荣耀值。同列每有一条兵线，额外 +1。"
	}
}

var relic_defs := {
	"endless_blade": {
		"name": "无尽战刃",
		"description": "射手和刺客有 25% 概率暴击，单格收益翻倍。"
	},
	"scholars_wrath": {
		"name": "博学者之怒",
		"description": "法师符号收益 +50%，向上取整。"
	},
	"po_jun": {
		"name": "破军",
		"description": "单次交锋基础收益超过目标 50% 时，最终收益 +20%。"
	},
	"guardian_angel": {
		"name": "贤者的庇护",
		"description": "本局第一次失败时免死，并获得 1 次额外交锋。"
	},
	"cold_storm": {
		"name": "极寒风暴",
		"description": "每出现 3 个前排符号，本次连携 +1。"
	},
	"witch_cloak": {
		"name": "魔女斗篷",
		"description": "每次交锋若收益低于 10，额外 +4 稳住局势。"
	},
	"hunting": {
		"name": "狩猎铭文",
		"description": "每次交锋第一个射手额外 +2。"
	},
	"mind_eye": {
		"name": "心眼铭文",
		"description": "法师相邻资源符号时额外 +2。"
	},
	"eagle_eye": {
		"name": "鹰眼铭文",
		"description": "同排射手和战士互相提供 +1。"
	},
	"harmony": {
		"name": "调和铭文",
		"description": "辅助每相邻一个英雄，额外 +1。"
	}
}

var symbol_bag: Array[String] = []
var current_grid: Array[String] = []
var rewards: Array[Dictionary] = []
var relics_owned: Array[String] = []

var gold := 0
var target := 35
var round_index := 1
var spins_left := SPINS_PER_ROUND
var running := true
var resolving := false
var guardian_used := false

var root_box: VBoxContainer
var grid: GridContainer
var cell_panels: Array[PanelContainer] = []
var cell_labels: Array[Label] = []
var gold_label: Label
var target_label: Label
var spins_label: Label
var round_label: Label
var combo_label: Label
var spin_button: Button
var reward_box: HBoxContainer
var log_label: RichTextLabel
var detail_label: RichTextLabel
var relic_label: RichTextLabel
var floating_layer: Control
var flash_rect: ColorRect


func _ready() -> void:
	rng.randomize()
	_build_ui()
	_new_run()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.045, 0.052, 0.06)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	flash_rect = ColorRect.new()
	flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(flash_rect)

	root_box = VBoxContainer.new()
	root_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_box.add_theme_constant_override("separation", 14)
	root_box.offset_left = 24
	root_box.offset_top = 18
	root_box.offset_right = -24
	root_box.offset_bottom = -18
	add_child(root_box)

	var title := Label.new()
	title.text = "王者荣耀：峡谷轮盘"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	root_box.add_child(title)

	var top_bar := HBoxContainer.new()
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_theme_constant_override("separation", 22)
	root_box.add_child(top_bar)

	round_label = _make_stat_label()
	gold_label = _make_stat_label()
	target_label = _make_stat_label()
	spins_label = _make_stat_label()
	combo_label = _make_stat_label()

	top_bar.add_child(round_label)
	top_bar.add_child(gold_label)
	top_bar.add_child(target_label)
	top_bar.add_child(spins_label)
	top_bar.add_child(combo_label)

	var play_row := HBoxContainer.new()
	play_row.alignment = BoxContainer.ALIGNMENT_CENTER
	play_row.add_theme_constant_override("separation", 18)
	play_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(play_row)

	grid = GridContainer.new()
	grid.columns = GRID_COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	play_row.add_child(grid)

	for index in range(GRID_COLUMNS * GRID_ROWS):
		var cell := _make_cell()
		cell_panels.append(cell)
		cell_labels.append(cell.get_node("SymbolLabel") as Label)
		grid.add_child(cell)

	var side_panel := VBoxContainer.new()
	side_panel.custom_minimum_size = Vector2(300, 0)
	side_panel.add_theme_constant_override("separation", 12)
	play_row.add_child(side_panel)

	spin_button = Button.new()
	spin_button.text = "发起交锋"
	spin_button.custom_minimum_size = Vector2(260, 58)
	spin_button.add_theme_font_size_override("font_size", 24)
	spin_button.pressed.connect(_spin)
	side_panel.add_child(spin_button)

	detail_label = RichTextLabel.new()
	detail_label.bbcode_enabled = true
	detail_label.scroll_active = false
	detail_label.custom_minimum_size = Vector2(280, 150)
	side_panel.add_child(detail_label)

	relic_label = RichTextLabel.new()
	relic_label.bbcode_enabled = true
	relic_label.fit_content = true
	relic_label.scroll_active = false
	relic_label.custom_minimum_size = Vector2(280, 110)
	side_panel.add_child(relic_label)

	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.scroll_active = false
	log_label.custom_minimum_size = Vector2(280, 230)
	side_panel.add_child(log_label)

	reward_box = HBoxContainer.new()
	reward_box.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_box.add_theme_constant_override("separation", 12)
	root_box.add_child(reward_box)

	floating_layer = Control.new()
	floating_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	floating_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(floating_layer)


func _make_stat_label() -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 20)
	return label


func _make_cell() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Cell"
	panel.custom_minimum_size = CELL_SIZE
	panel.pivot_offset = CELL_SIZE / 2.0
	panel.add_theme_stylebox_override("panel", _cell_style(Color(0.11, 0.13, 0.15)))

	var label := Label.new()
	label.name = "SymbolLabel"
	label.text = "?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 22)
	panel.add_child(label)

	return panel


func _cell_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(1, 1, 1, 0.08)
	return style


func _new_run() -> void:
	symbol_bag = [
		"minion", "minion", "minion", "minion", "minion",
		"arthur", "arthur",
		"daji", "daji",
		"luban",
		"zhang_fei",
		"blue_buff",
		"red_buff",
		"tyrant"
	]
	current_grid.clear()
	rewards.clear()
	relics_owned.clear()
	gold = 0
	target = 35
	round_index = 1
	spins_left = SPINS_PER_ROUND
	running = true
	resolving = false
	guardian_used = false
	spin_button.text = "发起交锋"
	spin_button.disabled = false
	_clear_rewards()
	_roll_grid(false)
	_update_grid_visuals()
	_update_hud(0)
	_update_detail_panel({})
	_log("[b]目标：[/b]在交锋次数耗尽前完成推进目标。\n每次交锋后选择英雄、资源或装备，组出更强连携。")


func _spin() -> void:
	if resolving or not running:
		if not running:
			_new_run()
		return

	resolving = true
	spin_button.disabled = true
	_clear_rewards()
	_log("峡谷交锋开始...")

	await _play_spin_roll()
	_roll_grid(true)
	var result := _resolve_grid()
	await _animate_payout(result)

	gold += result.final_total
	spins_left -= 1
	_update_hud(result.combo)

	if spins_left <= 0:
		_resolve_deadline()
	else:
		_create_reward_choices(false)

	resolving = false


func _roll_grid(animated: bool) -> void:
	current_grid.clear()
	for index in range(GRID_COLUMNS * GRID_ROWS):
		current_grid.append(symbol_bag[rng.randi_range(0, symbol_bag.size() - 1)])
		if animated:
			_set_cell_visual(index, current_grid[index])


func _play_spin_roll() -> void:
	for tick in range(10):
		for index in range(GRID_COLUMNS * GRID_ROWS):
			var symbol_id := symbol_bag[rng.randi_range(0, symbol_bag.size() - 1)]
			_set_cell_visual(index, symbol_id)
		await get_tree().create_timer(0.026 + float(tick) * 0.006).timeout


func _resolve_grid() -> Dictionary:
	var total := 0
	var combo := _base_combo_from_grid()
	var marksman_seen := false
	var events: Array[String] = []
	var cell_payouts: Array[int] = []
	cell_payouts.resize(GRID_COLUMNS * GRID_ROWS)
	cell_payouts.fill(0)

	if combo > 0:
		events.append("蓝 BUFF / 前排羁绊提供连携 +%s" % combo)

	for index in range(current_grid.size()):
		var symbol_id := current_grid[index]
		var value: int = symbol_defs[symbol_id].value
		var payout := value

		if symbol_id == "minion":
			var column_marksmen := _count_in_column_with_tag(index % GRID_COLUMNS, "marksman")
			payout += column_marksmen
			if column_marksmen > 0:
				events.append("兵线被同列射手推进：+%s" % column_marksmen)
		elif symbol_id == "blue_buff":
			var casters := _count_adjacent_with_any_tag(index, ["mage", "assassin"], 1)
			payout += casters * 2
			if casters > 0:
				events.append("蓝 BUFF 支援法刺：+%s" % (casters * 2))
		elif symbol_id == "red_buff":
			var carries := _count_adjacent_with_any_tag(index, ["marksman", "warrior"], 1)
			payout += carries * 2
			if carries > 0:
				events.append("红 BUFF 压制生效：+%s" % (carries * 2))
		elif symbol_id == "tyrant":
			var heroes := _count_adjacent_with_tag(index, "hero", 1)
			if heroes >= 3:
				payout += 5
				events.append("暴君团战集结：+5")
		elif symbol_id == "arthur":
			if _count_adjacent_with_any_tag(index, ["tank", "support"], 1) > 0:
				payout += 2
				events.append("亚瑟获得前排支援：+2")
		elif symbol_id == "daji":
			if _count_adjacent_with_tag(index, "control", 1) > 0:
				payout += 4
				events.append("妲己控制爆发：+4")
			if _has_relic("mind_eye") and _count_adjacent_with_tag(index, "resource", 1) > 0:
				payout += 2
				events.append("心眼铭文触发：+2")
		elif symbol_id == "luban":
			var frontliners := _count_in_row_with_tag(int(index / GRID_COLUMNS), "front")
			var protected_by := _count_adjacent(index, "zhang_fei", 1)
			payout += frontliners * 2 + protected_by * 2
			if frontliners > 0:
				events.append("鲁班七号被前排保护：+%s" % (frontliners * 2))
			if protected_by > 0:
				events.append("张飞保护鲁班七号：+%s" % (protected_by * 2))
		elif symbol_id == "li_bai":
			var jungle_links := _count_adjacent(index, "blue_buff", 1) + _count_adjacent_with_tag(index, "jungle", 1)
			if jungle_links > 0:
				payout += 6
				events.append("李白野区收割：+6")
		elif symbol_id == "zhang_fei":
			if _count_adjacent_with_tag(index, "marksman", 1) > 0:
				payout += 2
				events.append("张飞开团保护射手：+2")
		elif symbol_id == "cai_wenji":
			var nearby_heroes := _count_adjacent_with_tag(index, "hero", 1)
			payout += nearby_heroes
			if _has_relic("harmony"):
				payout += nearby_heroes
			if nearby_heroes > 0:
				events.append("蔡文姬团队回复：+%s" % (nearby_heroes * (2 if _has_relic("harmony") else 1)))
		elif symbol_id == "sun_wukong":
			if combo >= 4:
				payout += 5
				events.append("孙悟空连携暴起：+5")
		elif symbol_id == "hou_yi":
			var lane_support := _count_in_column(index % GRID_COLUMNS, "minion")
			var protected := _count_adjacent(index, "zhang_fei", 1)
			payout += lane_support + protected * 2
			if lane_support > 0:
				events.append("后羿借兵线输出：+%s" % lane_support)
			if protected > 0:
				events.append("张飞保护后羿：+%s" % (protected * 2))

		if _has_relic("scholars_wrath") and _has_tag(symbol_id, "mage"):
			payout = int(ceil(float(payout) * 1.5))
			events.append("博学者之怒强化法师")
		if _has_relic("eagle_eye") and (_has_tag(symbol_id, "marksman") or _has_tag(symbol_id, "warrior")):
			if _row_has_tag(int(index / GRID_COLUMNS), "marksman") and _row_has_tag(int(index / GRID_COLUMNS), "warrior"):
				payout += 1
				events.append("鹰眼铭文同排触发：+1")
		if _has_relic("hunting") and _has_tag(symbol_id, "marksman") and not marksman_seen:
			payout += 2
			marksman_seen = true
			events.append("狩猎铭文强化首个射手：+2")
		if _has_relic("endless_blade") and (_has_tag(symbol_id, "marksman") or _has_tag(symbol_id, "assassin")):
			if rng.randf() < 0.25 and payout > 0:
				payout *= 2
				events.append("无尽战刃暴击：%s 收益翻倍" % symbol_defs[symbol_id].name)

		cell_payouts[index] = payout
		total += payout

	if _has_relic("witch_cloak") and total < 10:
		total += 4
		events.append("魔女斗篷稳住劣势：+4")

	var multiplier := 1.0 + float(combo) * 0.10
	if _has_relic("po_jun") and total >= target / 2:
		multiplier += 0.2
		events.append("破军追击：最终收益 +20%")
	var final_total := int(round(float(total) * multiplier))
	return {
		"base_total": total,
		"combo": combo,
		"multiplier": multiplier,
		"final_total": final_total,
		"events": events,
		"cell_payouts": cell_payouts
	}


func _animate_payout(result: Dictionary) -> void:
	var cell_payouts: Array = result.cell_payouts
	for index in range(cell_payouts.size()):
		var payout: int = cell_payouts[index]
		if payout <= 0:
			continue
		_pulse_cell(index)
		_float_text("+%s" % payout, _cell_center(index), Color(1.0, 0.88, 0.3), false)
		await get_tree().create_timer(0.035).timeout

	if result.combo > 0:
		_float_text("连携 x%.1f" % result.multiplier, Vector2(410, 126), Color(1.0, 0.55, 0.18), true)
		await get_tree().create_timer(0.16).timeout

	var payout_ratio := float(result.final_total) / float(max(target, 1))
	if payout_ratio >= 1.0:
		_trigger_jackpot("五连绝世 +%s" % result.final_total, Color(1.0, 0.88, 0.28), 18.0)
		await get_tree().create_timer(0.18).timeout
	elif payout_ratio >= 0.5:
		_trigger_jackpot("团战优势 +%s" % result.final_total, Color(0.42, 0.95, 1.0), 10.0)
		await get_tree().create_timer(0.12).timeout
	else:
		_float_text("+%s 荣耀" % result.final_total, Vector2(430, 210), Color(0.95, 0.88, 0.55), true)

	var summary := "基础: %s  连携: x%.1f  最终: %s" % [
		result.base_total,
		result.multiplier,
		result.final_total
	]
	var events: Array = result.events
	if events.size() > 0:
		summary += "\n- " + "\n- ".join(events.slice(0, 5))
	_log(summary)
	_update_detail_panel(result)
	await get_tree().create_timer(0.22).timeout


func _pulse_cell(index: int) -> void:
	var cell := cell_panels[index]
	var tween := create_tween()
	tween.tween_property(cell, "scale", Vector2(1.08, 1.08), 0.045)
	tween.tween_property(cell, "scale", Vector2.ONE, 0.09)


func _trigger_jackpot(text: String, color: Color, shake_strength: float) -> void:
	_float_text(text, Vector2(360, 220), color, true)
	_flash(color, 0.22, 0.38)
	_shake_screen(shake_strength, 0.24)
	_burst(Vector2(520, 260), 28, color)


func _flash(color: Color, alpha: float, duration: float) -> void:
	flash_rect.color = Color(color.r, color.g, color.b, alpha)
	var tween := create_tween()
	tween.tween_property(flash_rect, "color:a", 0.0, duration)


func _shake_screen(strength: float, duration: float) -> void:
	var original := root_box.position
	var tween := create_tween()
	for index in range(6):
		var offset := Vector2(
			rng.randf_range(-strength, strength),
			rng.randf_range(-strength * 0.55, strength * 0.55)
		)
		tween.tween_property(root_box, "position", original + offset, duration / 6.0)
	tween.tween_property(root_box, "position", original, 0.04)


func _burst(position: Vector2, count: int, color: Color) -> void:
	for index in range(count):
		var particle := ColorRect.new()
		particle.color = color
		particle.size = Vector2(6, 6)
		particle.position = position
		floating_layer.add_child(particle)

		var angle := rng.randf_range(0.0, TAU)
		var distance := rng.randf_range(36.0, 130.0)
		var target_position := position + Vector2(cos(angle), sin(angle)) * distance
		var tween := create_tween()
		tween.tween_property(particle, "position", target_position, rng.randf_range(0.35, 0.62))
		tween.parallel().tween_property(particle, "modulate:a", 0.0, 0.55)
		tween.tween_callback(particle.queue_free)


func _float_text(text: String, position: Vector2, color: Color, big: bool) -> void:
	var label := Label.new()
	label.text = text
	label.position = position
	label.modulate = color
	label.add_theme_font_size_override("font_size", 34 if big else 20)
	floating_layer.add_child(label)

	var tween := create_tween()
	tween.tween_property(label, "position", position + Vector2(0, -34 if big else -22), 0.5)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(label.queue_free)


func _cell_center(index: int) -> Vector2:
	var cell := cell_panels[index]
	return cell.global_position + CELL_SIZE * 0.36


func _resolve_deadline() -> void:
	if gold >= target:
		gold -= target
		if round_index >= FINAL_ROUND:
			running = false
			spin_button.text = "再来一局"
			spin_button.disabled = false
			_update_hud(0)
			_trigger_jackpot("击破水晶", Color(1.0, 0.88, 0.28), 20.0)
			_log("[color=#8fffd2][b]胜利！[/b][/color]\n你完成最终推进，击破水晶。剩余荣耀值：%s。" % gold)
			return
		round_index += 1
		target = int(round(float(target) * 1.38 + 18.0))
		spins_left = SPINS_PER_ROUND
		_update_hud(0)
		_log("[color=#8fffd2]推进目标达成。[/color] 峡谷进入下一阶段。")
		_create_reward_choices(round_index % 3 == 0)
	else:
		if _has_relic("guardian_angel") and not guardian_used:
			guardian_used = true
			spins_left = 1
			_update_hud(0)
			_log("[color=#8fffd2]贤者的庇护触发。[/color]\n水晶守住了，你获得 1 次额外交锋。")
			_create_reward_choices(false)
			return
		running = false
		spin_button.text = "重新开局"
		spin_button.disabled = false
		_log("[color=#ff6b6b][b]水晶被破。[/b][/color]\n推进目标 %s，当前荣耀值 %s。" % [target, gold])


func _create_reward_choices(force_relic: bool) -> void:
	_clear_rewards()
	rewards.clear()

	if force_relic:
		var relic_pool: Array = []
		for relic_id in relic_defs.keys():
			if not relics_owned.has(relic_id):
				relic_pool.append(relic_id)
		relic_pool.shuffle()
		if relic_pool.is_empty():
			for index in range(3):
				rewards.append({"kind": "symbol", "id": _random_reward_symbol()})
		else:
			for index in range(min(3, relic_pool.size())):
				rewards.append({"kind": "relic", "id": relic_pool[index]})
	else:
		for index in range(3):
			rewards.append({"kind": "symbol", "id": _random_reward_symbol()})

	for index in range(rewards.size()):
		var reward := rewards[index]
		var button := Button.new()
		button.custom_minimum_size = Vector2(230, 96)
		button.add_theme_font_size_override("font_size", 17)
		button.text = _reward_text(reward)
		button.tooltip_text = _reward_tooltip(reward)
		if reward.kind == "symbol":
			var symbol: Dictionary = symbol_defs[reward.id]
			button.add_theme_color_override("font_color", symbol.color.lightened(0.45))
		button.pressed.connect(_choose_reward.bind(index))
		reward_box.add_child(button)

	var skip := Button.new()
	skip.text = "跳过\n+3 荣耀值"
	skip.custom_minimum_size = Vector2(120, 96)
	skip.pressed.connect(_skip_reward)
	reward_box.add_child(skip)

	spin_button.disabled = true
	_log("选择一个英雄、资源或装备。")


func _reward_text(reward: Dictionary) -> String:
	if reward.kind == "relic":
		var relic: Dictionary = relic_defs[reward.id]
		return "装备 / 铭文\n%s\n%s" % [relic.name, relic.description]

	var symbol: Dictionary = symbol_defs[reward.id]
	return "%s\n%s [%s]\n%s" % [_symbol_tier(reward.id), symbol.name, symbol.short, symbol.description]


func _reward_tooltip(reward: Dictionary) -> String:
	if reward.kind == "relic":
		var relic: Dictionary = relic_defs[reward.id]
		return "%s: %s" % [relic.name, relic.description]

	var symbol: Dictionary = symbol_defs[reward.id]
	return "%s: %s" % [symbol.name, symbol.description]


func _symbol_tier(symbol_id: String) -> String:
	if symbol_id == "li_bai" or symbol_id == "sun_wukong" or symbol_id == "tyrant" or symbol_id == "hou_yi":
		return "稀有"
	if symbol_id == "daji" or symbol_id == "luban" or symbol_id == "zhang_fei" or symbol_id == "cai_wenji" or symbol_id == "red_buff":
		return "进阶"
	return "基础"


func _choose_reward(index: int) -> void:
	if index < 0 or index >= rewards.size():
		return

	var reward := rewards[index]
	if reward.kind == "relic":
		if not relics_owned.has(reward.id):
			relics_owned.append(reward.id)
		_log("获得装备/铭文：[b]%s[/b]" % relic_defs[reward.id].name)
	else:
		symbol_bag.append(reward.id)
		_log("加入符号：[b]%s[/b]" % symbol_defs[reward.id].name)

	_clear_rewards()
	_update_hud(0)
	if running:
		spin_button.disabled = false


func _skip_reward() -> void:
	gold += 3
	_clear_rewards()
	_update_hud(0)
	_log("跳过奖励：+3 荣耀值。")
	if running:
		spin_button.disabled = false


func _random_reward_symbol() -> String:
	var pool: Array[String] = [
		"minion", "blue_buff", "red_buff", "tyrant",
		"arthur", "daji", "luban", "li_bai",
		"zhang_fei", "cai_wenji", "sun_wukong", "hou_yi"
	]
	var roll := rng.randf()
	if roll < 0.48:
		pool = ["minion", "minion", "blue_buff", "red_buff", "arthur", "daji"]
	elif roll < 0.82:
		pool = ["luban", "zhang_fei", "cai_wenji", "hou_yi", "red_buff"]
	else:
		pool = ["li_bai", "sun_wukong", "tyrant", "hou_yi", "blue_buff"]
	return pool[rng.randi_range(0, pool.size() - 1)]


func _clear_rewards() -> void:
	for child in reward_box.get_children():
		child.queue_free()


func _update_grid_visuals() -> void:
	for index in range(current_grid.size()):
		_set_cell_visual(index, current_grid[index])


func _set_cell_visual(index: int, symbol_id: String) -> void:
	var symbol: Dictionary = symbol_defs[symbol_id]
	cell_labels[index].text = "%s\n%s" % [symbol.short, symbol.name]
	cell_panels[index].add_theme_stylebox_override("panel", _cell_style(symbol.color.darkened(0.2)))


func _update_hud(combo: int) -> void:
	round_label.text = "阶段 %s：%s" % [round_index, _round_goal_name()]
	gold_label.text = "荣耀值 %s" % gold
	target_label.text = "推进目标 %s" % target
	spins_label.text = "交锋 %s" % spins_left
	combo_label.text = "连携 +%s%%" % (combo * 10)

	if relics_owned.is_empty():
		relic_label.text = "[b]装备 / 铭文[/b]\n尚未获得。"
	else:
		var lines: Array[String] = ["[b]装备 / 铭文[/b]"]
		for relic_id in relics_owned:
			lines.append("- %s" % relic_defs[relic_id].name)
		relic_label.text = "\n".join(lines)


func _update_detail_panel(result: Dictionary) -> void:
	var lines: Array[String] = [
		"[b]荣耀轮盘[/b]",
		"符号池：%s 个" % symbol_bag.size(),
		_bag_summary(),
		"",
		"[b]核心连携[/b]",
		"射手 + 前排 | 法师 + 控制",
		"刺客 + 蓝 BUFF | 暴君 + 多英雄",
	]

	if not result.is_empty():
		lines.append("")
		lines.append("[b]上次交锋[/b]")
		lines.append("基础 %s -> x%.1f -> %s" % [
			result.base_total,
			result.multiplier,
			result.final_total
		])

	detail_label.text = "\n".join(lines)


func _bag_summary() -> String:
	var counts := {}
	for symbol_id in symbol_bag:
		counts[symbol_id] = int(counts.get(symbol_id, 0)) + 1

	var chunks: Array[String] = []
	for symbol_id in symbol_defs.keys():
		if counts.has(symbol_id):
			chunks.append("%s:%s" % [symbol_defs[symbol_id].short, counts[symbol_id]])
	return " ".join(chunks)


func _round_goal_name() -> String:
	var names := [
		"清理兵线",
		"摧毁一塔",
		"争夺暴君",
		"摧毁二塔",
		"争夺主宰",
		"破高地",
		"决胜团战",
		"击破水晶"
	]
	return names[min(round_index - 1, names.size() - 1)]


func _log(text: String) -> void:
	log_label.text = text


func _has_relic(relic_id: String) -> bool:
	return relics_owned.has(relic_id)


func _base_combo_from_grid() -> int:
	var combo := _count_symbol("blue_buff")
	if _has_relic("cold_storm"):
		combo += int(floor(float(_count_symbols_with_tag("front")) / 3.0))
	return combo


func _count_symbol(symbol_id: String) -> int:
	var count := 0
	for current_symbol_id in current_grid:
		if current_symbol_id == symbol_id:
			count += 1
	return count


func _has_tag(symbol_id: String, tag: String) -> bool:
	var symbol: Dictionary = symbol_defs[symbol_id]
	var tags: Array = symbol.tags
	return tags.has(tag)


func _count_symbols_with_tag(tag: String) -> int:
	var count := 0
	for symbol_id in current_grid:
		if _has_tag(symbol_id, tag):
			count += 1
	return count


func _count_adjacent(index: int, symbol_id: String, radius: int) -> int:
	var count := 0
	var center := _index_to_grid(index)
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			if x == center.x and y == center.y:
				continue
			if x < 0 or y < 0 or x >= GRID_COLUMNS or y >= GRID_ROWS:
				continue
			if current_grid[_grid_to_index(Vector2i(x, y))] == symbol_id:
				count += 1
	return count


func _count_adjacent_with_tag(index: int, tag: String, radius: int) -> int:
	var count := 0
	var center := _index_to_grid(index)
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			if x == center.x and y == center.y:
				continue
			if x < 0 or y < 0 or x >= GRID_COLUMNS or y >= GRID_ROWS:
				continue
			var symbol_id := current_grid[_grid_to_index(Vector2i(x, y))]
			if _has_tag(symbol_id, tag):
				count += 1
	return count


func _count_adjacent_with_any_tag(index: int, tags: Array[String], radius: int) -> int:
	var count := 0
	var center := _index_to_grid(index)
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			if x == center.x and y == center.y:
				continue
			if x < 0 or y < 0 or x >= GRID_COLUMNS or y >= GRID_ROWS:
				continue
			var symbol_id := current_grid[_grid_to_index(Vector2i(x, y))]
			for tag in tags:
				if _has_tag(symbol_id, tag):
					count += 1
					break
	return count


func _count_in_column_with_tag(column: int, tag: String) -> int:
	var count := 0
	for y in range(GRID_ROWS):
		if _has_tag(current_grid[_grid_to_index(Vector2i(column, y))], tag):
			count += 1
	return count


func _count_in_row_with_tag(row: int, tag: String) -> int:
	var count := 0
	for x in range(GRID_COLUMNS):
		if _has_tag(current_grid[_grid_to_index(Vector2i(x, row))], tag):
			count += 1
	return count


func _row_has_tag(row: int, tag: String) -> bool:
	return _count_in_row_with_tag(row, tag) > 0


func _count_in_column(column: int, symbol_id: String) -> int:
	var count := 0
	for y in range(GRID_ROWS):
		if current_grid[_grid_to_index(Vector2i(column, y))] == symbol_id:
			count += 1
	return count


func _index_to_grid(index: int) -> Vector2i:
	return Vector2i(index % GRID_COLUMNS, int(index / GRID_COLUMNS))


func _grid_to_index(position: Vector2i) -> int:
	return position.y * GRID_COLUMNS + position.x
