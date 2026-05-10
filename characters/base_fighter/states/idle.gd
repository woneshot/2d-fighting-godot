extends State

func enter() -> void:
	fighter.anim_player.play("idle")
	
	# Проверяем буфер ввода
	var buffered = fighter.consume_buffer()
	if buffered != "":
		match buffered:
			"atk_light":
				state_machine.transition_to("Attack1")
				return
			"atk_med":
				state_machine.transition_to("Attack2")
				return
			"atk_heavy":
				state_machine.transition_to("Attack3")
				return
			"block":
				state_machine.transition_to("Block")
				return
			"jump":
				state_machine.transition_to("Jump")
				return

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

	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 600 * delta)
	fighter.move_and_slide()
	
	# НОВОЕ: Если бой еще не начался, стоим в Idle и не проверяем ходьбу
	if not GameManager.is_combat_active:
		return

	var direction = Input.get_axis(fighter.action("left"), fighter.action("right"))
	if direction != 0:
		state_machine.transition_to("Walk")
