extends CanvasLayer # Ubah menjadi "extends Control" jika root node-mu adalah Control

# Pastikan nama node "$pause_menu" sama dengan yang ada di panel Scene kamu
@onready var pause_menu = $PauseMenu
@onready var time_label = $Time_Label
@onready var distance_label = $Distance_Label

var player: Node = null

func _ready() -> void:
	# Mencari pemain berdasarkan grup "player"
	player = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	if player != null:
		# 1. Menampilkan waktu di label atas (Format 00:00, tanpa tulisan "Time")
		var menit = int(player.waktu_aktif / 60.0)
		var detik = int(player.waktu_aktif) % 60
		time_label.text = "%02d:%02d" % [menit, detik]
		
		# 2. Menampilkan jarak di label bawah (Format bulat + "M", tanpa tulisan "Distance")
		# int() digunakan agar angka koma (seperti 118.74) dibulatkan menjadi 118
		distance_label.text = str(int(player.jarak_tempuh)) + " M"

func _on_btn_pause_pressed():
	if pause_menu != null:
		pause_menu.show() # Memunculkan menu pop-up pause
	
	get_tree().paused = true # Membekukan permainan
