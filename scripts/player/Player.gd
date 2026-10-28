
extends RigidBody2D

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

func _physics_process(_delta):
	var gas = Input.is_action_pressed("gas")
	var rem = Input.is_action_pressed("rem")

	var on_ground = detektor_tanah.is_colliding()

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
