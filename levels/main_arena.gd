extends Node2D

var fighter1: BaseFighter
var fighter2: BaseFighter

@onready var camera: Camera2D = $Camera2D
@onready var battle_ui = $BattleUI

var initial_camera_y: float = 0.0
var f1_start_pos: Vector2 = Vector2(192, 263.0)
var f2_start_pos: Vector2 = Vector2(448, 263.0)

func _ready() -> void:
	# === ПРОВЕРКА: МЫ В ПРЕВЬЮ (SubViewport) ИЛИ В РЕАЛЬНОМ БОЮ? ===
	if get_parent() is SubViewport:
		# Просто показываем визуал арены, ничего не запускаем
		if battle_ui:
			battle_ui.hide()
		# Отключаем камеру арены (в SubViewport она не нужна,
		# там своя камера SubViewportContainer)
		if camera:
			camera.enabled = false
		return # ВЫХОДИМ. Бойцы не спавнятся, музыка не играет.
	# ================================================================
	
	AudioManager.play_battle_music()
	initial_camera_y = camera.global_position.y
	
	var p1_scene = load(MatchData.get_char_path(MatchData.p1_selected))
	var p2_scene = load(MatchData.get_char_path(MatchData.p2_selected))
	
	fighter1 = p1_scene.instantiate() as BaseFighter
	fighter2 = p2_scene.instantiate() as BaseFighter
	
	fighter1.name = "Fighter1"
	fighter1.input_prefix = "p1"
	fighter1.global_position = f1_start_pos
	
	fighter2.name = "Fighter2"
	fighter2.input_prefix = "p2"
	fighter2.global_position = f2_start_pos
	
	if MatchData.p1_selected == MatchData.p2_selected:
		fighter2.apply_alt_palette()
	
	fighter1.opponent = fighter2
	fighter2.opponent = fighter1
	
	add_child(fighter1)
	add_child(fighter2)
	
	if battle_ui:
		battle_ui.setup(fighter1, fighter2)
		
	GameManager.round_started.connect(_on_round_started)
	GameManager.reset_match()
	GameManager.call_deferred("emit_signal", "round_started", 1)

func _on_round_started(round_num: int) -> void:
	if not is_instance_valid(fighter1) or not is_instance_valid(fighter2):
		return
	
	print("АРЕНА РЕСПАВНИТ БОЙЦОВ ДЛЯ РАУНДА ", round_num)
	var target_x = (f1_start_pos.x + f2_start_pos.x) / 2.0
	camera.global_position = Vector2(target_x, initial_camera_y)
	reset_fighter(fighter1, f1_start_pos)
	reset_fighter(fighter2, f2_start_pos)

func reset_fighter(fighter: BaseFighter, pos: Vector2) -> void:
	fighter.current_hp = fighter.max_hp
	fighter.current_guard = fighter.max_guard
	fighter.died_on_knees = false
	fighter.is_guard_broken = false
	fighter.global_position = pos
	fighter.velocity = Vector2.ZERO
	fighter.call_deferred("set_collision_layer_value", 2, true)
	fighter.call_deferred("set_collision_mask_value", 1, true)
	fighter.call_deferred("set_collision_mask_value", 2, false)
	fighter.state_machine.call_deferred("transition_to", "Idle")
	
func _process(delta: float) -> void:
	# В режиме превью _process вообще не дойдет до этого места (мы вышли через return)
	if not is_instance_valid(fighter1) or not is_instance_valid(fighter2):
		return
	if fighter1.current_hp <= 0 or fighter2.current_hp <= 0:
		return
	var target_x = (fighter1.global_position.x + fighter2.global_position.x) / 2.0
	var new_x = lerp(camera.global_position.x, target_x, 10.0 * delta)
	camera.global_position = Vector2(new_x, initial_camera_y)

func _exit_tree() -> void:
	if GameManager.round_started.is_connected(_on_round_started):
		GameManager.round_started.disconnect(_on_round_started)
