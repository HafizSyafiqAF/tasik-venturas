extends Control # Sesuaikan jika ini CanvasLayer

# Referensi Node Judul Chapter
@onready var title_ch1 = $Title_Chapter1
@onready var title_ch2 = $Title_Chapter2
@onready var title_ch3 = $Title_Chapter3

# Referensi Label Teks
@onready var label_time = $Label_Time
@onready var label_jarak = $Label_BegalDistance

# Variabel untuk melacak sedang di chapter berapa
var chapter_saat_ini: int = 1

# Fungsi ini dipanggil oleh Garis Finish
func tampilkan_menang(chapter_ke: int, waktu: String, jarak_begal: String) -> void:
	chapter_saat_ini = chapter_ke
	
	# 1. Sembunyikan semua gambar judul terlebih dahulu
	title_ch1.hide()
	title_ch2.hide()
	title_ch3.hide()
	
	# 2. Munculkan gambar judul sesuai chapter
	if chapter_ke == 1:
		title_ch1.show()
	elif chapter_ke == 2:
		title_ch2.show()
	elif chapter_ke == 3:
		title_ch3.show()
		
	# 3. Set teks waktu dan jarak begal
	label_time.text = waktu
	label_jarak.text = jarak_begal
	
	# 4. Tampilkan popup
	show()
	
	# 5. Suara tepuk tangan penonton
	$SfxTepuk.play()

# --- FUNGSI TOMBOL ---

# Tombol NEXT: Pindah ke chapter selanjutnya
func _on_btn_next_pressed() -> void:
	$SfxKlik.play()
	$SfxTepuk.stop()
	# true = timer tetap jalan walau game sedang di-pause
	await get_tree().create_timer(0.2, true).timeout
	get_tree().paused = false # Lepas pause dulu
	
	if chapter_saat_ini == 1:
		get_tree().change_scene_to_file("res://Chapter2.tscn") # Ganti dengan nama file Chapter 2-mu
	elif chapter_saat_ini == 2:
		get_tree().change_scene_to_file("res://Chapter3.tscn") # Ganti dengan nama file Chapter 3-mu
	elif chapter_saat_ini == 3:
		# Jika ini chapter terakhir, kembali ke Main Menu atau ke Scene Tamat
		get_tree().change_scene_to_file("res://main_menu.tscn") 

# Tombol RESTART
func _on_btn_restart_3_pressed() -> void:
	$SfxKlik.play()
	$SfxTepuk.stop()
	await get_tree().create_timer(0.2, true).timeout
	get_tree().paused = false
	get_tree().reload_current_scene()

# Tombol MAIN MENU
func _on_btn_main_menu_pressed() -> void:
	$SfxKlik.play()
	$SfxTepuk.stop()
	await get_tree().create_timer(0.2, true).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
