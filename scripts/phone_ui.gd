# Handphone dengan 7 aplikasi: Tugas, Warga, Kabinet, Build, Pesan, Info, Setting.
class_name PhoneUI
extends PanelContainer

signal build_selected(type: String)
signal bulldoze_selected
signal settings_changed

const TABS := [
	["tugas", "Tugas"], ["warga", "Warga"], ["kabinet", "Kabinet"], ["build", "Build"],
	["pesan", "Pesan"], ["info", "Info"], ["setting", "Setting"],
]
const TAB_COLOR := Color("ff7aa8")

var current_tab := "build"
var selected_build := "road"
var content: VBoxContainer
var title_label: Label
var tab_buttons: Dictionary = {}

func _ready() -> void:
	custom_minimum_size = Vector2(0, 520)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("161d33")
	style.corner_radius_top_left = 36
	style.corner_radius_top_right = 36
	style.border_width_top = 4
	style.border_color = TAB_COLOR
	add_theme_stylebox_override("panel", style)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 26)
	title_label.add_theme_color_override("font_color", TAB_COLOR)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	root.add_child(bar)
	for t in TABS:
		var b := Button.new()
		b.text = t[1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 56)
		b.pressed.connect(func(): show_tab(t[0]))
		bar.add_child(b)
		tab_buttons[t[0]] = b
	show_tab("build")

func show_tab(tab: String) -> void:
	current_tab = tab
	refresh()

func refresh() -> void:
	for k in tab_buttons:
		tab_buttons[k].modulate = Color.WHITE if k == current_tab else Color(0.6, 0.6, 0.7)
	for c in content.get_children():
		c.queue_free()
	var tab_name := ""
	for t in TABS:
		if t[0] == current_tab:
			tab_name = t[1]
	title_label.text = tab_name
	match current_tab:
		"tugas": _build_tasks()
		"warga": _build_citizens()
		"kabinet": _build_cabinet()
		"build": _build_build()
		"pesan": _build_messages()
		"info": _build_announcements()
		"setting": _build_settings()

func _label(text: String, size: int = 20) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	content.add_child(l)
	return l

func _build_tasks() -> void:
	var tasks := [
		["Capai 300 warga", GameState.population >= 300],
		["Capai 1.000 warga", GameState.population >= 1000],
		["Warga senang (kebahagiaan 70+)", GameState.happiness >= 70],
		["Listrik dan air cukup", GameState.has_power and GameState.has_water],
		["Naik ke level 2", GameState.level >= 2],
	]
	for t in tasks:
		_label(("[x] " if t[1] else "[ ] ") + t[0])

func _build_citizens() -> void:
	var av := AnimeAvatar.new()
	av.custom_minimum_size = Vector2(220, 220)
	av.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(av)
	_label("Warga: %d" % GameState.population, 26)
	_label("Kebahagiaan: %d%%" % int(GameState.happiness), 22)
	_label("Level kota: %d" % GameState.level, 22)
	_label("Hari ke-%d" % GameState.day, 20)

func _build_cabinet() -> void:
	_label("Uang: %s" % _rp(GameState.money), 26)
	_label("Pendapatan terakhir: %s" % _rp(GameState.last_income), 20)
	_label("Biaya perawatan: %s" % _rp(GameState.last_upkeep), 20)
	_label("Pajak: %d%%" % int(GameState.tax_rate * 100), 24)
	var s := HSlider.new()
	s.min_value = 0.03
	s.max_value = 0.25
	s.step = 0.01
	s.value = GameState.tax_rate
	s.custom_minimum_size = Vector2(0, 48)
	s.value_changed.connect(func(v):
		GameState.tax_rate = v
		GameState.changed.emit())
	content.add_child(s)

func _build_build() -> void:
	_label("Pilih bangunan, lalu ketuk petak di kota.", 20)
	for type in GameState.BUILD_COST:
		var b := Button.new()
		b.text = "%s  (%s)" % [GameState.BUILD_NAME[type], _rp(GameState.BUILD_COST[type])]
		b.custom_minimum_size = Vector2(0, 58)
		b.toggle_mode = true
		b.button_pressed = (type == selected_build)
		b.pressed.connect(func():
			selected_build = type
			build_selected.emit(type)
			refresh())
		content.add_child(b)
	var d := Button.new()
	d.text = "Bongkar (hapus bangunan)"
	d.custom_minimum_size = Vector2(0, 58)
	d.pressed.connect(func(): bulldoze_selected.emit())
	content.add_child(d)

func _build_messages() -> void:
	if GameState.messages.is_empty():
		_label("Belum ada pesan.")
	for m in GameState.messages:
		_label("%s (hari %d)" % [m["from"], m["day"]], 18)
		_label(m["text"], 20)

func _build_announcements() -> void:
	if GameState.announcements.is_empty():
		_label("Belum ada pengumuman.")
	for a in GameState.announcements:
		_label("- " + a)

func _build_settings() -> void:
	_label("Nama kota", 20)
	var name_edit := LineEdit.new()
	name_edit.text = GameState.city_name
	name_edit.custom_minimum_size = Vector2(0, 52)
	name_edit.text_submitted.connect(func(t):
		GameState.city_name = t if t.strip_edges() != "" else GameState.city_name
		GameState.changed.emit())
	content.add_child(name_edit)

	_label("Grafik", 20)
	var q := OptionButton.new()
	q.add_item("Rendah", 0)
	q.add_item("Sedang", 1)
	q.add_item("Tinggi", 2)
	q.select(GameState.graphics_quality)
	q.custom_minimum_size = Vector2(0, 52)
	q.item_selected.connect(func(i):
		GameState.graphics_quality = i
		Engine.max_fps = [30, 45, 60][i]
		settings_changed.emit())
	content.add_child(q)

	_label("Planet: %s" % GameState.planet()["name"], 20)
	_label(GameState.planet()["desc"], 16)
	var reset := Button.new()
	reset.text = "Ulangi tutorial"
	reset.custom_minimum_size = Vector2(0, 52)
	reset.pressed.connect(func():
		GameState.tutorial_done = false
		settings_changed.emit())
	content.add_child(reset)

func _rp(v: int) -> String:
	var s := str(abs(v))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if v < 0 else "") + "Rp " + s + out
