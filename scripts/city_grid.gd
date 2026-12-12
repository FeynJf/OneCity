# Grid kota 12x12. Tap sel untuk membangun atau menghapus.
class_name CityGrid
extends Control

signal cell_clicked(cell: Vector2i)

const SIZE := 12
const COLORS := {
	"road": Color("3a3f55"),
	"res": Color("7fe0a6"),
	"com": Color("6fb8ff"),
	"ind": Color("ffb36b"),
	"power": Color("ffe066"),
	"water": Color("66e6ff"),
	"park": Color("a6f08a"),
}

var cells: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _cell_size() -> float:
	return min(size.x, size.y) / SIZE

func _origin() -> Vector2:
	var cs := _cell_size()
	return Vector2((size.x - cs * SIZE) / 2.0, (size.y - cs * SIZE) / 2.0)

func _draw() -> void:
	var cs := _cell_size()
	var o := _origin()
	draw_rect(Rect2(o, Vector2(cs, cs) * SIZE), Color("141b2e"))
	for y in SIZE:
		for x in SIZE:
			var r := Rect2(o + Vector2(x, y) * cs + Vector2.ONE * 2, Vector2.ONE * (cs - 4))
			var key := Vector2i(x, y)
			var c := Color("222b44")
			if cells.has(key):
				c = COLORS.get(cells[key], Color.WHITE)
			draw_rect(r, c, true)
			draw_rect(r, Color(1, 1, 1, 0.08), false, 1.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cs := _cell_size()
		var local: Vector2 = event.position - _origin()
		var cell := Vector2i(floor(local.x / cs), floor(local.y / cs))
		if cell.x >= 0 and cell.y >= 0 and cell.x < SIZE and cell.y < SIZE:
			cell_clicked.emit(cell)
