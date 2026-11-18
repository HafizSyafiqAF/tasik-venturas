extends CanvasLayer

# Isi video ini lewat Inspector di tiap chapter
@export var video_stream: VideoStream

@onready var video: VideoStreamPlayer = $VideoStreamPlayer
var selesai := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	
	# Kalau video diisi dari Inspector, pakai itu
	if video_stream != null:
		video.stream = video_stream
	
	video.finished.connect(_selesai)
	video.play()

func _input(event: InputEvent) -> void:
	var tap = event is InputEventScreenTouch and event.pressed
	var klik = event is InputEventMouseButton and event.pressed
	if tap or klik or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_selesai()

func _selesai() -> void:
	if selesai:
		return
	selesai = true
	get_tree().paused = false
	queue_free()
