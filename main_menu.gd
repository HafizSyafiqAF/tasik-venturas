extends Control

@onready var panel_lobby = $Panel_Lobby
@onready var panel_chapter = $Panel_Chapter
@onready var panel_settings = $Panel_Settings
@onready var panel_how_to_play = $Panel_HowToPlay

func _ready() -> void:
	_tampilkan_lobby()

func _tampilkan_lobby() -> void:
	panel_lobby.show()
	$Panel_Lobby/Btn_Start.show()
	$Panel_Lobby/Btn_Settings.show()
	$Panel_Lobby/Btn_HowToPlay.show()
	panel_chapter.hide()
	panel_settings.hide()
	panel_how_to_play.hide()

func _sembunyikan_lobby() -> void:
	panel_lobby.hide()
	$Panel_Lobby/Btn_Start.hide()
	$Panel_Lobby/Btn_Settings.hide()
	$Panel_Lobby/Btn_HowToPlay.hide()

func _on_btn_start_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_chapter.show()

func _on_btn_settings_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_settings.show()

func _on_btn_how_to_play_pressed() -> void:
	$SfxKlik.play()
	_sembunyikan_lobby()
	panel_how_to_play.show()

func _on_btn_chapter_1_pressed() -> void:
	$SfxKlik.play()
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://scenes/Chapter1.tscn")

func _on_btn_back_chapter_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_btn_back_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()

func _on_btn_back_how_to_play_pressed() -> void:
	$SfxKlik.play()
	_tampilkan_lobby()
