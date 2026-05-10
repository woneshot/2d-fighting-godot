extends State

var has_fallen: bool = false

func enter() -> void:
	fighter.is_guard_broken = true
	has_fallen = false
	# Включаем кадр, где он отлетает назад (например, сильный hurt)
	fighter.anim_player.play("guard_break_slide") 

func process_physics(delta: float) -> void:
	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta
		
	# Тормозим персонажа (можешь покрутить цифру 1000, если хочешь чтобы он скользил дольше/меньше)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0, 1000 * delta)
	fighter.move_and_slide()

	# Если он еще не упал на колени, И скорость почти погасла
	if not has_fallen and abs(fighter.velocity.x) < 10.0:
		has_fallen = true
		# Запускаем анимацию падения на колени
		fighter.anim_player.play("guard_break_fall")

func exit() -> void:
	fighter.is_guard_broken = false
