extends Node2D

@onready var ban_depan = $BanDepan
@onready var ban_belakang = $BanBelakang
@onready var sensor_tanah = $SensorTanah

var kecepatan_putar: float = 25.0 
var jarak_ban_ke_tanah: float = 60.0 

func _ready() -> void:
	# Mencari node Player di dalam level
	var target_player = get_tree().get_first_node_in_group("player")
	
	if target_player != null and sensor_tanah != null:
		# 1. Menyuruh laser mengabaikan bodi utama Player
		sensor_tanah.add_exception(target_player)
		
		# 2. Menyuruh laser mengabaikan Roda Depan dan Roda Belakang
		# (Pastikan nama node "RodaDepan" dan "RodaBelakang" sama persis dengan yang ada di scene Player-mu)
		if target_player.has_node("RodaDepan"):
			sensor_tanah.add_exception(target_player.get_node("RodaDepan"))
		
		if target_player.has_node("RodaBelakang"):
			sensor_tanah.add_exception(target_player.get_node("RodaBelakang"))

func _process(delta: float) -> void:
	# 1. Animasi putaran ban
	if ban_depan != null and ban_belakang != null:
		ban_depan.rotation += kecepatan_putar * delta
		ban_belakang.rotation += kecepatan_putar * delta
		
	# 2. Menempel pada tanah/rintangan tanpa terbalik
	if sensor_tanah != null and sensor_tanah.is_colliding():
		var titik_sentuh_tanah = sensor_tanah.get_collision_point()
		global_position.y = titik_sentuh_tanah.y - jarak_ban_ke_tanah
