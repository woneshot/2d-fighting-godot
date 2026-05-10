class_name BaseFighter extends CharacterBody2D

@export var max_hp: int = 100
var current_hp: int = 100

@export var max_guard: float = 100.0  # НОВОЕ: Шкала блока
var current_guard: float = 100.0      # НОВОЕ: Текущий блок
var is_blocking: bool = false         # НОВОЕ: Флаг блока
var is_guard_broken: bool = false     # НОВОЕ: Флаг стана пробития

@export var speed: float = 150.0
@export var run_speed: float = 300.0
@export var jump_velocity: float = -400.0
@export var input_prefix: String = "p1"
@export var push_distance: float =27.5
@export var push_height: float = 60.0
@export var parry_window: float = 0.1 # 6 кадров для рыцаря
var is_parrying: bool = false         # Флаг активного окна парирования
var died_on_knees: bool = false

var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")
var fast_back: bool = false

# === НЕУЯЗВИМОСТЬ И БЭКДЭШ ===
var is_invincible: bool = false
var last_backdash_time: int = 0
const BACKDASH_COOLDOWN: int = 500 # Нельзя спамить бэкдэш чаще чем раз в полсекунды

@onready var pivot: Node2D = $Pivot
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine

@export var alt_palette_material: ShaderMaterial

# === ИИ И МЕНЮ ===
var is_bot: bool = false
var bot_brain: Node = null

func apply_alt_palette():
	if alt_palette_material != null:
		# Применяем материал на спрайт внутри Pivot
		$Pivot/Sprite2D.material = alt_palette_material

var opponent: BaseFighter

func _ready() -> void:
	current_hp = max_hp
	current_guard = max_guard

# НОВОЕ: Регенерация блока (5 в секунду), если не блокируем и не сломаны
func _process(delta: float) -> void:
	if not is_blocking and not is_guard_broken and current_guard < max_guard:
		current_guard += 5.0 * delta
		if current_guard > max_guard:
			current_guard = max_guard

func _physics_process(delta: float) -> void:
	# Расталкиваем друг друга каждый кадр!
	push_apart()
	
	

func action(name: String) -> String:
	return input_prefix + "_" + name
	
# === НОВОЕ: ПЕРЕХВАТЧИК ИНПУТА ===
func get_input(action_name: String) -> bool:
	if is_bot and bot_brain:
		# Если это бот в меню — спрашиваем его мозг
		return bot_brain.is_pressing(action_name)
	else:
		# Если это живой игрок — спрашиваем реальную клавиатуру
		return Input.is_action_pressed(action(action_name))
		
func get_input_just_pressed(action_name: String) -> bool:
	if is_bot and bot_brain:
		return bot_brain.is_pressing(action_name)
	else:
		return Input.is_action_just_pressed(action(action_name))

func face_opponent() -> void:
	if not opponent:
		return
	if opponent.global_position.x < global_position.x:
		pivot.scale.x = -1
	elif opponent.global_position.x > global_position.x:
		pivot.scale.x = 1

func is_moving_forward(direction: float) -> bool:
	var facing_right = pivot.scale.x > 0
	return (facing_right and direction > 0) or (not facing_right and direction < 0)

# === ГОРИЗОНТАЛЬНЫЙ ПУШ ===
func push_apart() -> void:
	if not opponent:
		return
		
	var x_diff = global_position.x - opponent.global_position.x
	var y_diff = global_position.y - opponent.global_position.y
	
	# Расталкиваем ТОЛЬКО если они близко и по X, и по Y
	if abs(x_diff) < push_distance and abs(y_diff) < push_height:
		var push = (push_distance - abs(x_diff)) * 0.5
		if x_diff > 0:
			global_position.x += push
			opponent.global_position.x -= push
		elif x_diff < 0:
			global_position.x -= push
			opponent.global_position.x += push
		else:
			# Точно на одной точке — растолкнуть в стороны
			global_position.x += push
			opponent.global_position.x -= push

# === СИСТЕМА ДВОЙНОГО ТАПА ===
var last_tap_time: int = 0
var last_tap_dir: int = 0
const DOUBLE_TAP_WINDOW: int = 250

func check_double_tap(dir: int) -> bool:
	var current_time = Time.get_ticks_msec()
	if dir == last_tap_dir and (current_time - last_tap_time) <= DOUBLE_TAP_WINDOW:
		return true
	last_tap_dir = dir
	last_tap_time = current_time
	return false
	
