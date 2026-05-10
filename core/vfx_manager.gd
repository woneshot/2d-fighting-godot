extends Node

var blood_scene: PackedScene
var parry_spark_scene = preload("res://vfx/ParrySparks.tscn") # Проверь свой путь!

func _ready() -> void:
	# Загружаем сцену (проверь путь!)
	blood_scene = load("res://vfx/BloodParticles.tscn")


# Умный спавн крови
func spawn_blood(pos: Vector2, dir: int, angle_degrees: float) -> void:
	
	if not blood_scene: 
		print("ОШИБКА: Сцена крови не загружена!")
		return
	
	print("Спавним кровь на позиции: ", pos)
	
	var effect = blood_scene.instantiate() as GPUParticles2D
	get_tree().current_scene.add_child(effect)
	
	effect.global_position = pos
	
	# 1. Поворачиваем ВЕСЬ узел частиц на заданный угол
	# Если мы стоим справа (dir = -1), угол нужно инвертировать, чтобы кровь не летела назад
	effect.rotation_degrees = angle_degrees * dir 
	
	# 2. Направляем частицы в сторону атакующего (разворот по X)
	effect.scale.x = dir
	

	
	effect.emitting = true
	
	# Удаляем через 2 секунды
	get_tree().create_timer(2.0, false).timeout.connect(effect.queue_free)
	
	
func spawn_parry_spark(pos: Vector2):
	var spark = parry_spark_scene.instantiate()
	spark.global_position = pos
	# Добавляем прямо на текущую арену
	get_tree().current_scene.add_child(spark)
	
	
var dust_scene = preload("res://vfx/DustParticles.tscn")

# dir = 0 (приземление, пыль вверх), dir = 1 или -1 (торможение)
func spawn_dust(pos: Vector2, dir: float = 0.0) -> void:
	var dust = dust_scene.instantiate()
	dust.global_position = pos
	
	# Если передали направление торможения, наклоняем эмиттер
	if dir != 0.0:
		# Наклоняем партиклы в сторону скольжения
		dust.process_material.direction = Vector3(dir, -0.5, 0)
		dust.process_material.initial_velocity_min = 100
		dust.process_material.initial_velocity_max = 150
	else:
		# Обычное приземление (разлет в стороны)
		dust.process_material.direction = Vector3(0, -1, 0)
		
	get_tree().current_scene.add_child(dust)
