extends State

var iframe_duration: float = 0.1 # Время неуязвимости при уклонении вниз
var timer: float = 0.0

func enter() -> void:
	timer = 0.0
	fighter.anim_player.play("crouch")
	fighter.velocity.x = 0
	
	# Включаем неуязвимость на старте приседа!
	fighter.is_invincible = true

func process_input(event: InputEvent) -> void:
	if event.is_action_released(fighter.action("crouch")):
		state_machine.transition_to("Idle")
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
		
	if event.is_action_pressed(fighter.action("block")):
		state_machine.transition_to("Block")
		return

func process_physics(delta: float) -> void:
	timer += delta
	
	# Выключаем неуязвимость, когда время вышло (но продолжаем сидеть)
	if fighter.is_invincible and timer >= iframe_duration:
		fighter.is_invincible = false

	fighter.face_opponent()
	
	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta
		
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 1500 * delta)
	fighter.move_and_slide()

func exit() -> void:
	# Обязательно сбрасываем неуязвимость при выходе (вставании)
	fighter.is_invincible = false
