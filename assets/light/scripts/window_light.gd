extends Node2D

@export var min_energy: float = 0.1
@export var max_energy: float = 0.7
@export var pulse_speed: float = 0.7 # Чем меньше, тем медленнее и плавнее пульс

var time_passed: float = 0.0
var lights: Array[PointLight2D] = []

func _ready() -> void:
	# На старте собираем все дочерние источники света в массив,
	# чтобы не искать их каждый кадр
	for child in get_children():
		if child is PointLight2D:
			lights.append(child)

func _process(delta: float) -> void:
	time_passed += delta
	
	# 1. Считаем волну ОДИН раз для всех (идеальная синхронизация)
	var wave = sin(time_passed * pulse_speed)
	var normalized_wave = (wave + 1.0) / 2.0
	var current_energy = lerp(min_energy, max_energy, normalized_wave)
	
	# 2. Раздаем вычисленную яркость всем дочерним узлам
	for light in lights:
		light.energy = current_energy
