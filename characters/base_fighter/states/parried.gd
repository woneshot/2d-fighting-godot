extends State

var stun_duration: float = 0.6
var timer: float = 0.0

func enter() -> void:
	timer = 0.0
	fighter.anim_player.play("parried")

func process_input(event: InputEvent) -> void:
	# ... (буфер ввода оставляем как был)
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
		
	# ЖЕСТКИЙ ТОРМОЗ (2000 вместо 1000)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 2000 * delta)
	fighter.move_and_slide()
	
	if timer >= stun_duration:
		state_machine.transition_to("Idle")
