extends Node

# =========================
# 🎵 DAFTAR SOUND
# =========================
var sounds = {
	"click": preload("res://assets/sounds/uis/Select - 2.mp3"),
	"hover": preload("res://assets/sounds/uis/Swipe - 2.mp3"),
	"bgm": preload("res://assets/sounds/musics/bsmainmenu.mp3"),
	"check": preload("res://assets/sounds/uis/check.mp3"),
	"slide": preload("res://assets/sounds/uis/slide.mp3"),
}

# =========================# 🔊 PLAY SOUND (SUPPORT MULTI AUDIO)
# =========================
func play(sound_name: String, bus: String = "SFX", volume_db: float = 0.0):
	if not sounds.has(sound_name):
		print("Sound tidak ditemukan:", sound_name)
		return
	
	# Buat player baru (biar bisa overlap)
	var player = AudioStreamPlayer.new()
	add_child(player)
	
	player.stream = sounds[sound_name]
	player.bus = bus
	player.volume_db = volume_db
	
	player.play()
	
	# Hapus otomatis setelah selesai
	player.finished.connect(func():
		player.queue_free()
	)

# =========================
# 🎵 PLAY MUSIC (LOOP)
# =========================
var music_player: AudioStreamPlayer

func play_music(sound_name: String):
	if not sounds.has(sound_name):
		return
	
	if music_player == null:
		music_player = AudioStreamPlayer.new()
		add_child(music_player)
	
	music_player.stop()
	music_player.stream = sounds[sound_name]
	music_player.bus = "Music"
	music_player.volume_db = -10
	music_player.play()

# =========================
# 🔇 STOP MUSIC
# =========================
func stop_music():
	if music_player:
		music_player.stop()

# =========================
# 🔊 SET VOLUME BUS
# =========================
func set_bus_volume(bus_name: String, value: float):
	var bus = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, value)
