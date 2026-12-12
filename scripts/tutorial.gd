# Tutorial pertama kali main. Muncul sampai pemain paham cara kerja kota.
class_name Tutorial
extends PanelContainer

signal finished

const STEPS := [
	"Selamat datang, Walikota! Buka tab Build di HP, lalu bangun Jalan dengan mengetuk petak kota.",
	"Warga butuh tempat tinggal. Bangun Residensial (hijau) di dekat jalan.",
	"Warga juga butuh listrik dan air. Bangun Pembangkit (kuning) dan Air (biru).",
	"Cek tab Warga. Saat listrik atau air kurang, warga akan protes di tab Pesan.",
	"Atur pajak di tab Kabinet. Pajak terlalu tinggi membuat warga marah.",
	"Selesai! Capai 1.000 warga untuk naik level kota. Selamat bermain!",
]

var index := 0
var label: Label
var next_btn: Button

func _ready() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.22, 0.95)
	style.corner_radius_bottom_left = 24
	style.corner_radius_bottom_right = 24
	style.border_width_bottom = 3
	style.border_color = Color("ff7aa8")
	add_theme_stylebox_override("panel", style)

	var v := VBoxContainer.new()
	add_child(v)
	label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 22)
	v.add_child(label)
	next_btn = Button.new()
	next_btn.custom_minimum_size = Vector2(0, 52)
	next_btn.pressed.connect(_next)
	v.add_child(next_btn)
	_show()

func _show() -> void:
	label.text = "[Tutorial %d/%d] %s" % [index + 1, STEPS.size(), STEPS[index]]
	next_btn.text = "Lanjut" if index < STEPS.size() - 1 else "Mulai bermain"

func _next() -> void:
	index += 1
	if index >= STEPS.size():
		GameState.tutorial_done = true
		finished.emit()
		queue_free()
	else:
		_show()
