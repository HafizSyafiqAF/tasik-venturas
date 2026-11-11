extends Node

enum GameState { MENU, PLAYING, GAME_OVER, WIN }
var current_state: GameState = GameState.MENU
var current_chapter: int = 1

# --- SISTEM SAVE LEVEL ---
var chapter_terbuka: int = 1
var save_path = "user://save_progress.cfg"

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	load_game() # Memuat data level yang terbuka saat game dibuka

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
	
	# Otomatis membuka chapter selanjutnya (chapter saat ini + 1)
	buka_chapter_baru(current_chapter + 1)
	
	# Panggil UI Menang di sini

# ==========================================
# FUNGSI SAVE / LOAD PROGRESS
# ==========================================
func buka_chapter_baru(chapter_target: int) -> void:
	if chapter_target > chapter_terbuka:
		chapter_terbuka = chapter_target
		save_game()

func save_game() -> void:
	var config = ConfigFile.new()
	config.set_value("Progress", "chapter_terbuka", chapter_terbuka)
	config.save(save_path)

func load_game() -> void:
	var config = ConfigFile.new()
	var err = config.load(save_path)
	if err == OK:
		chapter_terbuka = config.get_value("Progress", "chapter_terbuka", 1)
	else:
		chapter_terbuka = 1
