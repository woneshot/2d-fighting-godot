extends State

# НОВЫЕ ПЕРЕМЕННЫЕ ДЛЯ АТАКИ В ПРЫЖКЕ
@export var damage: int = 5
@export var hitstun_time: float = 0.15
@export var knockback: float = 50.0
@export var guard_damage: float = 5.0

# ДОБАВЬ ЭТИ ДВЕ СТРОКИ:
@export var hitstop_duration: float = 0.02
@export var shake_intensity: float = 0.0

@export var blood_angle: float = 0.0

var has_hit: bool = false

func enter() -> void:
	has_hit = false
	fighter.anim_player.play("jump")
	fighter.velocity.y = fighter.jump_velocity
	# velocity.x мы не трогаем, она достается нам в наследство от стейта Run или Walk!

func process_physics(delta: float) -> void:
	fighter.velocity.y += fighter.gravity * delta

	var direction = Input.get_axis(fighter.action("left"), fighter.action("right"))
	
	if direction != 0:
		# Если игрок жмет кнопку в воздухе - даем ему немного подруливать (air control)
		# Но мы не позволяем ему мгновенно развернуться или превысить скорость бега
		fighter.velocity.x = move_toward(fighter.velocity.x, direction * fighter.speed, 100 * delta)
	else:
		# Если игрок отпустил кнопки - персонаж летит ПО ИНЕРЦИИ!
		# Торможение в воздухе делаем минимальным (например, 50 вместо 300)
		fighter.velocity.x = move_toward(fighter.velocity.x, 0, 50 * delta)

	fighter.move_and_slide()

	# Приземление
	if fighter.is_on_floor():
		# === СПАВН ПЫЛИ ПРИ ПРИЗЕМЛЕНИИ ===
		VFXManager.spawn_dust(fighter.global_position, 0.0)
		var dir = Input.get_axis(fighter.action("left"), fighter.action("right"))
		if dir != 0:
			state_machine.transition_to("Walk")
		else:
			state_machine.transition_to("Idle")
