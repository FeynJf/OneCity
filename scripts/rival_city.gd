# Kota AI. Bisa bekerja sama (dagang) atau menyerang kota pemain.
class_name RivalCity
extends RefCounted

var city_name: String
var strength: int          # kekuatan militer (0-100)
var relation: int          # -100 (musuh) .. 100 (sekutu)
var treasury: int = 30000

func _init(n: String, s: int, r: int) -> void:
	city_name = n
	strength = s
	relation = r

# Dipanggil setiap hari simulasi. Mengembalikan event untuk ditampilkan di Pesan.
func act(player_strength: int, player_money: int) -> Dictionary:
	var roll := randf()
	if relation >= 40 and roll < 0.25:
		var gift := int(10000 * (relation / 100.0))
		treasury -= gift
		return {"kind": "trade", "money": gift, "text": "%s mengirim bantuan dagang Rp %d." % [city_name, gift]}
	if relation <= -40 and strength > player_strength and roll < 0.2:
		var loot := mini(int(player_money * 0.05), 20000)
		return {"kind": "attack", "money": -loot, "text": "%s menyerang dan merampas Rp %d!" % [city_name, loot]}
	if roll < 0.1:
		relation = clampi(relation + (5 if relation < 0 else -2), -100, 100)
	return {}

func on_player_help(amount: int) -> void:
	relation = clampi(relation + amount / 5000, -100, 100)

func on_player_attack() -> void:
	relation = clampi(relation - 30, -100, 100)
