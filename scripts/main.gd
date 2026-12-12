# Titik masuk game: membangun layout HUD, kota, HP, dan simulasi.
extends Control

var grid: CityGrid
var phone: PhoneUI
var hud: Label
var tutorial: Tutorial
var timer: Timer
var build_type := "road"
var root_vbox: VBoxContainer

func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("0c1024")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	GameState.changed.connect(_update_hud)
	GameState.message.connect(_on_message)

	var select := PlanetSelect.new()
	select.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(select)
	select.chosen.connect(func(city, planet_id):
		select.queue_free()
		GameState.reset_for_new_city(city, planet_id)
		_start_game())

func _start_game() -> void:
	root_vbox = VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 10)
	add_child(root_vbox)

	hud = Label.new()
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_theme_font_size_override("font_size", 24)
	hud.add_theme_color_override("font_color", Color("ffe3f0"))
	root_vbox.add_child(hud)

	grid = CityGrid.new()
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.custom_minimum_size = Vector2(0, 400)
	root_vbox.add_child(grid)
	grid.cell_clicked.connect(_on_cell_clicked)

	phone = PhoneUI.new()
	root_vbox.add_child(phone)
	phone.build_selected.connect(func(t): build_type = t)
	phone.bulldoze_selected.connect(func(): build_type = "empty")
	phone.settings_changed.connect(_update_hud)

	timer = Timer.new()
	timer.wait_time = 2.0
	timer.autostart = true
	timer.timeout.connect(_on_tick)
	add_child(timer)

	_update_hud()
	if not GameState.tutorial_done:
		tutorial = Tutorial.new()
		tutorial.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		tutorial.offset_top = 90
		tutorial.offset_bottom = 330
		add_child(tutorial)
		tutorial.finished.connect(func(): tutorial = null)

func _on_cell_clicked(cell: Vector2i) -> void:
	if build_type == "empty":
		if grid.cells.erase(cell):
			GameState.money += 25
	else:
		if grid.cells.has(cell):
			return
		if not GameState.can_afford(build_type):
			GameState.message.emit("Sistem", "Uang kurang untuk membangun %s." % GameState.BUILD_NAME[build_type])
			return
		GameState.spend(build_type)
		grid.cells[cell] = build_type
	grid.queue_redraw()
	_update_hud()
	phone.refresh()

func _on_tick() -> void:
	GameState.tick(grid.cells)
	grid.queue_redraw()
	phone.refresh()

func _on_message(_sender: String, _text: String) -> void:
	if phone and phone.current_tab == "pesan":
		phone.refresh()

func _update_hud() -> void:
	if hud == null:
		return
	hud.text = "%s  |  Lv %d  |  %d warga  |  Rp %s" % [
		GameState.city_name, GameState.level, GameState.population, str(GameState.money)]
