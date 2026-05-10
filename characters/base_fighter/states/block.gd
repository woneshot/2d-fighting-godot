extends State

var time_in_block: float = 0.0

func enter() -> void:
	fighter.is_blocking = true
	fighter.is_parrying = true # Включаем окно парирования!
	time_in_block = 0.0
	fighter.anim_player.play("block")

func process_physics(delta: float) -> void:
	fighter.face_opponent()
	
	# Таймер окна парирования
	time_in_block += delta
	if fighter.is_parrying and time_in_block > fighter.parry_window:
		fighter.is_parrying = false # Окно закрылось, теперь это просто обычный блок
		print(fighter.name, " окно парирования закрыто")

	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta
		
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 800 * delta)
	fighter.move_and_slide()

	if not Input.is_action_pressed(fighter.action("block")):
		state_machine.transition_to("Idle")

func exit() -> void:
	fighter.is_blocking = false
	fighter.is_parrying = false # На всякий случай сбрасываем
