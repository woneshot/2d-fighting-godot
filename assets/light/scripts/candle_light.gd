extends Node2D

@export var min_energy: float = 0.8
@export var max_energy: float = 1.2
@export var flicker_speed: float = 1.0

# Массивы для хранения самих источников и их уникальных сдвигов по времени
var lights: Array[PointLight2D] = []
var offsets: Array[float] = []
var time_passed: float = 0.0

func _ready():
	# Пробегаемся по всем дочерним узлам
	for child in get_children():
		if child is PointLight2D:
			lights.append(child)
			# Даем каждой свече уникальный рандомный сдвиг, чтобы они мигали вразнобой
			offsets.append(randf() * 100.0)

func _process(delta):
	time_passed += delta
	
	# Один цикл управляет всеми свечами сразу (движок кайфует, баги отрисовки уходят)
	for i in range(lights.size()):
		var light = lights[i]
		var offset = offsets[i]
		
		# Математика мерцания для конкретной свечи
		var noise = (sin((time_passed + offset) * flicker_speed) + 
					 sin((time_passed + offset) * flicker_speed * 1.5)) / 2.0
		
		# Нормализуем от 0 до 1
		noise = (noise + 1.0) / 2.0
		
		# Применяем значения
		light.energy = lerp(min_energy, max_energy, noise)
		light.texture_scale = lerp(0.99, 1.01, noise)
