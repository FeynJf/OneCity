# Autoload: menyimpan status kota dan menjalankan simulasi.
extends Node

signal changed
signal message(sender: String, text: String)

const PLANETS := {
	"bumi": {"name": "Bumi", "water_mult": 1.0, "power_cost": 1.0, "desc": "Planet biru, seimbang. Cocok untuk pemula."},
	"mars": {"name": "Mars", "water_mult": 0.4, "power_cost": 1.3, "desc": "Air langka, listrik mahal. Tantangan menengah."},
	"bulan": {"name": "Bulan", "water_mult": 0.1, "power_cost": 1.6, "desc": "Tanpa air alami, gravitasi rendah. Paling sulit."},
}

const BUILD_COST := {"road": 50, "res": 300, "com": 500, "ind": 600, "power": 1200, "water": 900, "park": 200}
const BUILD_NAME := {"road": "Jalan", "res": "Residensial", "com": "Komersial", "ind": "Industri", "power": "Pembangkit", "water": "Air", "park": "Taman"}
const LEVEL_POP := [0, 300, 1000, 3000]
const CITIZEN_NAMES := ["Rina", "Budi", "Sari", "Dimas", "Nadia", "Agus", "Lia", "Teguh"]

var city_name: String = "Kota Baru"
var planet_id: String = "bumi"
var money: int = 50000
var population: int = 0
var happiness: float = 60.0
var tax_rate: float = 0.09
var graphics_quality: int = 1
var tutorial_done: bool = false
var level: int = 1
var day: int = 1
var has_power: bool = true
var has_water: bool = true
var messages: Array = []
var announcements: Array = []
var last_income: int = 0
var last_upkeep: int = 0
var rivals: Array = []
var military: int = 10

func setup_rivals() -> void:
	rivals = [
		RivalCity.new("Kota Sekutu", 30, 60),
		RivalCity.new("Kota Netral", 40, 0),
		RivalCity.new("Kota Agresor", 70, -60),
	]

func planet() -> Dictionary:
	return PLANETS[planet_id]

func reset_for_new_city(name_in: String, planet_in: String) -> void:
	city_name = name_in if name_in.strip_edges() != "" else "Kota Baru"
	setup_rivals()
	planet_id = planet_in
	money = 50000
	population = 0
	happiness = 60.0
	tax_rate = 0.09
	level = 1
	day = 1
	messages.clear()
	announcements.clear()
	_send("Walikota Sistem", "Selamat datang di %s, planet %s!" % [city_name, planet()["name"]])
	changed.emit()

func can_afford(type: String) -> bool:
	return money >= BUILD_COST[type]

func spend(type: String) -> void:
	money -= BUILD_COST[type]

# Dipanggil setiap "hari" simulasi dari main.gd dengan data grid.
func tick(cells: Dictionary) -> void:
	day += 1
	var c := {}
	for t in cells.values():
		c[t] = c.get(t, 0) + 1
	var res: int = c.get("res", 0)
	var com: int = c.get("com", 0)
	var ind: int = c.get("ind", 0)
	var power_n: int = c.get("power", 0)
	var water_n: int = c.get("water", 0)
	var park_n: int = c.get("park", 0)
	var road_n: int = c.get("road", 0)

	var power_supply := power_n * 400
	var power_demand := res * 60 + com * 120 + ind * 200
	var water_supply := int(water_n * 300 * planet()["water_mult"])
	var water_demand := res * 50 + com * 80 + ind * 100

	var was_power := has_power
	var was_water := has_water
	has_power = power_supply >= power_demand or power_demand == 0
	has_water = water_supply >= water_demand or water_demand == 0

	var target := res * 120 if (has_power and has_water) else res * 30
	target += park_n * 10
	population = int(lerp(float(population), float(target), 0.3))

	var happy := 50.0
	happy += 15.0 if has_power else -25.0
	happy += 15.0 if has_water else -25.0
	happy += min(park_n * 3.0, 15.0)
	happy -= (tax_rate - 0.09) * 200.0
	happiness = clamp(lerp(happiness, happy, 0.4), 0.0, 100.0)

	last_income = int(population * tax_rate * 0.6) + com * 120 + ind * 160
	last_upkeep = int((road_n * 2 + power_n * 40 + water_n * 30 + park_n * 10) * planet()["power_cost"])
	money += last_income - last_upkeep

	_check_reactions(was_power, was_water)
	for r in rivals:
		var ev: Dictionary = r.act(military, money)
		if ev.is_empty():
			continue
		money += ev["money"]
		if ev["kind"] == "attack":
			_send(r.city_name, ev["text"])
			announcements.append("Serangan dari %s" % r.city_name)
		else:
			_send(r.city_name, ev["text"])
	_check_level()
	changed.emit()

func _check_reactions(was_power: bool, was_water: bool) -> void:
	if was_power and not has_power:
		_send(_citizen(), "Listrik padam lagi! Kami butuh pembangkit.")
	if was_water and not has_water:
		_send(_citizen(), "Air keran kering. Tolong bangun fasilitas air.")
	if happiness < 35.0 and day % 3 == 0:
		_send(_citizen(), "Pajak terlalu tinggi, kami mau protes ke balai kota!")
	elif happiness > 80.0 and day % 4 == 0:
		_send(_citizen(), "Kota ini luar biasa. Terima kasih, Walikota!")
	if tax_rate > 0.2 and day % 5 == 0:
		announcements.append("Pajak naik ke %d%% (warga tidak senang)" % int(tax_rate * 100))

func _check_level() -> void:
	var new_level := 1
	for i in LEVEL_POP.size():
		if population >= LEVEL_POP[i]:
			new_level = i + 1
	if new_level > level:
		level = new_level
		_send("Walikota Sistem", "Selamat! %s naik ke level %d." % [city_name, level])
		announcements.append("Kota naik ke level %d" % level)

func _citizen() -> String:
	return CITIZEN_NAMES[randi() % CITIZEN_NAMES.size()]

func _send(sender: String, text: String) -> void:
	messages.push_front({"from": sender, "text": text, "day": day})
	if messages.size() > 50:
		messages.resize(50)
	message.emit(sender, text)
