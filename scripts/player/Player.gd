extends RigidBody2D

@onready var begal_visual = get_tree().get_first_node_in_group("musuh")

# Parameter Begal
var jarak_begal: float = 1000.0 # Jarak awal begal di belakang motor (makin besar makin jauh)
var kecepatan_begal: float = 550.0 # Kecepatan lari begal (sesuaikan agar pas dengan kecepatan motormu)

@onready var bar_bensin = $"../MobileUI/BarBensin"
@onready var jarum_speedo = $"../MobileUI/Speedometer/Jarum"

var bensin_maksimal : float = 100.0
var bensin_saat_ini : float = 100.0

# --- Parameter Fisika ---
@export var engine_power: float = 35000.0
@export var brake_power: float = 20000.0
@export var max_speed: float = 10000.0

# Sensitivitas Kemiringan di Darat
@export var wheelie_sensitivity: float = 5.0
@export var stoppie_sensitivity: float = 10.0

# Kecepatan Rotasi di Udara
@export var air_rotation_speed: float = 10.0

# --- Referensi Node ---
@onready var roda_belakang = $RodaBelakang
@onready var roda_depan = $RodaDepan
@onready var detektor_tanah = $DetektorTanah

# --- Distance Tracking ---
var start_position_x: float = 0.0
var distance_traveled: float = 0.0

func _ready() -> void:
	start_position_x = global_position.x
	distance_traveled = 0.0
	
	# Inisialisasi tampilan bar bensin agar langsung penuh saat mulai
	if bar_bensin != null:
		bar_bensin.max_value = bensin_maksimal
		bar_bensin.value = bensin_saat_ini

func _physics_process(_delta):
	var on_ground = detektor_tanah.is_colliding()

	# --- 1. LOGIKA PENGURANGAN BENSIN (Ditaruh paling atas) ---
	if bensin_saat_ini > 0.0:
		if Input.is_action_pressed("gas"):
			bensin_saat_ini -= 5.0 * _delta
		else:
			bensin_saat_ini -= 1.0 * _delta
			
		if bar_bensin != null:
			bar_bensin.value = bensin_saat_ini

# --- 2. CEK GAME OVER ---
	if bensin_saat_ini <= 0.5: 
		bensin_saat_ini = 0.0
		if bar_bensin != null:
			bar_bensin.value = 0.0
		
		print("Bensin Habis! Game Over.")
		
		# 1. Matikan seluruh fungsi fisika secara instan (motor langsung mogok/beku)
		set_physics_process(false)
		
		# 2. Gunakan call_deferred agar restart scene dijamin aman dan tidak diblokir Godot
		get_tree().call_deferred("reload_current_scene")
		
		return
# --- LOGIKA KEJARAN BEGAL ---
	# Pastikan node Begal berhasil ditemukan di level
	if begal_visual != null:
		var kecepatan_motor = linear_velocity.x
		
		# Jarak bertambah (menjauh) jika motor ngebut, dan berkurang (mendekat) jika lambat/berhenti
		jarak_begal += (kecepatan_motor - kecepatan_begal) * _delta
		
		# Batasi agar Begal tidak tertinggal terlalu jauh (maksimal 1500 pixel di belakang)
		if jarak_begal > 1500.0:
			jarak_begal = 1500.0

		# Update posisi Begal secara *real-time* di belakang pemain (hanya posisi X)
		begal_visual.global_position.x = global_position.x - jarak_begal
		
		# BARIS INI DIHAPUS/DIKOMENTARI agar Begal tidak ikut terbang saat Player melompat:
		# begal_visual.global_position.y = global_position.y

		# Cek Game Over: Jarak habis (Ketangkap)
		if jarak_begal <= 0:
			jarak_begal = 0
			print("Ketangkap Begal! Game Over.")
			
			# Matikan mesin fisika dan restart dengan aman
			set_physics_process(false)
			get_tree().call_deferred("reload_current_scene")
			return

	# --- 3. INPUT TOMBOL (Hanya akan aktif jika kode belum kena "return" di atas) ---
	var gas = Input.is_action_pressed("gas")
	var rem = Input.is_action_pressed("rem")

	# --- 4. LOGIKA SPEEDOMETER ---
	if jarum_speedo != null:
		var kecepatan = abs(linear_velocity.x) 
		jarum_speedo.rotation_degrees = -100 + (kecepatan / 10.0)

	# --- 5. KONTROL FISIKA MOTOR ---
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

	# --- 6. UPDATE JARAK ---
	distance_traveled = global_position.x - start_position_x

func get_distance_traveled() -> float:
	return distance_traveled

func _input(event):
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		print("Distance Tracking: ", get_distance_traveled())

func isi_bensin(jumlah: float):
	bensin_saat_ini += jumlah
	
	# Cegah bensin melebihi batas maksimal (100)
	if bensin_saat_ini > bensin_maksimal:
		bensin_saat_ini = bensin_maksimal
		
	# Langsung perbarui tampilan bar kuning di UI
	if bar_bensin != null:
		bar_bensin.value = bensin_saat_ini


func _on_area_kepala_body_entered(body: Node2D) -> void:
	if body.is_in_group("bahaya"): # Pastikan huruf besar/kecil "bahaya" sesuai dengan yang kamu pakai
		print("Kepala terbentur! Game Over.")
		
		# 1. Matikan fisika motor agar langsung beku/berhenti
		set_physics_process(false)
		
		# 2. Gunakan call_deferred agar restart level aman dan tidak error
		get_tree().call_deferred("reload_current_scene")
