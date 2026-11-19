extends RigidBody2D

# --- REFERENSI MUSUH & UI ---
var daftar_begal: Array = [] # Diubah untuk menampung lebih dari 1 begal
@onready var bar_bensin = $"../MobileUI/BarBensin"
@onready var jarum_speedo = $"../MobileUI/Speedometer/Jarum"
# Pastikan path ini sesuai dengan tempat kamu menaruh node game_over di dalam scene levelmu
@onready var ui_game_over = $"../MobileUI/game_over" 

# --- PARAMETER BEGAL ---
var jarak_begal: float = 1500.0 # Jarak awal begal di belakang motor
var kecepatan_begal: float = 500.0 # Kecepatan lari begal normal
var posisi_y_datar: float = 0.0 # Menyimpan posisi Y jalan normal
var perlambatan_rintangan: float = 0.5 # Kecepatan jadi 50% (setengahnya) saat kena obstacle/lubang

# --- PARAMETER BENSIN ---
var bensin_maksimal : float = 100.0
var bensin_saat_ini : float = 100.0

# --- PARAMETER FISIKA MOTOR ---
@export var engine_power: float = 37500.0
@export var brake_power: float = 20000.0
@export var max_speed: float = 10000.0
@export var wheelie_sensitivity: float = 5.0
@export var stoppie_sensitivity: float = 10.0
@export var air_rotation_speed: float = 10.0

# --- REFERENSI NODE MOTOR ---
@onready var roda_belakang = $RodaBelakang
@onready var roda_depan = $RodaDepan
@onready var detektor_tanah = $DetektorTanah

# --- REFERENSI AUDIO ---
@onready var sfx_idle: AudioStreamPlayer = $SfxIdle
@onready var sfx_maju: AudioStreamPlayer = $SfxMaju

# --- JARAK & WAKTU ---
var start_position_x: float = 0.0
var jarak_tempuh: float = 0.0 # Diubah dari distance_traveled agar cocok dengan hud.gd
var waktu_aktif: float = 0.0 # Menyimpan lama waktu bermain dalam detik

func _ready() -> void:
	start_position_x = global_position.x
	jarak_tempuh = 0.0
	waktu_aktif = 0.0
	
	# Mengambil SEMUA musuh yang ada di level saat ini
	daftar_begal = get_tree().get_nodes_in_group("musuh")
	
	# Catat posisi Y jalan datar dari begal pertama saat game mulai
	if daftar_begal.size() > 0 and is_instance_valid(daftar_begal[0]):
		posisi_y_datar = daftar_begal[0].global_position.y
	
	# Inisialisasi bar bensin
	if bar_bensin != null:
		bar_bensin.max_value = bensin_maksimal
		bar_bensin.value = bensin_saat_ini
	
	# Mulai dengan suara idle
	if sfx_idle != null:
		sfx_idle.play()

# Menghitung waktu bermain setiap *frame*
func _process(delta: float) -> void:
	waktu_aktif += delta

