extends Control

@onready var panel_lobby = $Panel_Lobby
@onready var panel_chapter = $Panel_Chapter
@onready var panel_settings = $Panel_Settings
@onready var panel_how_to_play = $Panel_HowToPlay

# --- VARIABEL TOMBOL CHAPTER ---
# Pastikan nama jalurnya sesuai dengan yang ada di panel scene-mu
@onready var btn_chapter_1 = $Panel_Chapter/Btn_Chapter1
@onready var btn_chapter_2 = $Panel_Chapter/Btn_Chapter2
@onready var btn_chapter_3 = $Panel_Chapter/Btn_Chapter3

# --- VARIABEL AUDIO SLIDER ---
@onready var music_slider = $Panel_Settings/Slider_Music 
@onready var sfx_slider = $Panel_Settings/Slider_SFX

var music_bus_index: int
var sfx_bus_index: int

func _ready() -> void:
	_tampilkan_lobby()
	
	# --- INISIALISASI AUDIO ---
	music_bus_index = AudioServer.get_bus_index("Music")
	sfx_bus_index = AudioServer.get_bus_index("SFX")
	
	if music_slider != null:
		music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(music_bus_index))
	if sfx_slider != null:
		sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_bus_index))

func _tampilkan_lobby() -> void:
	panel_lobby.show()
	$Panel_Lobby/Btn_Start.show()
	$Panel_Lobby/Btn_Settings.show()
	$Panel_Lobby/Btn_HowToPlay.show()
	panel_chapter.hide()
	panel_settings.hide()
	panel_how_to_play.hide()

func _sembunyikan_lobby() -> void:
	panel_lobby.hide()
	$Panel_Lobby/Btn_Start.hide()
	$Panel_Lobby/Btn_Settings.hide()
	$Panel_Lobby/Btn_HowToPlay.hide()

func _on_btn_start_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_chapter.show()
	_cek_kunci_chapter() # Cek gembok level setiap kali masuk ke menu Chapter

# ==========================================
# FUNGSI KUNCI LEVEL
# ==========================================
func _cek_kunci_chapter() -> void:
	# Matikan dulu tombol 2 dan 3
	if btn_chapter_2 != null: btn_chapter_2.disabled = true
	if btn_chapter_3 != null: btn_chapter_3.disabled = true
	
	# Buka kunci jika nilai chapter_terbuka dari GameManager sudah mencukupi
	if GameManager.chapter_terbuka >= 2 and btn_chapter_2 != null:
		btn_chapter_2.disabled = false
	if GameManager.chapter_terbuka >= 3 and btn_chapter_3 != null:
		btn_chapter_3.disabled = false

# ==========================================
# TOMBOL PILIH CHAPTER
# ==========================================
func _on_btn_chapter_1_pressed() -> void:
	$SfxKlik.play()
	GameManager.start_game(1) # Beri tahu GameManager kita main Chapter 1
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://scenes/Chapter1.tscn")

func _on_btn_chapter_2_pressed() -> void:
	$SfxKlik.play()
	GameManager.start_game(2) # Beri tahu GameManager kita main Chapter 2
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://Chapter2.tscn") # Pastikan filenya ada

func _on_btn_chapter_3_pressed() -> void:
	$SfxKlik.play()
	GameManager.start_game(3) # Beri tahu GameManager kita main Chapter 3
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://Chapter3.tscn") # Pastikan filenya ada

# ... (Sisa fungsi kembali/back biarkan sama seperti kodemu) ...
func _on_btn_settings_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_settings.show()

func _on_btn_how_to_play_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_how_to_play.show()

func _on_btn_back_chapter_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_btn_back_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_btn_back_how_to_play_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_slider_music_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(music_bus_index, linear_to_db(value))

func _on_slider_sfx_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus_index, linear_to_db(value))
