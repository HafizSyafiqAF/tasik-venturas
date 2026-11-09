extends Control

# Referensi ke semua panel popup berdasarkan struktur node-mu
@onready var popup_paused = $Popup_Paused
@onready var popup_restart = $Popup_Restart
@onready var popup_main_menu = $Popup_MainMenu
@onready var popup_settings = $Popup_Settings

func _ready() -> void:
	# Pastikan saat game mulai, menu pause tidak terlihat
	hide() 
	
	# Mengatur nilai awal slider sesuai volume saat ini
	# Asumsi slider menggunakan range 0.0 sampai 1.0
	var music_bus = AudioServer.get_bus_index("Music")
	var sfx_bus = AudioServer.get_bus_index("SFX")
	
	if $Popup_Settings/Slider_Music != null and music_bus != -1:
		$Popup_Settings/Slider_Music.value = db_to_linear(AudioServer.get_bus_volume_db(music_bus))
	if $Popup_Settings/Slider_SFX != null and sfx_bus != -1:
		$Popup_Settings/Slider_SFX.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_bus))

# ==========================================
# 1. MENU PAUSE UTAMA (Popup_Paused)
# ==========================================
func _on_btn_resume_pressed() -> void:
	$SfxKlik.play()
	# Lanjutkan game
	get_tree().paused = false
	hide() 

func _on_btn_restart_pressed() -> void:
	$SfxKlik.play()
	# Buka konfirmasi restart
	popup_paused.hide()
	popup_restart.show()

func _on_btn_settings_2_pressed() -> void:
	$SfxKlik.play()
	# Buka panel settings
	popup_paused.hide()
	popup_settings.show()

func _on_btn_main_menu_pressed() -> void:
	$SfxKlik.play()
	# Buka konfirmasi main menu
	popup_paused.hide()
	popup_main_menu.show()

# ==========================================
# 2. KONFIRMASI RESTART (Popup_Restart)
# ==========================================
func _on_btn_restart_2_pressed() -> void:
	$SfxKlik.play()
	# true = timer tetap jalan walau game sedang di-pause
	await get_tree().create_timer(0.2, true).timeout
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_btn_cancel_pressed() -> void:
	$SfxKlik.play()
	popup_restart.hide()
	popup_paused.show()

# ==========================================
# 3. KONFIRMASI MAIN MENU (Popup_MainMenu)
# ==========================================
func _on_btn_main_menu_yes_pressed() -> void:
	$SfxKlik.play()
	await get_tree().create_timer(0.2, true).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn") # Sesuaikan path-nya

func _on_btn_main_menu_no_pressed() -> void:
	$SfxKlik.play()
	popup_main_menu.hide()
	popup_paused.show()

# ==========================================
# 4. PENGATURAN / SETTINGS (Popup_Settings)
# ==========================================
func _on_btn_close_pressed() -> void:
	$SfxKlik.play()
	# Tombol X untuk menutup settings
	popup_settings.hide()
	popup_paused.show()

# Fungsi untuk Slider Music
func _on_slider_music_value_changed(value: float) -> void:
	# Pastikan kamu sudah membuat Audio Bus bernama "Music" di tab Audio bawah
	var bus_index = AudioServer.get_bus_index("Music")
	if bus_index != -1:
		AudioServer.set_bus_mute(bus_index, value <= 0.001)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(max(value, 0.001)))

# Fungsi untuk Slider SFX
func _on_slider_sfx_value_changed(value: float) -> void:
	# Pastikan kamu sudah membuat Audio Bus bernama "SFX" di tab Audio bawah
	var bus_index = AudioServer.get_bus_index("SFX")
	if bus_index != -1:
		AudioServer.set_bus_mute(bus_index, value <= 0.001)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(max(value, 0.001)))
