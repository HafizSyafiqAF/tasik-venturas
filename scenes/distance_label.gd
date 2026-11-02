extends Label

var player_node = null

func _ready():
	# Mencari node Player secara otomatis di scene manapun (Chapter 1, 2, dst)
	player_node = get_tree().current_scene.get_node_or_null("Player")

func _process(_delta):
	# Jika motor Player ditemukan, perbarui teks jaraknya setiap saat
	if is_instance_valid(player_node):
		var distance = player_node.get_distance_traveled()
		text = "Distance: %.2f" % distance
