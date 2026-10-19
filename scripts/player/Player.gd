extends RigidBody2D

# --- Parameter Fisika ---
@export var engine_power: float = 35000.0    # Tenaga akselerasi roda
@export var brake_power: float = 20000.0     # Tenaga pengereman
@export var max_speed: float = 10000.0       # Batas kecepatan

# Sensitivitas Kemiringan di Darat (Wheelie & Stoppie)
@export var wheelie_sensitivity: float = 5.0 # Angkat depan saat Gas (Wheelie)
@export var stoppie_sensitivity: float = 10.0 # Angkat belakang/menungging saat Rem (Stoppie)

# Kecepatan Rotasi di Udara
@export var air_rotation_speed: float = 10.0  # Makin tinggi = makin lincah/ringan berputar

# --- Referensi Node ---
@onready var roda_belakang = $RodaBelakang
@onready var roda_depan = $RodaDepan
@onready var detektor_tanah = $DetektorTanah

func _physics_process(_delta):
	var gas = Input.is_action_pressed("gas")
	var rem = Input.is_action_pressed("rem")
	
	var on_ground = detektor_tanah.is_colliding()
	
	if on_ground:
		# --- KONTROL DI DARAT ---
		if gas:
			if linear_velocity.x < max_speed:
				roda_belakang.apply_torque_impulse(engine_power * _delta)
				# Wheelie (mendongak ke belakang)
				angular_velocity -= wheelie_sensitivity * _delta * 10.0
		
		if rem:
			if linear_velocity.x > 10.0:
				roda_belakang.apply_torque_impulse(-brake_power * _delta)
				roda_depan.apply_torque_impulse(-brake_power * _delta)
				# Stoppie (menungging ke depan saat mengerem)
				angular_velocity += stoppie_sensitivity * _delta * 10.0
			else:
				roda_belakang.angular_velocity = 0.0
				roda_depan.angular_velocity = 0.0
				
	else:
		# --- KONTROL DI UDARA (Lincah & Seimbang Dua Arah) ---
		if gas:
			angular_velocity = -air_rotation_speed
		elif rem:
			angular_velocity = air_rotation_speed
