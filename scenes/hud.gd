extends CanvasLayer # Ubah menjadi "extends Control" jika root node-mu adalah Control

# Pastikan nama node "$pause_menu" sama dengan yang ada di panel Scene kamu
@onready var pause_menu = $PauseMenu

func _on_btn_pause_pressed():
	if pause_menu != null:
		pause_menu.show() # Memunculkan menu pop-up pause
	
	get_tree().paused = true # Membekukan permainan
