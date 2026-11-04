
extends Control

# Referensi panel
@onready var panel_lobby = $Panel_Lobby
@onready var panel_chapter = $Panel_Chapter
@onready var panel_settings = $Panel_Settings
@onready var panel_how_to_play = $Panel_HowToPlay

func _ready() -> void:
	# Tampilan awal
	panel_lobby.show()
	panel_chapter.hide()
	panel_settings.hide()
	panel_how_to_play.hide()

	# Tombol Lobby
	$Panel_Lobby/Btn_Start.pressed.connect(_on_start_pressed)
	$Panel_Lobby/Btn_Settings.pressed.connect(_on_settings_pressed)
	$Panel_Lobby/Btn_HowToPlay.pressed.connect(_on_how_to_play_pressed)

	# Tombol kembali
	$Panel_Chapter/Btn_Back.pressed.connect(_on_back_pressed)
	$Panel_Settings/Btn_Back.pressed.connect(_on_back_pressed)
	$Panel_HowToPlay/Btn_Back.pressed.connect(_on_back_pressed)

	# Pilihan Chapter
	$Panel_Chapter/Btn_Chapter1.pressed.connect(_on_chapter1_pressed)


# Membuka pilihan Chapter
func _on_start_pressed() -> void:
	panel_lobby.hide()
	panel_chapter.show()


# Membuka Settings
func _on_settings_pressed() -> void:
	panel_lobby.hide()
	panel_settings.show()


# Membuka How To Play
func _on_how_to_play_pressed() -> void:
	panel_lobby.hide()
	panel_how_to_play.show()


# Kembali ke Lobby
func _on_back_pressed() -> void:
	panel_chapter.hide()
	panel_settings.hide()
	panel_how_to_play.hide()
	panel_lobby.show()


# Memulai Chapter 1
func _on_chapter1_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Chapter1.tscn")
