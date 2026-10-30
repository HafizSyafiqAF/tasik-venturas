extends Control # Atau CanvasLayer/TextureRect, sesuaikan dengan node root kamu

@onready var popup_settings = $Popup_Settings # Jika node ini sudah ada di scene

# --- TOMBOL RESUME ---
func _on_btn_resume_pressed():
	hide() # Sembunyikan menu pause
	get_tree().paused = false # Lanjutkan game

# --- TOMBOL RESTART (LANGSUNG RESTART) ---
func _on_btn_restart_pressed():
	get_tree().paused = false # Wajib di-unpause dulu sebelum reload scene!
	get_tree().reload_current_scene()

# --- TOMBOL SETTINGS ---
func _on_btn_settings_pressed():
	if has_node("Popup_Settings"):
		popup_settings.show()

# --- TOMBOL QUIT GAME (KEMBALI KE LOBBY) ---
func _on_btn_quit_game_pressed():
	get_tree().paused = false # Wajib di-unpause dulu sebelum pindah scene!
	get_tree().change_scene_to_file("res://main_menu.tscn") # Langsung mengarah ke main_menu.tscn
