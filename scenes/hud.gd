
extends CanvasLayer

@onready var pause_menu: Control = $PauseMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _on_btn_pause_pressed() -> void:

	if pause_menu == null:
		push_error("PauseMenu tidak ditemukan!")
		return

	if not get_tree().paused:
		pause_menu.open_pause_menu()
