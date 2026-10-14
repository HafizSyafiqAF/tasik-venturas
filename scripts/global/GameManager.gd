extends Node

enum GameState { MENU, PLAYING, GAME_OVER, WIN }
var current_state: GameState = GameState.MENU
var current_chapter: int = 1

func _ready():
	process_mode = PROCESS_MODE_ALWAYS

func start_game(chapter: int = 1):
	current_chapter = chapter
	current_state = GameState.PLAYING
	get_tree().paused = false

func game_over(reason: String):
	current_state = GameState.GAME_OVER
	print("Game Over: ", reason)
	# Panggil UI Game Over di sini

func win_game():
	current_state = GameState.WIN
	print("Chapter ", current_chapter, " Selesai!")
	# Panggil UI Menang di sini
