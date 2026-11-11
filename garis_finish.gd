extends Area2D

@export var chapter_level: int = 1 

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# 1. Hentikan gerak motor dan waktu
		body.set_physics_process(false)
		body.set_process(false)
		get_tree().paused = true
		
		# 2. Buka chapter selanjutnya di GameManager & Simpan Save Data
		GameManager.current_chapter = chapter_level
		GameManager.buka_chapter_baru(chapter_level + 1)
		
		# 3. Hitung format waktu dan jarak
		var waktu_aktif = body.waktu_aktif
		var menit = int(waktu_aktif / 60.0)
		var detik = int(waktu_aktif) % 60
		var teks_waktu = "%02d:%02d" % [menit, detik]
		
		var jarak_meter = int(body.jarak_begal / 10.0) 
		var teks_jarak = str(jarak_meter) + " M"
		
		# 4. Tampilkan UI Menang
		var ui_finish = get_tree().get_first_node_in_group("ui_finish")
		if ui_finish != null:
			ui_finish.tampilkan_menang(chapter_level, teks_waktu, teks_jarak)
