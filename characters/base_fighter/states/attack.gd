extends State

@export var anim_name: String = "attack_1"
@export var damage: int = 10
@export var hitstun_time: float = 0.15
@export var knockback: float = 100.0
@export var guard_damage: float = 10.0
@export var is_parryable: bool = true # НОВОЕ: Можно ли спарировать эту атаку?
var can_cancel: bool = false
var has_hit: bool = false
@export var hitstop_duration: float = 0.05 # Время замирания в секундах
@export var shake_intensity: float = 0.0
@export var blood_angle: float = 0.0

func enter() -> void:
	can_cancel = false
	has_hit = false
	# Если это беговая атака — ДЕЛАЕМ РЫВОК
	if anim_name == "run_attack":
		var dir = fighter.pivot.scale.x # Узнаем, куда смотрим (1 или -1)
		fighter.velocity.x = dir * 175.0 # Жестко задаем высокую скорость вперед
	else:
		fighter.velocity.x = 0
	fighter.anim_player.play(anim_name)
	if not fighter.anim_player.animation_finished.is_connected(_on_animation_finished):
		fighter.anim_player.animation_finished.connect(_on_animation_finished)

func exit() -> void:
	has_hit = false
	if fighter.anim_player.animation_finished.is_connected(_on_animation_finished):
		fighter.anim_player.animation_finished.disconnect(_on_animation_finished)

func process_input(event: InputEvent) -> void:
	# Во время атаки нельзя ничего делать, но ЗАПОМИНАЕМ нажатие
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
	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta
	# Для обычной атаки тормозим быстро (1500), для беговой - медленно (500), чтобы скользил
	var friction = 300 if anim_name == "run_attack" else 1500
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, friction * delta)
	fighter.move_and_slide()

func _on_animation_finished(_anim_name: String) -> void:
	state_machine.transition_to("Idle")
