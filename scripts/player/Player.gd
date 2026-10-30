
extends RigidBody2D
@onready var bar_bensin = $"../MobileUI/BarBensin"
@onready var jarum_speedo = $"../MobileUI/Speedometer/Jarum"

var pause_scene = preload("res://pause_menu.tscn") # Sesuaikan path folder file pause_menu.tscn milikmu
var pause_instance = null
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
	var gas = Input.is_action_pressed("gas")
	var rem = Input.is_action_pressed("rem")

	var on_ground = detektor_tanah.is_colliding()
	# --- LOGIKA BENSIN ---
	# Ganti "ui_right" dengan nama Action untuk gas jika kamu menggunakan nama lain
	if Input.is_action_pressed("gas"):
		# Kurangi bensin perlahan (misal 5 poin per detik)
		bensin_saat_ini -= 5.0 * _delta
		
		# Jangan biarkan bensin kurang dari 0
		if bensin_saat_ini < 0:
			bensin_saat_ini = 0
			
		# Perbarui tampilan bar kuning
		if bar_bensin != null:
			bar_bensin.value = bensin_saat_ini

	# --- LOGIKA SPEEDOMETER ---
	if jarum_speedo != null:
		# Karena kamu pakai RigidBody2D, gunakan linear_velocity
		var kecepatan = abs(linear_velocity.x) 
		
		# Putar jarum (Angka 10.0 bisa dibesarkan/dikecilkan agar rotasinya pas dengan gambar angka di speedometer)
		jarum_speedo.rotation_degrees = -100 + (kecepatan / 10.0)

	if on_ground:
		# --- KONTROL DI DARAT ---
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
		# --- KONTROL DI UDARA ---
		if gas:
			angular_velocity = -air_rotation_speed
		elif rem:
			angular_velocity = air_rotation_speed

	# --- UPDATE DISTANCE TRACKING ---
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

func _on_btn_pause_pressed():
	if pause_instance == null:
		pause_instance = pause_scene.instantiate()
		$"../MobileUI".add_child(pause_instance)
	else:
		pause_instance.show()

	get_tree().paused = true
