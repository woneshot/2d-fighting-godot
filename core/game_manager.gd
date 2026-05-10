extends Node


signal round_started(round_num)
signal round_ended(winner_id)
signal match_ended(winner_id)
signal guard_break_occurred
var is_main_menu: bool = false

var p1_score: int = 0
var p2_score: int = 0
var current_round: int = 1
var max_wins: int = 2
var is_combat_active: bool = false # НОВОЕ: Разрешено ли драться прямо сейчас?

var can_exit_match: bool = false

func reset_match() -> void:
	p1_score = 0
	p2_score = 0
	current_round = 1
	is_combat_active = false # Запрещаем бой до надписи BATTLE
	can_exit_match = false # <-- НОВОЕ

func on_fighter_died(loser_prefix: String) -> void:
	var winner_id = 2 if loser_prefix == "p1" else 1
	
	if winner_id == 1:
		p1_score += 1
	else:
		p2_score += 1
		
	round_ended.emit(winner_id)
	
	if p1_score >= max_wins or p2_score >= max_wins:
		# Ждем 1 секунду (смотрим на труп)
		await get_tree().create_timer(1.0).timeout
		
		# Отправляем сигнал UI, чтобы он показал "PLAYER WINS" и зажег кристалл
		match_ended.emit(winner_id)
	else:
		# Логика конца РАУНДА (1 победа)
		print("Ждем 3 сек начала раунда...")
		current_round += 1
		
		# Ждем 3 секунды, чтобы игрок посмотрел на смерть врага
		await get_tree().create_timer(3.0).timeout
		
		# ОТПРАВЛЯЕМ СИГНАЛ АРЕНЕ И UI!
		print("ОТПРАВЛЯЕМ СИГНАЛ round_started: ", current_round)
		round_started.emit(current_round)
		# Всё! Менеджер больше ничего не делает. Он ждет инпута.

func _unhandled_input(event: InputEvent) -> void:
	# Если матч окончен, надпись появилась, и кто-то нажал Пробел (или J)
	if can_exit_match and (event.is_action_pressed("ui_accept") or event.is_action_pressed("p1_atk_light")):
		# Блокируем повторные нажатия
		can_exit_match = false 
		
		# Сбрасываем матч для следующей игры
		reset_match()
		
		# Загружаем меню выбора бойцов
		get_tree().change_scene_to_file("res://ui/SelectScreen.tscn")
