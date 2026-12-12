# Layar awal: nama kota dan pilihan planet.
class_name PlanetSelect
extends PanelContainer

signal chosen(city_name: String, planet_id: String)

func _ready() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0c1024")
	add_theme_stylebox_override("panel", style)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	add_child(v)

	var title := Label.new()
	title.text = "OneCity"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("ff7aa8"))
	v.add_child(title)

	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Nama kota"
	name_edit.text = "Kota Baru"
	name_edit.custom_minimum_size = Vector2(0, 56)
	v.add_child(name_edit)

	var hint := Label.new()
	hint.text = "Pilih planet:"
	hint.add_theme_font_size_override("font_size", 22)
	v.add_child(hint)

	for id in GameState.PLANETS:
		var p: Dictionary = GameState.PLANETS[id]
		var b := Button.new()
		b.text = "%s\n%s" % [p["name"], p["desc"]]
		b.custom_minimum_size = Vector2(0, 110)
		b.pressed.connect(func(): chosen.emit(name_edit.text, id))
		v.add_child(b)
