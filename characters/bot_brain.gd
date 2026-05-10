extends Node
class_name BotBrain

var fighter: BaseFighter
var prefix: String

var timer: float = 0.0
var decision_time: float = 0.25 # Чуть ускорил их реакцию (было 0.3)

var action_suffixes = ["left", "right", "jump", "crouch", "atk_light", "atk_med", "atk_heavy", "block"]
var current_pressed = []

var has_crouch: bool = false
var has_run_attack: bool = false
var is_doing_macro: bool = false 

func setup(target_fighter: BaseFighter, input_prefix: String) -> void:
	fighter = target_fighter
	prefix = input_prefix
	fighter.input_prefix = prefix

	for suffix in action_suffixes:
		var action_name = prefix + "_" + suffix
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)

	has_crouch = fighter.state_machine.has_node("Crouch")
	has_run_attack = fighter.state_machine.has_node("RunAttack")

func _process(delta: float) -> void:
	# === АБСОЛЮТНОЕ БЕССМЕРТИЕ ===
	# Так как в меню нет полосок ХП, мы просто жестко морозим их статы каждый кадр.
	# Они физически не смогут умереть или сломать щит.
	if is_instance_valid(fighter):
		fighter.current_hp = fighter.max_hp
		fighter.current_guard = fighter.max_guard
		
	if is_doing_macro:
		return 
		
	timer += delta
	if timer >= decision_time:
		timer = 0.0
		make_decision()

func make_decision() -> void:
	release_all()

	var new_presses = []
	
	var forward = "right" if fighter.pivot.scale.x > 0 else "left"
	var back = "left" if fighter.pivot.scale.x > 0 else "right"

	# Инстинкт центра
	var my_x = fighter.global_position.x
	var wants_to_center = false
	
	if my_x < 150.0: 
		if randf() < 0.75: 
			new_presses.append(prefix + "_right")
			wants_to_center = true
	elif my_x > 490.0: 
		if randf() < 0.75: 
			new_presses.append(prefix + "_left")
			wants_to_center = true

	# Дистанция
	var distance_to_enemy = 0.0
	if is_instance_valid(fighter.opponent):
		distance_to_enemy = abs(my_x - fighter.opponent.global_position.x)
	
	# === НОВОЕ: ПРОВЕРКА НА ВТЫКАНИЕ В УПОР ===
	var is_too_close = distance_to_enemy < 50.0 # Безопасная дистанция для хитбокса
	
	# Если враг ДАЛЕКО
	if distance_to_enemy > 100.0 and not wants_to_center:
		if randf() < 0.9: 
			new_presses.append(prefix + "_" + forward)
			if randf() < 0.4:
				is_doing_macro = true
				send_input(prefix + "_" + forward, true)
				send_input(prefix + "_" + forward, false)
				send_input(prefix + "_" + forward, true)
				await get_tree().create_timer(0.2).timeout
				send_input(prefix + "_" + forward, false)
				is_doing_macro = false
				
			for action_name in new_presses:
				send_input(action_name, true)
				current_pressed.append(action_name)
			return

	if wants_to_center:
		if randf() < 0.3:
			new_presses.append(prefix + "_atk_light")
		for action_name in new_presses:
			send_input(action_name, true)
			current_pressed.append(action_name)
		return

	# МАКРОСЫ
	if randf() < 0.20:
		# Если слишком близко - не делаем беговую атаку, чтобы не пролететь сквозь врага
		if has_run_attack and not is_too_close and randf() < 0.5:
			execute_run_attack_macro(forward)
			return
		elif has_crouch and randf() < 0.5:
			execute_crouch_macro()
			return
		else:
			execute_backdash_macro(back)
			return

	# === ХОДЬБА (С УЧЕТОМ ДИСТАНЦИИ) ===
	if is_too_close:
		# МЫ В УПОРЕ! Пытаемся разорвать дистанцию назад
		if randf() < 0.7: 
			new_presses.append(prefix + "_" + back)
	else:
		# Нормальная дистанция — топчемся
		var move_roll = randf()
		if move_roll < 0.5: 
			new_presses.append(prefix + "_" + forward)
		elif move_roll < 0.7: 
			new_presses.append(prefix + "_" + back)

	# === УДАРЫ ===
	var act_roll = randf()
	
	# Если мы в упоре (слишком близко), бот будет махать руками НА 15% ЧАЩЕ
	var attack_bonus = 0.15 if is_too_close else 0.0 
	
	if act_roll < (0.25 + attack_bonus):
		new_presses.append(prefix + "_atk_light")
	elif act_roll < (0.40 + attack_bonus):
		new_presses.append(prefix + "_atk_med")
	elif act_roll < (0.55 + attack_bonus):
		new_presses.append(prefix + "_atk_heavy")
	elif act_roll < 0.65:
		new_presses.append(prefix + "_block")
	elif act_roll < 0.75:
		new_presses.append(prefix + "_jump")
		
	if has_crouch and act_roll >= 0.75 and act_roll < 0.85:
		new_presses.append(prefix + "_crouch")

	for action_name in new_presses:
		send_input(action_name, true)
		current_pressed.append(action_name)

# =========================================================
# СИСТЕМА МАКРОСОВ
# =========================================================

func execute_run_attack_macro(forward_dir: String) -> void:
	is_doing_macro = true
	var dir_act = prefix + "_" + forward_dir
	var atk_act = prefix + "_atk_light"
	
	send_input(dir_act, true)
	send_input(dir_act, false)
	send_input(dir_act, true) 
	
	await get_tree().create_timer(0.15).timeout
	send_input(atk_act, true)
	
	await get_tree().create_timer(0.1).timeout
	send_input(atk_act, false)
	send_input(dir_act, false)
	is_doing_macro = false

func execute_crouch_macro() -> void:
	is_doing_macro = true
	var crouch_act = prefix + "_crouch"
	var atk_act = prefix + "_atk_light"
	
	send_input(crouch_act, true)
	
	await get_tree().create_timer(0.1).timeout 
	send_input(atk_act, true)
	
	await get_tree().create_timer(0.1).timeout
	send_input(atk_act, false)
	send_input(crouch_act, false)
	is_doing_macro = false

func execute_backdash_macro(back_dir: String) -> void:
	is_doing_macro = true
	var dir_act = prefix + "_" + back_dir
	
	send_input(dir_act, true)
	send_input(dir_act, false)
	send_input(dir_act, true)
	
	await get_tree().create_timer(0.1).timeout
	send_input(dir_act, false)
	is_doing_macro = false

# =========================================================

func release_all() -> void:
	for action_name in current_pressed:
		send_input(action_name, false)
	current_pressed.clear()

func send_input(action_name: String, is_pressed: bool) -> void:
	var ev = InputEventAction.new()
	ev.action = action_name
	ev.pressed = is_pressed
	Input.parse_input_event(ev)

func _exit_tree() -> void:
	release_all()
