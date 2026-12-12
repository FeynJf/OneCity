# Placeholder karakter anime (digambar kode). Nanti diganti model VRM.
class_name AnimeAvatar
extends Control

@export var hair_color: Color = Color("3b2a6b")
@export var outfit_color: Color = Color("ff7aa8")
@export var skin_color: Color = Color("ffe3d0")

func _draw() -> void:
	var c := size / 2.0
	var s: float = min(size.x, size.y) / 200.0
	# Badan dan seragam
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-60, 40) * s, c + Vector2(60, 40) * s,
		c + Vector2(80, 100) * s, c + Vector2(-80, 100) * s]), outfit_color)
	# Leher
	draw_rect(Rect2(c + Vector2(-14, 20) * s, Vector2(28, 26) * s), skin_color)
	# Kepala
	draw_circle(c + Vector2(0, -10) * s, 48 * s, skin_color)
	# Rambut belakang
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-58, -20) * s, c + Vector2(-44, -70) * s, c + Vector2(0, -88) * s,
		c + Vector2(44, -70) * s, c + Vector2(58, -20) * s, c + Vector2(50, 40) * s,
		c + Vector2(-50, 40) * s]), hair_color)
	# Wajah di atas rambut belakang
	draw_circle(c + Vector2(0, -10) * s, 44 * s, skin_color)
	# Poni
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-50, -30) * s, c + Vector2(-30, -70) * s, c + Vector2(10, -60) * s,
		c + Vector2(50, -48) * s, c + Vector2(48, -20) * s, c + Vector2(20, -34) * s,
		c + Vector2(-10, -28) * s, c + Vector2(-30, -10) * s]), hair_color)
	# Mata besar anime
	for side in [-1, 1]:
		var eye := c + Vector2(side * 20, -4) * s
		draw_circle(eye, 9 * s, Color("1a1a2e"))
		draw_circle(eye + Vector2(2, -3) * s, 4 * s, Color.WHITE)
		draw_circle(eye + Vector2(-2, 3) * s, 2 * s, Color("7ad8ff"))
	# Pipi merah muda dan senyum
	draw_circle(c + Vector2(-28, 14) * s, 6 * s, Color(1, 0.5, 0.6, 0.5))
	draw_circle(c + Vector2(28, 14) * s, 6 * s, Color(1, 0.5, 0.6, 0.5))
	draw_arc(c + Vector2(0, 18) * s, 8 * s, 0.2, PI - 0.2, 16, Color("8a3a4a"), 2.5 * s)
