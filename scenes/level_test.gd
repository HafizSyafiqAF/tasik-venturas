
extends Node2D

# --- Referensi Player dan HUD ---
@onready var player = $Player
@onready var distance_label = $HUD/DistanceLabel

# --- Update Distance Tracking pada HUD ---
func _process(_delta: float) -> void:
	if is_instance_valid(player):
		var distance = player.get_distance_traveled()
		distance_label.text = "Distance: %.2f" % distance
