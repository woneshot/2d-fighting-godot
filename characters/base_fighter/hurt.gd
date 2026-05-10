extends State

var stun_duration: float = 0.2
var timer: float = 0.0

func enter() -> void:
	timer = 0.0
	fighter.anim_player.play("hurt")
	fighter.anim_player.speed_scale = 1.0

func process_input(event: InputEvent) -> void:
	# В стане нельзя ничего делать, но ЗАПОМИНАЕМ нажатие
	if event.is_action_pressed(fighter.action("atk_light")):
		fighter.buffer_input("atk_light")
	elif event.is_action_pressed(fighter.action("atk_med")):
		fighter.buffer_input("atk_med")
	elif event.is_action_pressed(fighter.action("atk_heavy")):
		fighter.buffer_input("atk_heavy")
	elif event.is_action_pressed(fighter.action("block")):
		fighter.buffer_input("block")
	elif event.is_action_pressed(fighter.action("jump")):
		fighter.buffer_input("jump")

func process_physics(delta: float) -> void:
	timer += delta
	
	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta
	
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 800 * delta)
	fighter.move_and_slide()
	
	if timer >= stun_duration:
		state_machine.transition_to("Idle")

func exit() -> void:
	fighter.anim_player.speed_scale = 1.0
