extends State

func enter() -> void:
	fighter.anim_player.play("run")
	

func process_input(event: InputEvent) -> void:
		# Блок
	if event.is_action_pressed(fighter.action("block")):
		state_machine.transition_to("Block")
		return
		
	if event.is_action_pressed(fighter.action("jump")):
		state_machine.transition_to("Jump")
		return
	
	if event.is_action_pressed(fighter.action("atk_light")) \
	or event.is_action_pressed(fighter.action("atk_med")) \
	or event.is_action_pressed(fighter.action("atk_heavy")):
		if state_machine.has_node("RunAttack"):
			print("ИЗ RUN В АТАКУ! Скорость до: ", fighter.velocity.x)
			state_machine.transition_to("RunAttack")
			print("ИЗ RUN В АТАКУ! Скорость после: ", fighter.velocity.x)
		else:
			state_machine.transition_to("Attack1")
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

func process_physics(delta: float) -> void:
	fighter.face_opponent()

	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta

	var direction = Input.get_axis(fighter.action("left"), fighter.action("right"))
	var moving_forward = fighter.is_moving_forward(direction)

	# Бег только вперёд, иначе стоп
	if direction != 0 and moving_forward:
		fighter.velocity.x = direction * fighter.run_speed
	else:
		 # === СПАВН ПЫЛИ ПРИ РЕЗКОМ СТОПЕ ИЗ БЕГА ===
		# Передаем направление, куда смотрел боец, чтобы пыль вылетела вперед
		VFXManager.spawn_dust(fighter.global_position, fighter.pivot.scale.x)
		state_machine.transition_to("Idle")
		return

	fighter.move_and_slide()
