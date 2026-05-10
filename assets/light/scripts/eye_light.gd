extends PointLight2D

@export var flash_energy: float = 10     # Сила максимальной вспышки (с запасом)
@export var idle_energy: float = 0.0        # 0.0 = глаза полностью черные. Можно поставить 0.2, чтобы чуть тлели
@export var fade_speed: float = 1.5         # Чем больше цифра, тем быстрее глаза потухнут после вспышки
@export var base_cooldown: float = 3    # В среднем раз в 10 секунд
@export var time_variance: float = 0      # Рандомный разброс (вспыхнет через 7-13 секунд)

var timer: float = 0.0
var next_flash_time: float = 0.0

func _ready() -> void:
	# Сразу тушим глаза на старте
	energy = idle_energy
	_roll_next_time()

func _process(delta: float) -> void:
	timer += delta
	
	# 1. Если пришло время — РЕЗКАЯ ВСПЫШКА
	if timer >= next_flash_time:
		energy = flash_energy
		timer = 0.0
		_roll_next_time()
		
	# 2. ПЛАВНОЕ ЗАТУХАНИЕ каждый кадр
	# Формула lerp с delta дает эффект остывающего металла (сначала тухнет быстро, потом медленно)
	if energy > idle_energy:
		energy = lerp(energy, idle_energy, delta * fade_speed)

# Функция для вычисления времени до следующей вспышки
func _roll_next_time() -> void:
	next_flash_time = base_cooldown + randf_range(-time_variance, time_variance)
