extends Label

var player_node = null

func _ready():
    player_node = get_tree().current_scene.get_node_or_null("Player")

func _process(_delta):
    if is_instance_valid(player_node):
        var distance = player_node.get_distance_traveled()
        text = "Distance: %.1f / 150 m" % distance