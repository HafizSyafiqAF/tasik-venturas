
extends Control

# ==========================================
# REFERENSI NODE POPUP
# ==========================================

@onready var popup_paused: Control = $Popup_Paused
@onready var popup_restart: Control = $Popup_Restart
@onready var popup_main_menu: Control = $Popup_MainMenu
@onready var popup_settings: Control = $Popup_Settings

@onready var slider_music: HSlider = $Popup_Settings/Slider_Music
@onready var slider_sfx: HSlider = $Popup_Settings/Slider_SFX


# ==========================================
# AUDIO BUS
# ==========================================

var music_bus: int = -1
var sfx_bus: int = -1


# ==========================================
# READY
# ==========================================

func _ready() -> void:

	# Tetap aktif ketika game pause
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Sembunyikan semua popup saat awal
	hide_all_popups()
	hide()

	# Cari Audio Bus
	music_bus = AudioServer.get_bus_index("Music")
	sfx_bus = AudioServer.get_bus_index("SFX")

	# Atur slider Music
	if music_bus != -1:
		slider_music.value = db_to_linear(
			AudioServer.get_bus_volume_db(music_bus)
		)
	else:
		push_warning("Audio Bus Music tidak ditemukan!")

	# Atur slider SFX
	if sfx_bus != -1:
		slider_sfx.value = db_to_linear(
			AudioServer.get_bus_volume_db(sfx_bus)
		)
	else:
		push_warning("Audio Bus SFX tidak ditemukan!")


# ==========================================
# SEMBUNYIKAN SEMUA POPUP
# ==========================================

func hide_all_popups() -> void:

	popup_paused.hide()
	popup_restart.hide()
	popup_main_menu.hide()
	popup_settings.hide()


# ==========================================
# MEMBUKA PAUSE MENU
# ==========================================

func open_pause_menu() -> void:

	if get_tree().paused:
		return

	show()
	hide_all_popups()

	popup_paused.show()
	get_tree().paused = true


# ==========================================
# 1. RESUME
# ==========================================

func _on_btn_resume_pressed() -> void:

	get_tree().paused = false

	hide_all_popups()
	hide()


# ==========================================
# 2. RESTART
# ==========================================

func _on_btn_restart_pressed() -> void:

	popup_paused.hide()
	popup_restart.show()


func _on_btn_restart_2_pressed() -> void:

	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_btn_cancel_pressed() -> void:

	popup_restart.hide()
	popup_paused.show()


# ==========================================
# 3. SETTINGS
# ==========================================

func _on_btn_settings_2_pressed() -> void:

	popup_paused.hide()
	popup_settings.show()


func _on_btn_close_pressed() -> void:

	popup_settings.hide()
	popup_paused.show()


# ==========================================
# 4. MAIN MENU
# ==========================================

func _on_btn_main_menu_pressed() -> void:

	popup_paused.hide()
	popup_main_menu.show()


func _on_btn_main_menu_yes_pressed() -> void:

	# Lepaskan kondisi pause
	get_tree().paused = false

	# Periksa lokasi file Main Menu
	var main_menu_path = "res://main_menu.tscn"

	if not ResourceLoader.exists(main_menu_path):
		push_error("Main Menu tidak ditemukan: " + main_menu_path)
		return

	# Pindah scene
	var error = get_tree().change_scene_to_file(main_menu_path)

	if error != OK:
		push_error("Gagal berpindah ke Main Menu. Error: " + str(error))


func _on_btn_main_menu_no_pressed() -> void:

	popup_main_menu.hide()
	popup_paused.show()


# ==========================================
# 5. SLIDER MUSIC
# ==========================================

func _on_slider_music_value_changed(value: float) -> void:

	if music_bus == -1:
		return

	if value <= 0.001:
		AudioServer.set_bus_volume_db(music_bus, -80.0)
	else:
		AudioServer.set_bus_volume_db(
			music_bus,
			linear_to_db(value)
		)


# ==========================================
# 6. SLIDER SFX
# ==========================================

func _on_slider_sfx_value_changed(value: float) -> void:

	if sfx_bus == -1:
		return

	if value <= 0.001:
		AudioServer.set_bus_volume_db(sfx_bus, -80.0)
	else:
		AudioServer.set_bus_volume_db(
			sfx_bus,
			linear_to_db(value)
		)
