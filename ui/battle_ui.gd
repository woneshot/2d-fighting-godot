extends CanvasLayer

# --- ИСПРАВЛЕННЫЕ ИМЕНА УЗЛОВ ---
@onready var p1_hp = $Control/P1_HP_Bar
@onready var p2_hp = $Control/P2_HP_Bar
@onready var p1_guard = $Control/P1_GP_Bar  
@onready var p2_guard = $Control/P2_GP_Bar  

# Ссылки на наши иконки побед
@onready var p1_win1 = $Control/P1_Wins_Container/P1_Win1
@onready var p1_win2 = $Control/P1_Wins_Container/P1_Win2
@onready var p2_win1 = $Control/P2_Wins_Container/P2_Win1
@onready var p2_win2 = $Control/P2_Wins_Container/P2_Win2

@onready var announcer = $Control/AnnouncerText
@onready var announcer_fill = $Control/AnnouncerText/TextFill 

@onready var exit_prompt = $Control/ExitPrompt

@onready var announcer_voice: AudioStreamPlayer = $AnnouncerVoice

# Preload всех фраз
var sfx_round = [
	preload("res://assets/sfx/round_1.mp3"),
	preload("res://assets/sfx/round_2.mp3"),
	preload("res://assets/sfx/round_3.mp3")
]
var sfx_battle = preload("res://assets/sfx/battle.mp3")
var sfx_break = preload("res://assets/sfx/break.mp3")

# Загружаем картинки для переключения
var tex_empty = preload("res://assets/ui/indicator_nonactive.png") 
var tex_full = preload("res://assets/ui/indicator.png")   

var fighter1: BaseFighter
var fighter2: BaseFighter

func _ready() -> void:
	exit_prompt.hide()
	announcer.hide()
	
	# ПОДКЛЮЧАЕМ СИГНАЛЫ
	GameManager.round_started.connect(_on_round_started)
	GameManager.match_ended.connect(_on_match_ended)
	GameManager.guard_break_occurred.connect(_on_guard_break) # НОВОЕ: Слушаем пробитие блока!
	
	reset_crystals()

func setup(f1: BaseFighter, f2: BaseFighter) -> void:
	fighter1 = f1
	fighter2 = f2
	
	p1_hp.max_value = fighter1.max_hp
	p2_hp.max_value = fighter2.max_hp
	p1_guard.max_value = fighter1.max_guard
	p2_guard.max_value = fighter2.max_guard

func _process(_delta: float) -> void:
	if not is_instance_valid(fighter1) or not is_instance_valid(fighter2):
		return
		
	p1_hp.value = fighter1.current_hp
	p2_hp.value = fighter2.current_hp
	p1_guard.value = fighter1.current_guard
	p2_guard.value = fighter2.current_guard

func _on_round_started(round_num: int) -> void:
	update_crystals()
	play_round_intro(round_num)

func play_round_intro(round_num: int) -> void:
	GameManager.is_combat_active = false 
	
	if round_num > 1:
		await get_tree().create_timer(0.15).timeout

	# Показываем ROUND X
	announcer.text = "ROUND " + str(round_num)
	announcer_fill.text = announcer.text
	announcer.modulate.a = 1.0 
	announcer.scale = Vector2(1, 1) 
	announcer.show()
	
	# Играем голос ROUND X (индекс round_num - 1, потому что массив с нуля)
	var round_idx = clamp(round_num - 1, 0, sfx_round.size() - 1)
	announcer_voice.stream = sfx_round[round_idx]
	announcer_voice.play()
	
	await get_tree().create_timer(1.5).timeout
	
	# Меняем текст на BATTLE!
	announcer.text = "BATTLE!"
	announcer_fill.text = announcer.text
	
	# Играем голос BATTLE!
	announcer_voice.stream = sfx_battle
	announcer_voice.play()
	
	GameManager.is_combat_active = true
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(announcer, "scale", Vector2(1.5, 1.5), 1.5) 
	tween.tween_property(announcer, "modulate:a", 0.0, 1.0)

# ==========================================
# НОВОЕ: АНИМАЦИЯ GUARD BREAK
# ==========================================
func _on_guard_break() -> void:
	# Сбиваем предыдущие анимации (если вдруг BATTLE еще растворялся)
	announcer.text = "BREAK!"
	announcer_fill.text = "BREAK!"
	
	# Играем голос BATTLE!
	announcer_voice.stream = sfx_break
	announcer_voice.play()
	
	# Красим текст в красный
	announcer_fill.add_theme_color_override("font_color", Color("#ff1100"))
	
	announcer.scale = Vector2(0.5, 0.5) 
	announcer.modulate.a = 1.0
	announcer.show()
	
	var tween = create_tween()
	# 1. Резкий удар текстом об экран
	tween.tween_property(announcer, "scale", Vector2(1.5, 1.5), 0.15).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	# 2. Висит 0.4 секунды
	tween.tween_interval(0.4)
	# 3. Резко исчезает
	tween.tween_property(announcer, "modulate:a", 0.0, 0.15)
	
	# Сбрасываем красный цвет обратно на дефолтный, чтобы "ROUND X" в следующем раунде не был красным
	tween.tween_callback(func(): announcer_fill.remove_theme_color_override("font_color"))
# ==========================================

func update_crystals() -> void:
	p1_win1.texture = tex_full if GameManager.p1_score >= 1 else tex_empty
	p1_win2.texture = tex_full if GameManager.p1_score >= 2 else tex_empty
	
	p2_win1.texture = tex_full if GameManager.p2_score >= 1 else tex_empty
	p2_win2.texture = tex_full if GameManager.p2_score >= 2 else tex_empty

func reset_crystals() -> void:
	p1_win1.texture = tex_empty
	p1_win2.texture = tex_empty
	p2_win1.texture = tex_empty
	p2_win2.texture = tex_empty
	
func _on_match_ended(winner_id: int) -> void:
	update_crystals()
	
	GameManager.is_combat_active = false
	
	var win_text = "PLAYER  " + str(winner_id) + "  WINS!"
	announcer.text = win_text
	announcer_fill.text = win_text
	
	announcer.scale = Vector2(3.0, 3.0) 
	announcer.modulate.a = 0.0
	announcer.show()
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(announcer, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(announcer, "modulate:a", 1.0, 0.15)
	
	tween.finished.connect(_on_win_text_landed)

func _on_win_text_landed() -> void:
	ImpactManager.shake(15.0, 0.3)
	show_exit_prompt()
	
func _exit_tree() -> void:
	if GameManager.round_started.is_connected(_on_round_started):
		GameManager.round_started.disconnect(_on_round_started)
	if GameManager.match_ended.is_connected(_on_match_ended):
		GameManager.match_ended.disconnect(_on_match_ended)
	if GameManager.guard_break_occurred.is_connected(_on_guard_break):
		GameManager.guard_break_occurred.disconnect(_on_guard_break)
		
func show_exit_prompt() -> void:
	exit_prompt.modulate.a = 0.0
	exit_prompt.show()
	
	var tween = create_tween().set_loops() 
	tween.tween_property(exit_prompt, "modulate:a", 1.0, 0.8)
	tween.tween_property(exit_prompt, "modulate:a", 0.2, 0.8)
	
	GameManager.can_exit_match = true
