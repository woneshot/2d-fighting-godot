extends State

var duration: float = 0.35      # Общая длина бэкдэша
var iframe_duration: float = 0.15 # Сколько секунд в начале мы неуязвимы
var timer: float = 0.0
@export var backdash_speed: float = 250.0 # НОВОЕ: Настраиваемая дистанция отскока

func enter() -> void:
	timer = 0.0
	fighter.is_invincible = true # Включаем i-frames сразу!
	
	# Обновляем кулдаун в базовом классе
	fighter.last_backdash_time = Time.get_ticks_msec()
	
	# Запускаем анимацию бэкдэша (если её нет, используем slide/hurt)
	# Можешь создать отдельную анимацию "backdash" в плеере
	fighter.anim_player.play("backdash") 
	fighter.anim_player.speed_scale = 1.5

func process_physics(delta: float) -> void:
	timer += delta
	
	# Выключаем i-frames, когда их время вышло
	if fighter.is_invincible and timer >= iframe_duration:
		fighter.is_invincible = false
		
	# Направление отскока (всегда назад от врага)
	fighter.face_opponent()
	var dir = -fighter.pivot.scale.x 
	
	if not fighter.is_on_floor():
		fighter.velocity.y += fighter.gravity * delta

	# Первую половину летим быстро, потом резко тормозим
	if timer < duration * 0.5:
		fighter.velocity.x = dir * backdash_speed # Скорость отскока
	else:
		fighter.velocity.x = move_toward(fighter.velocity.x, 0, 1500 * delta)

	fighter.move_and_slide()
	
	if timer >= duration:
		# === СПАВН ПЫЛИ ОТ ШАГА ===
		# Для шага пыли можно меньше, но мы юзаем тот же эффект для простоты
		VFXManager.spawn_dust(fighter.global_position, fighter.pivot.scale.x)
		state_machine.transition_to("Idle")

func exit() -> void:
	fighter.is_invincible = false # На всякий случай сбрасываем
	fighter.anim_player.speed_scale = 1.0
