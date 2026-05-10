extends State

func enter() -> void:
	if fighter.died_on_knees:
		fighter.anim_player.play("dead_from_knees")
	else:
		fighter.anim_player.play("dead")
		
	fighter.set_collision_layer_value(2, false)
	fighter.set_collision_mask_value(2, false)
	# НОВОЕ: Сообщаем менеджеру, кто умер
	GameManager.on_fighter_died(fighter.input_prefix)

func process_physics(delta: float) -> void:
	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta
		
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 800 * delta)
	fighter.move_and_slide()
