extends Sprite2D

@onready var fighter = get_parent() as CharacterBody2D
var floor_y: float = 0.0
var initial_offset_y: float = 0.0

func _ready() -> void:
	# 1. Отвязываем тень от координат перса (теперь она живет своей жизнью по Y)
	top_level = true
	# 2. Запоминаем, насколько низко под ногами ты её поставил в редакторе
	initial_offset_y = position.y

func _process(_delta: float) -> void:
	if not is_instance_valid(fighter):
		queue_free()
		return

	# Тень всегда бегает за бойцом по горизонтали (ось X)
	global_position.x = fighter.global_position.x

	# Если боец стоит на земле — запоминаем уровень пола
	if fighter.is_on_floor():
		floor_y = fighter.global_position.y

	# Жестко прибиваем тень к уровню пола по вертикали (ось Y)
	global_position.y = floor_y + initial_offset_y

	# --- ЛОГИКА УМЕНЬШЕНИЯ И ПРОЗРАЧНОСТИ В ПРЫЖКЕ ---
	# Считаем высоту (насколько пол ниже текущей позиции перса)
	var height = floor_y - fighter.global_position.y
	
	# 150.0 — это примерная максимальная высота прыжка в пикселях. 
	# (Если перс прыгает выше/ниже, можешь подкрутить эту цифру)
	var max_height = 150.0 
	
	# Получаем процент высоты от 0.0 (на земле) до 1.0 (в высшей точке)
	var ratio = clamp(height / max_height, 0.0, 1.0)

	# Уменьшаем размер от 1.0 (100%) до 0.3 (30%)
	scale = Vector2.ONE * lerp(1.0, 0.3, ratio)
	
	# Делаем прозрачной от 1.0 (полностью видима) до 0.0 (невидима)
	modulate.a = lerp(1.0, 0.0, ratio)
