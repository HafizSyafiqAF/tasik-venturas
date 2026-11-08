
extends RigidBody2D

# ==========================================
# REFERENSI MUSUH DAN UI
# ==========================================
@onready var begal_visual: Node2D = get_tree().get_first_node_in_group("musuh") as Node2D
@onready var bar_bensin = get_node_or_null("../MobileUI/BarBensin")
@onready var jarum_speedo = get_node_or_null("../MobileUI/Speedometer/Jarum")
@onready var ui_game_over = get_node_or_null("../MobileUI/game_over")

# ==========================================
# PARAMETER BEGAL
# ==========================================
var jarak_begal: float = 1000.0
var kecepatan_begal: float = 550.0

# ==========================================
# PARAMETER BENSIN
# ==========================================
var bensin_maksimal: float = 100.0
var bensin_saat_ini: float = 100.0

# ==========================================
# PARAMETER FISIKA MOTOR
# ==========================================
@export var engine_power: float = 35000.0
@export var brake_power: float = 20000.0
@export var max_speed: float = 10000.0
@export var wheelie_sensitivity: float = 1.5
@export var stoppie_sensitivity: float = 5.0
@export var air_rotation_speed: float = 5.0

# ==========================================
# REFERENSI NODE MOTOR
# ==========================================
@onready var roda_belakang = get_node_or_null("RodaBelakang")
@onready var roda_depan = get_node_or_null("RodaDepan")
@onready var detektor_tanah = get_node_or_null("DetektorTanah")

# ==========================================
# PENGATURAN JARAK TEMPUH
# ==========================================
const FINISH_POSITION_X: float = 38095.0
const FINISH_DISTANCE_METERS: float = 150.0

var start_position_x: float = 0.0
var distance_traveled: float = 0.0
var waktu_aktif: float = 0.0

var game_over_sudah_dijalankan: bool = false


# ==========================================
# INISIALISASI PLAYER
# ==========================================
func _ready() -> void:
	start_position_x = global_position.x
	distance_traveled = 0.0
	waktu_aktif = 0.0

	bensin_saat_ini = bensin_maksimal

	if bar_bensin != null:
		bar_bensin.max_value = bensin_maksimal
		bar_bensin.value = bensin_saat_ini

	if roda_belakang == null:
		push_warning("Node RodaBelakang tidak ditemukan!")

	if roda_depan == null:
		push_warning("Node RodaDepan tidak ditemukan!")

	if detektor_tanah == null:
		push_warning("Node DetektorTanah tidak ditemukan!")


# ==========================================
# MENGHITUNG WAKTU BERMAIN
# ==========================================
func _process(delta: float) -> void:
	if not game_over_sudah_dijalankan:
		waktu_aktif += delta


