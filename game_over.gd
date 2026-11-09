extends Control # Sesuaikan dengan tipe node game_over (misal: CanvasLayer/Control)

# Referensi ke node Label berdasarkan gambar strukturnya
@onready var label_kalah = $Label_KALAH
@onready var label_time = $Label_Time

func tampilkan_pesan(alasan: String, waktu_bermain: String) -> void:
	show() # Munculkan layar Game Over
	
	# Suara game over saat popup muncul
	$SfxGameOver.play()
	
	# Atur teks waktu
	label_time.text = waktu_bermain
	
	# Atur teks penyebab kalah
	if alasan == "bensin":
		label_kalah.text = "BENSIN HABIS"
	elif alasan == "begal":
		label_kalah.text = "TERTANGKAP BEGAL"
	elif alasan == "kecelakaan":
		label_kalah.text = "KECELAKAAN"
	else:
		label_kalah.text = "GAME OVER"

# --- Fungsi Tombol ---
func _on_btn_restart_3_pressed() -> void:
	$SfxKlik.play()
	await get_tree().create_timer(0.2).timeout
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_btn_main_menu_pressed() -> void:
	$SfxKlik.play()
	await get_tree().create_timer(0.2).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn") # Sesuaikan nama file Main Menu-mu
