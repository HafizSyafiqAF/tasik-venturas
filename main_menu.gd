extends Control

@onready var panel_lobby = $Panel_Lobby
@onready var panel_chapter = $Panel_Chapter
@onready var panel_settings = $Panel_Settings
@onready var panel_how_to_play = $Panel_HowToPlay

# --- VARIABEL AUDIO SLIDER ---
@onready var music_slider = $Panel_Settings/Slider_Music 
@onready var sfx_slider = $Panel_Settings/Slider_SFX

var music_bus_index: int
var sfx_bus_index: int

func _ready() -> void:
	_tampilkan_lobby()
	
	# --- INISIALISASI AUDIO ---
	# Mendapatkan ID dari Audio Bus yang sudah dibuat
	music_bus_index = AudioServer.get_bus_index("Music")
	sfx_bus_index = AudioServer.get_bus_index("SFX")
	
	# Menyesuaikan titik slider dengan volume game saat ini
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

func _on_btn_settings_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_settings.show()

func _on_btn_how_to_play_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_how_to_play.show()

func _on_btn_chapter_1_pressed() -> void:
	$SfxKlik.play()
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://scenes/Chapter1.tscn") # Pastikan path ini benar

func _on_btn_back_chapter_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_btn_back_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_btn_back_how_to_play_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

# ==========================================
# SIGNAL SLIDER AUDIO
# ==========================================
func _on_slider_music_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(music_bus_index, linear_to_db(value))

func _on_slider_sfx_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus_index, linear_to_db(value))
