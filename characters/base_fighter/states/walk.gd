extends State

var current_dir_mode: int = 0  # 1 = вперед, -1 = назад, 0 = стоим

func enter() -> void:
	current_dir_mode = 0

func process_input(event: InputEvent) -> void:
		# ПРИСЕД (только если у бойца есть узел Crouch)
	if event.is_action_pressed(fighter.action("crouch")): # Добавь p1_crouch (S) и p2_crouch (Вниз) в настройки проекта!
		if state_machine.has_node("Crouch"):
			state_machine.transition_to("Crouch")
			return
	
	if event.is_action_pressed(fighter.action("atk_light")):
		state_machine.transition_to("Attack1")
		return
	if event.is_action_pressed(fighter.action("atk_med")):
		state_machine.transition_to("Attack2")
		return
	if event.is_action_pressed(fighter.action("atk_heavy")):
		state_machine.transition_to("Attack3")
		return
	if event.is_action_pressed(fighter.action("jump")):
		state_machine.transition_to("Jump")
		return
	if event.is_action_pressed(fighter.action("block")):
		state_machine.transition_to("Block")
		return

		# Дабл тап вправо
	if event.is_action_pressed(fighter.action("right")):
		if fighter.check_double_tap(1):
			if fighter.is_moving_forward(1):
				state_machine.transition_to("Run")
				return
			else:
				# Проверяем кулдаун перед бэкдэшем
				var now = Time.get_ticks_msec()
				if now - fighter.last_backdash_time >= fighter.BACKDASH_COOLDOWN:
					state_machine.transition_to("Backdash")
				return

	# Дабл тап влево
	if event.is_action_pressed(fighter.action("left")):
		if fighter.check_double_tap(-1):
			if fighter.is_moving_forward(-1):
				state_machine.transition_to("Run")
				return
			else:
				var now = Time.get_ticks_msec()
				if now - fighter.last_backdash_time >= fighter.BACKDASH_COOLDOWN:
					state_machine.transition_to("Backdash")
				return

func process_physics(delta: float) -> void:
	fighter.face_opponent()

	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta

	var direction = Input.get_axis(fighter.action("left"), fighter.action("right"))
	if direction == 0:
		# === СПАВН ПЫЛИ ОТ ШАГА ===
		# Для шага пыли можно меньше, но мы юзаем тот же эффект для простоты
		VFXManager.spawn_dust(fighter.global_position, fighter.pivot.scale.x)
		state_machine.transition_to("Idle")
		return

	var moving_forward = fighter.is_moving_forward(direction)

	if moving_forward:
		# ХОДЬБА ВПЕРЕД
		fighter.velocity.x = direction * fighter.speed
		if current_dir_mode != 1:
			current_dir_mode = 1
			fighter.fast_back = false
			fighter.anim_player.speed_scale = 1.0
			fighter.anim_player.play("walk") # Обычная ходьба
	else:
		# ХОДЬБА НАЗАД
		var mult = 1.2 if fighter.fast_back else 0.6
		fighter.velocity.x = direction * fighter.speed * mult
		if current_dir_mode != -1:
			current_dir_mode = -1
			fighter.anim_player.speed_scale = mult
			fighter.anim_player.play("walk_back") # НОВАЯ АНИМАЦИЯ НАЗАД

	fighter.move_and_slide()

func exit() -> void:
	fighter.anim_player.speed_scale = 1.0
	fighter.fast_back = false
	current_dir_mode = 0