func take_damage(amount: int, hitstun_time: float, knockback: float, guard_dmg: float, b_angle: float = 0.0) -> void:
	var dir = sign(global_position.x - opponent.global_position.x) if opponent else 1
	
		# 1. Если мы в стане после пробития блока
	if is_guard_broken:
		current_hp -= amount
		current_hp = max(current_hp, 0)
		velocity.x = dir * knockback
		
		print(name, " ПОЛУЧИЛ ПОЛНЫЙ УРОН В СТАНЕ! HP: ", current_hp)
		
		if current_hp <= 0:
			died_on_knees = true  # Запоминаем ДО перехода
			state_machine.transition_to("Dead")
			return
			
		is_guard_broken = false
		current_guard = max_guard
		var hurt_state = state_machine.get_node("Hurt")
		hurt_state.stun_duration = hitstun_time
		state_machine.transition_to("Hurt")
		return

	# 2. Если мы блокируем
	if is_blocking:
		current_guard -= guard_dmg
		velocity.x = dir * (knockback * 0.5)
		
		if current_guard <= 0:
			current_guard = 0
			velocity.x = dir * 300.0
			print(name, " GUARD BREAK!!!")
			
			ImpactManager.hitstop(0.1)
			ImpactManager.shake(12.0, 0.3) 
			
			# === ВЫСЕР НАДПИСИ ЧЕРЕЗ UI ===
			GameManager.guard_break_occurred.emit()
			
			state_machine.transition_to("GuardBreak")
		else:
			var chip = max(1, int(amount * 0.15))
			if current_hp - chip > 0:
				current_hp -= chip
			print(name, " ЗАБЛОКИРОВАЛ! Чип: ", chip, " | Guard: ", current_guard)
		return

		# 3. Обычное попадание (КРОВЬ!)
	current_hp -= amount
	current_hp = max(current_hp, 0)
	velocity.x = dir * knockback
	
	# === НОВОЕ: ВЫЗОВ КРОВИ С УГЛОМ И РАНДОМОМ ===
	# Рандомизируем высоту спавна от -40 (грудь) до -10 (живот)
	var random_y = randf_range(-30.0, -40.0)
	var hit_pos = global_position + Vector2(0, random_y)
	
	# Вызываем спавн крови, передаем направление (-dir) и угол атаки (b_angle)
	VFXManager.spawn_blood(hit_pos, -dir, b_angle)
	
	if current_hp <= 0:
		# Фиксированный отлет при смерти
		velocity.x = dir * 300.0
		state_machine.transition_to("Dead")
		return
	else:
		var hurt_state = state_machine.get_node("Hurt")
		hurt_state.stun_duration = hitstun_time
		state_machine.transition_to("Hurt")
		
# Вызывается, когда МЫ успешно парировали врага
func successful_parry(attacker: BaseFighter) -> void:
	print(name, " ПАРИРОВАЛ АТАКУ ", attacker.name, "!")
	
	# Восстанавливаем немного стамины блока за успешное парирование (как бонус)
	current_guard = min(current_guard + 15.0, max_guard)
	
	# Можно заново проиграть анимацию блока, чтобы визуально "дернуть" щитом
	anim_player.call_deferred("play", "block")
	
	# Отправляем атакующего в стан
	attacker.get_parried(self)

# Вызывается, когда НАШУ атаку спарировали
func get_parried(defender: BaseFighter) -> void:
	var dir = sign(global_position.x - defender.global_position.x) if defender else 1
	
	# МИКРО-ОТСКОК. Чтобы просто показать импакт, но оставить врага рядом.
	# Если хочешь, чтобы он вообще стоял как вкопанный, поставь 0.0.
	velocity.x = dir * 50.0 
	
	state_machine.transition_to("Parried")	
	
# === БУФЕР ВВОДА ===
var buffered_action: String = ""
var buffer_time: int = 0
const BUFFER_WINDOW: int = 250  # Миллисекунды (0.2 сек)

func buffer_input(action_name: String) -> void:
	buffered_action = action_name
	buffer_time = Time.get_ticks_msec()

func consume_buffer() -> String:
	if buffered_action == "":
		return ""
	var elapsed = Time.get_ticks_msec() - buffer_time
	if elapsed <= BUFFER_WINDOW:
		var action = buffered_action
		buffered_action = ""
		return action
	# Протухло
	buffered_action = ""
	return ""
