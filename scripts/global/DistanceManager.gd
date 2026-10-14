extends Node

signal distance_changed(distance: float)

var begal_distance: float = -60.0 # Posisi awal -60 meter
var begal_speed: float = 40.0 # Kecepatan konstan begal (km/jam)
var max_distance: float = -100.0

func reset_distance():
	begal_distance = -60.0

func update_distance(player_speed_kmh: float, delta: float):
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
		
	# Konversi selisih kecepatan ke meter/detik
	var speed_diff = (player_speed_kmh - begal_speed) * (1000.0 / 3600.0)
	begal_distance += speed_diff * delta
	begal_distance = clamp(begal_distance, -100.0, 0.0)
	
	distance_changed.emit(begal_distance)
	
	if begal_distance >= 0.0:
		GameManager.game_over("Tertangkap Begal")
