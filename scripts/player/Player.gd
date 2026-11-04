
extends RigidBody2D

# --- REFERENSI MUSUH & UI ---
@onready var begal_visual = get_tree().get_first_node_in_group("musuh")
@onready var bar_bensin = $"../MobileUI/BarBensin"
@onready var jarum_speedo = $"../MobileUI/Speedometer/Jarum"
@onready var ui_game_over = $"../MobileUI/game_over"

# --- PARAMETER BEGAL ---
var jarak_begal: float = 1000.0
var kecepatan_begal: float = 550.0

# --- PARAMETER BENSIN ---
var bensin_maksimal: float = 100.0
var bensin_saat_ini: float = 100.0

# --- PARAMETER FISIKA MOTOR ---
@export var engine_power: float = 35000.0
@export var brake_power: float = 20000.0
@export var max_speed: float = 10000.0
@export var wheelie_sensitivity: float = 5.0
@export var stoppie_sensitivity: float = 10.0
@export var air_rotation_speed: float = 10.0

# --- REFERENSI NODE MOTOR ---
@onready var roda_belakang = $RodaBelakang
@onready var roda_depan = $RodaDepan
@onready var detektor_tanah = $DetektorTanah

# --- JARAK & WAKTU ---
# Posisi tengah CollisionShape2D garis finish:
# 38078 + 17 = 38095
const FINISH_POSITION_X: float = 38095.0
const FINISH_DISTANCE_METERS: float = 150.0

var start_position_x: float = 0.0
var distance_traveled: float = 0.0
var waktu_aktif: float = 0.0


func _ready() -> void:
	start_position_x = global_position.x
	distance_traveled = 0.0
	waktu_aktif = 0.0

	# Inisialisasi bar bensin
	if bar_bensin != null:
		bar_bensin.max_value = bensin_maksimal
		bar_bensin.value = bensin_saat_ini


# --- MENGHITUNG WAKTU BERMAIN ---
func _process(delta: float) -> void:
	waktu_aktif += delta


# --- PROSES FISIKA MOTOR ---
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
		return

	# --- 3. LOGIKA KEJARAN BEGAL ---
	if begal_visual != null:
		var kecepatan_motor = linear_velocity.x

		# Update jarak virtual begal
		jarak_begal += (kecepatan_motor - kecepatan_begal) * _delta

		if jarak_begal > 1500.0:
			jarak_begal = 1500.0

		# Update posisi begal di belakang pemain
		begal_visual.global_position.x = global_position.x - jarak_begal

		# CEK GAME OVER: KETANGKAP BEGAL
		if jarak_begal <= 100.0:
			jarak_begal = 0.0
			jalankan_game_over("begal")
			return

	# --- 4. INPUT TOMBOL ---
	var gas = Input.is_action_pressed("gas")
	var rem = Input.is_action_pressed("rem")

	# --- 5. LOGIKA SPEEDOMETER ---
	if jarum_speedo != null:
		var kecepatan = abs(linear_velocity.x)
		jarum_speedo.rotation_degrees = -100.0 + (kecepatan / 10.0)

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

	# --- 7. UPDATE JARAK TEMPUH DALAM METER ---
	var distance_world_units = global_position.x - start_position_x
	var total_world_units = FINISH_POSITION_X - start_position_x

	if total_world_units > 0.0:
		distance_traveled = clampf(
			(distance_world_units / total_world_units) * FINISH_DISTANCE_METERS,
			0.0,
			FINISH_DISTANCE_METERS
		)


# --- FUNGSI MENGAMBIL JARAK UNTUK UI ---
func get_distance_traveled() -> float:
	return distance_traveled


# --- DEBUG JARAK ---
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		print("Distance Tracking: ", get_distance_traveled())


# --- FUNGSI MENGISI BENSIN DARI JERIKEN ---
func isi_bensin(jumlah: float) -> void:
	bensin_saat_ini += jumlah

	if bensin_saat_ini > bensin_maksimal:
		bensin_saat_ini = bensin_maksimal

	if bar_bensin != null:
		bar_bensin.value = bensin_saat_ini


# --- CEK GAME OVER: KECELAKAAN ---
func _on_area_kepala_body_entered(body: Node2D) -> void:
	if body.is_in_group("bahaya"):
		jalankan_game_over("kecelakaan")


# ==========================================
# FUNGSI SENTRAL GAME OVER
# ==========================================
func jalankan_game_over(alasan: String) -> void:
	# Hentikan fisika dan waktu
	set_physics_process(false)
	set_process(false)
	get_tree().paused = true

	# Format waktu MM:SS
	var menit = int(waktu_aktif / 60.0)
	var detik = int(waktu_aktif) % 60
	var teks_waktu = "%02d:%02d" % [menit, detik]

	# Tampilkan Game Over
	if ui_game_over != null:
		ui_game_over.tampilkan_pesan(alasan, teks_waktu)
	else:
		print("Peringatan: Node game_over tidak ditemukan!")
