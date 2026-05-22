extends Node

var dialogue_db = {
	"intro": [
		{"name": "Rizal", "text": "Halo! Selamat datang di game ini."},
		{"name": "NPC", "text": "Tekan spasi untuk lanjut."}
	],
	"npc_1": [
		{"name": "NPC", "text": "Halo traveler!"},
		{"name": "NPC", "text": "Hati-hati di depan ya."}
	]
}

var dialogue_ui = null
var is_active = false

func register_ui(ui):
	dialogue_ui = ui

func start(id: String):
	if not dialogue_db.has(id):
		print("Dialogue tidak ditemukan:", id)
		return
	
	if dialogue_ui == null:
		print("Dialogue UI belum terdaftar!")
		return
	
	is_active = true
	dialogue_ui.start_dialogue(dialogue_db[id])

func stop():
	is_active = false
