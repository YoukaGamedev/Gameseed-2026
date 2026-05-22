extends Node

# =========================
# 🎵 DAFTAR SOUND
# =========================
var sounds = {
	"click": preload("res://assets/sounds/uis/Select - 2.mp3"),
	"hover": preload("res://assets/sounds/uis/Swipe - 2.mp3"),
	"bgm": preload("res://assets/sounds/musics/bsmainmenu.mp3"),
	"ambient": preload("res://assets/sounds/musics/hari0127sound-wind-forest-ambienceb-morning-sound-mks0127-378540.mp3"),
	"check": preload("res://assets/sounds/uis/check.mp3"),
	"slide": preload("res://assets/sounds/uis/slide.mp3"),
}

var ambient_player: AudioStreamPlayer
var ambient_fade_tween: Tween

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

func play_ambient(sound_name: String, fade_time: float = 1.5):
	if not sounds.has(sound_name):
		print("Ambient tidak ditemukan:", sound_name)
		return
	
	# buat player kalau belum ada
	if ambient_player == null:
		ambient_player = AudioStreamPlayer.new()
		add_child(ambient_player)
		ambient_player.bus = "Ambient"
	
	# stop tween lama
	if ambient_fade_tween:
		ambient_fade_tween.kill()
	
	# kalau belum pernah play
	if not ambient_player.playing:
		ambient_player.stream = sounds[sound_name]
		ambient_player.volume_db = -40
		ambient_player.play()
		
		ambient_fade_tween = create_tween()
		ambient_fade_tween.tween_property(ambient_player, "volume_db", -10, fade_time)
	else:
		# fade out dulu
		ambient_fade_tween = create_tween()
		ambient_fade_tween.tween_property(ambient_player, "volume_db", -40, fade_time)
		
		await ambient_fade_tween.finished
		
		# ganti sound
		ambient_player.stream = sounds[sound_name]
		ambient_player.play()
		
		# fade in lagi
		ambient_fade_tween = create_tween()
		ambient_fade_tween.tween_property(ambient_player, "volume_db", -10, fade_time)

# =========================
# 🔇 STOP MUSIC
# =========================
func stop_music():
	if music_player:
		music_player.stop()

func stop_ambient(fade_time: float = 1.5):
	if ambient_player == null:
		return
	
	if ambient_fade_tween:
		ambient_fade_tween.kill()
	
	ambient_fade_tween = create_tween()
	ambient_fade_tween.tween_property(ambient_player, "volume_db", -40, fade_time)
	
	await ambient_fade_tween.finished
	ambient_player.stop()

# =========================
# 🔊 SET VOLUME BUS
# =========================
func set_bus_volume(bus_name: String, value: float):
	var bus = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, value)