func _physics_process(_delta: float) -> void:
	var on_ground = detektor_tanah.is_colliding()

	# --- 1. LOGIKA BENSIN ---
	if bensin_saat_ini > 0.0:
		if Input.is_action_pressed("gas"):
			bensin_saat_ini -= 5.0 * _delta
		else:
			bensin_saat_ini -= 1.0 * _delta
			
		if bar_bensin != null:
			bar_bensin.value = bensin_saat_ini

	# --- 2. CEK GAME OVER: BENSIN HABIS ---
	if bensin_saat_ini <= 0.5:
		bensin_saat_ini = 0.0
		if bar_bensin != null:
			bar_bensin.value = 0.0
		
		jalankan_game_over("bensin")
		return # Hentikan eksekusi kode di bawahnya

	# --- 3. LOGIKA KEJARAN SEMUA BEGAL ---
	if daftar_begal.size() > 0:
		var kecepatan_motor = linear_velocity.x
		var kecepatan_begal_aktif = kecepatan_begal
		
		# Cek begal paling depan (index 0)
		var begal_depan = daftar_begal[0]
		if is_instance_valid(begal_depan):
			# Hitung selisih ketinggian begal saat ini dengan jalan datar
			var selisih_y = abs(begal_depan.global_position.y - posisi_y_datar)
			
			# Jika selisih ketinggian lebih dari 15 pixel (artinya sedang naik obstacle atau turun ke lubang)
			if selisih_y > 15.0:
				kecepatan_begal_aktif = kecepatan_begal * perlambatan_rintangan
		
		# Update jarak virtual (berlaku untuk begal paling depan) dengan kecepatan aktif
		jarak_begal += (kecepatan_motor - kecepatan_begal_aktif) * _delta
		if jarak_begal > 1500.0:
			jarak_begal = 1500.0

		# Loop untuk menggerakkan SEMUA begal yang ada di scene
		for i in range(daftar_begal.size()):
			var begal = daftar_begal[i]
			if is_instance_valid(begal):
				# Begal pertama tidak ada offset (i * 0). Begal kedua offset 200 pixel di belakangnya.
				var offset_jarak = i * 200.0 
				begal.global_position.x = global_position.x - (jarak_begal + offset_jarak)

		# CEK GAME OVER: KETANGKAP BEGAL
		if jarak_begal <= 100:
			jarak_begal = 0
			jalankan_game_over("begal")
			return

	# --- 4. INPUT TOMBOL ---
	var gas = Input.is_action_pressed("gas")
	var rem = Input.is_action_pressed("rem")
	
	# Update suara motor (idle / maju)
	_update_sfx_motor(gas)

	# --- 5. LOGIKA SPEEDOMETER ---
	if jarum_speedo != null:
		var kecepatan = abs(linear_velocity.x)
		jarum_speedo.rotation_degrees = -100 + (kecepatan / 10.0)

	# --- 6. KONTROL FISIKA MOTOR ---
	if on_ground:
		if gas:
			if linear_velocity.x < max_speed:
				roda_belakang.apply_torque_impulse(engine_power * _delta)
				angular_velocity -= wheelie_sensitivity * _delta * 10.0

		if rem:
			if linear_velocity.x > 10.0:
				roda_belakang.apply_torque_impulse(-brake_power * _delta)
				roda_depan.apply_torque_impulse(-brake_power * _delta)
				angular_velocity += stoppie_sensitivity * _delta * 10.0
			else:
				roda_belakang.angular_velocity = 0.0
				roda_depan.angular_velocity = 0.0
	else:
		if gas:
			angular_velocity = -air_rotation_speed
		elif rem:
			angular_velocity = air_rotation_speed

	# --- 7. UPDATE JARAK TEMPUH ---
	# Hitung dalam format meter (dibagi 50.0) agar angkanya pas di layar
	jarak_tempuh = (global_position.x - start_position_x) / 50.0
	if jarak_tempuh < 0:
		jarak_tempuh = 0.0 # Cegah minus jika motor mundur

# --- FUNGSI MENGAMBIL JARAK UNTUK UI ---
func get_distance_traveled() -> float:
	return jarak_tempuh

func _input(event):
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		print("Distance Tracking: ", get_distance_traveled())

# --- FUNGSI MENGISI BENSIN (Dipanggil dari jeriken) ---
func isi_bensin(jumlah: float):
	bensin_saat_ini += jumlah
	if bensin_saat_ini > bensin_maksimal:
		bensin_saat_ini = bensin_maksimal
		
	if bar_bensin != null:
		bar_bensin.value = bensin_saat_ini

# --- CEK GAME OVER: KECELAKAAN / KEPALA TERBENTUR ---
func _on_area_kepala_body_entered(body: Node2D) -> void:
	if body.is_in_group("bahaya"): 
		jalankan_game_over("kecelakaan")

# ==========================================
# FUNGSI SUARA MOTOR (IDLE / GAS)
# ==========================================
func _update_sfx_motor(gas: bool) -> void:
	if sfx_idle == null or sfx_maju == null:
		return
		
	if gas:
		if sfx_idle.playing:
			sfx_idle.stop()
		if not sfx_maju.playing:
			sfx_maju.play()
		# Pitch naik sesuai kecepatan
		sfx_maju.pitch_scale = clamp(1.0 + abs(linear_velocity.x) / 5000.0, 1.0, 1.6)
	else:
		if sfx_maju.playing:
			sfx_maju.stop()
		if not sfx_idle.playing:
			sfx_idle.play()

# ==========================================
# FUNGSI SENTRAL UNTUK MENANGANI GAME OVER
# ==========================================
func jalankan_game_over(alasan: String) -> void:
	# 0. Matikan suara motor
	if sfx_idle != null: sfx_idle.stop()
	if sfx_maju != null: sfx_maju.stop()
	
	# 1. Matikan fisika dan waktu agar game berhenti total (pause)
	set_physics_process(false)
	set_process(false)
	get_tree().paused = true
	
	# 2. Format hitungan detik menjadi format jam MM:SS
	var menit = int(waktu_aktif / 60.0)
	var detik = int(waktu_aktif) % 60
	var teks_waktu = "%02d:%02d" % [menit, detik]
	
	# 3. Panggil fungsi di scene game_over.tscn
	if ui_game_over != null:
		ui_game_over.tampilkan_pesan(alasan, teks_waktu)
	else:
		print("Peringatan: Node game_over tidak ditemukan di jalur yang ditentukan!")
