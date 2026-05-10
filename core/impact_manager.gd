extends Node

var shake_intensity: float = 0.0
var shake_timer: float = 0.0
var camera: Camera2D
var last_time: int = 0

func _ready() -> void:
	last_time = Time.get_ticks_msec()

func _process(_delta: float) -> void:
	# Считаем реальное время, чтобы тряска работала даже во время хитстопа (замедления)
	var now = Time.get_ticks_msec()
	var real_delta = (now - last_time) / 1000.0
	last_time = now

	# Логика тряски
	if shake_timer > 0:
		shake_timer -= real_delta
		if not camera:
			camera = get_viewport().get_camera_2d()
		
		if camera:
			# Случайное смещение камеры
			camera.offset = Vector2(
				randf_range(-shake_intensity, shake_intensity),
				randf_range(-shake_intensity, shake_intensity)
			)
	else:
		# Возвращаем камеру ровно в центр, когда тряска закончилась
		if camera and camera.offset != Vector2.ZERO:
			camera.offset = Vector2.ZERO

# Твой рабочий хитстоп оставляем как есть
func hitstop(duration: float) -> void:
	Engine.time_scale = 0.001
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

# НОВАЯ ФУНКЦИЯ: Запуск тряски
func shake(intensity: float, duration: float) -> void:
	camera = get_viewport().get_camera_2d()
	shake_intensity = intensity
	shake_timer = duration
