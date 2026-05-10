extends PointLight2D

@export var min_energy: float = 0.6
@export var max_energy: float = 1.4
@export var pulse_speed: float = 1.5 # Чем меньше, тем медленнее и плавнее пульс

var time_passed: float = 0.0

func _process(delta: float) -> void:
	time_passed += delta
	
	# Одиночный чистый синус дает идеальное плавное колебание (от -1 до 1)
	var wave = sin(time_passed * pulse_speed)
	
	# Смещаем синусоиду в диапазон от 0 до 1
	var normalized_wave = (wave + 1.0) / 2.0
	
	# Плавно меняем яркость от минимума к максимуму
	energy = lerp(min_energy, max_energy, normalized_wave)
	
	# Эффект "дыхания" самого пятна света (чуть расширяется при разгорании)
	texture_scale = lerp(0.95, 1.05, normalized_wave)
