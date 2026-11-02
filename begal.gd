extends Node2D

@onready var ban_depan = $BanDepan
@onready var ban_belakang = $BanBelakang

# Kecepatan putaran ban (perbesar angkanya jika kurang ngebut)
var kecepatan_putar: float = 25.0 

func _process(delta: float) -> void:
	# Memutar kedua ban terus-menerus (searah jarum jam)
	if ban_depan != null and ban_belakang != null:
		ban_depan.rotation += kecepatan_putar * delta
		ban_belakang.rotation += kecepatan_putar * delta