# ==========================================
# PROSES FISIKA MOTOR
# ==========================================
func _physics_process(_delta: float) -> void:

	if game_over_sudah_dijalankan:
		return

	# Memeriksa kondisi motor menyentuh tanah
	var on_ground: bool = false

	if detektor_tanah != null:
		on_ground = detektor_tanah.is_colliding()

	# Membaca input
	var gas: bool = Input.is_action_pressed("gas")
	var rem: bool = Input.is_action_pressed("rem")

	# ======================================
	# 1. LOGIKA BENSIN
	# ======================================
	if bensin_saat_ini > 0.0:
		if gas:
			bensin_saat_ini -= 3.0 * _delta
		else:
			bensin_saat_ini -= 0.5 * _delta

		bensin_saat_ini = maxf(bensin_saat_ini, 0.0)

		if bar_bensin != null:
			bar_bensin.value = bensin_saat_ini

	# ======================================
	# 2. GAME OVER KARENA BENSIN HABIS
	# ======================================
	if bensin_saat_ini <= 0.5:
		bensin_saat_ini = 0.0

		if bar_bensin != null:
			bar_bensin.value = 0.0

		jalankan_game_over("bensin")
		return

	# ======================================
	# 3. LOGIKA KEJARAN BEGAL
	# ======================================
	if is_instance_valid(begal_visual):
		var kecepatan_motor: float = linear_velocity.x

		jarak_begal += (
			kecepatan_motor - kecepatan_begal
		) * _delta

		jarak_begal = minf(jarak_begal, 1500.0)

		# Posisi visual begal di belakang motor
		begal_visual.global_position.x = (
			global_position.x - jarak_begal
		)

		# Game Over jika begal menyusul
		if jarak_begal <= 100.0:
			jarak_begal = 0.0
			jalankan_game_over("begal")
			return

	# ======================================
	# 4. LOGIKA SPEEDOMETER
	# ======================================
	if jarum_speedo != null:
		var kecepatan: float = absf(linear_velocity.x)
		jarum_speedo.rotation_degrees = (
			-100.0 + (kecepatan / 10.0)
		)

	# ======================================
	# 5. KONTROL FISIKA MOTOR
	# ======================================
	if on_ground:

		# Kontrol gas
		if gas:
			if linear_velocity.x < max_speed:
				if roda_belakang != null:
					roda_belakang.apply_torque_impulse(
						engine_power * _delta
					)

				# Mengurangi dorongan wheelie
				angular_velocity -= (
					wheelie_sensitivity * _delta * 3.0
				)

		# Kontrol rem
		if rem:
			if linear_velocity.x > 10.0:
				if roda_belakang != null:
					roda_belakang.apply_torque_impulse(
						-brake_power * _delta
					)

				if roda_depan != null:
					roda_depan.apply_torque_impulse(
						-brake_power * _delta
					)

				angular_velocity += (
					stoppie_sensitivity * _delta * 10.0
				)

			else:
				if roda_belakang != null:
					roda_belakang.angular_velocity = 0.0

				if roda_depan != null:
					roda_depan.angular_velocity = 0.0

	else:
		# Kontrol motor saat berada di udara
		if gas:
			angular_velocity = -air_rotation_speed
		elif rem:
			angular_velocity = air_rotation_speed

	# ======================================
	# 6. UPDATE JARAK TEMPUH DALAM METER
	# ======================================
	var distance_world_units: float = (
		global_position.x - start_position_x
	)

	var total_world_units: float = (
		FINISH_POSITION_X - start_position_x
	)

	if total_world_units > 0.0:
		distance_traveled = clampf(
			(distance_world_units / total_world_units)
			* FINISH_DISTANCE_METERS,
			0.0,
			FINISH_DISTANCE_METERS
		)


# ==========================================
# MENGAMBIL JARAK TEMPUH UNTUK UI
# ==========================================
func get_distance_traveled() -> float:
	return distance_traveled


# ==========================================
# DEBUG JARAK TEMPUH
# ==========================================
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		print("Distance Tracking: ", get_distance_traveled())


# ==========================================
# MENGISI BENSIN DARI JERIKEN
# ==========================================
func isi_bensin(jumlah: float) -> void:
	if game_over_sudah_dijalankan:
		return

	bensin_saat_ini += jumlah
	bensin_saat_ini = clampf(
		bensin_saat_ini,
		0.0,
		bensin_maksimal
	)

	if bar_bensin != null:
		bar_bensin.value = bensin_saat_ini


# ==========================================
# CEK GAME OVER KARENA KECELAKAAN
# ==========================================
func _on_area_kepala_body_entered(body: Node2D) -> void:
	if body.is_in_group("bahaya"):
		jalankan_game_over("kecelakaan")


# ==========================================
# FUNGSI SENTRAL GAME OVER
# ==========================================
func jalankan_game_over(alasan: String) -> void:

	if game_over_sudah_dijalankan:
		return

	game_over_sudah_dijalankan = true

	# Menghentikan proses motor
	set_physics_process(false)
	set_process(false)

	# Format waktu MM:SS
	var menit: int = int(waktu_aktif / 60.0)
	var detik: int = int(waktu_aktif) % 60

	var teks_waktu: String = "%02d:%02d" % [
		menit,
		detik
	]

	# Menampilkan UI Game Over
	if is_instance_valid(ui_game_over):
		get_tree().paused = true
		ui_game_over.tampilkan_pesan(
			alasan,
			teks_waktu
		)
	else:
		get_tree().paused = true
		push_error(
			"Node game_over tidak ditemukan. Periksa path UI."
		)
