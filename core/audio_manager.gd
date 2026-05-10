extends Node

# --- ПЛЕЕРЫ ---
var menu_player: AudioStreamPlayer
var battle_player: AudioStreamPlayer

# --- ТРЕКИ ---
var start_intro = preload("res://assets/music/start_intro.ogg") # Теперь зациклен!

var main_intro = preload("res://assets/music/main_intro.ogg")   # Без зацикливания (4 такта)
var main_loop = preload("res://assets/music/main.ogg")          # Зациклен (Мясо)

func _ready() -> void:
	menu_player = AudioStreamPlayer.new()
	battle_player = AudioStreamPlayer.new()
	
	menu_player.bus = "Music"
	battle_player.bus = "Music"
	
	add_child(menu_player)
	add_child(battle_player)

# ==========================================
# 1. МУЗЫКА ГЛАВНОГО МЕНЮ (Просто луп интро)
# ==========================================
func play_menu_music() -> void:
	if battle_player.playing:
		battle_player.stop()
		
	# Если мы уже слушаем стартовое интро - не трогаем его
	if menu_player.playing and menu_player.stream == start_intro:
		return
		
	menu_player.stream = start_intro
	menu_player.play()

# ==========================================
# 2. МУЗЫКА ВЫБОРА БОЙЦОВ (Дроп на 4 такта -> Мясо)
# ==========================================
func play_select_music() -> void:
	if menu_player.playing:
		menu_player.stop()
		
	battle_player.stream = main_intro
	battle_player.play()
	
	# Подключаем сигнал окончания дропа к запуску лупа
	if not battle_player.finished.is_connected(_on_select_intro_finished):
		battle_player.finished.connect(_on_select_intro_finished)

func _on_select_intro_finished() -> void:
	battle_player.finished.disconnect(_on_select_intro_finished)
	battle_player.stream = main_loop
	battle_player.play()

# ==========================================
# 3. МУЗЫКА АРЕНЫ (Сразу мясной луп с нуля)
# ==========================================
func play_battle_music() -> void:
	if menu_player.playing:
		menu_player.stop()
		
	# Отключаем переход с интро, если мы загрузились на арену ДО конца дропа
	if battle_player.finished.is_connected(_on_select_intro_finished):
		battle_player.finished.disconnect(_on_select_intro_finished)
		
	battle_player.stop()
	battle_player.stream = main_loop
	battle_player.play(0.0) 
