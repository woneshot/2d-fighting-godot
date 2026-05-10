extends Node2D

var knight_scene = preload("res://characters/Knight/Knight.tscn")
var samurai_scene = preload("res://characters/Samurai/Samurai.tscn")

var fighters: Array[BaseFighter] = []

func _ready() -> void:
	# 1. Включаем боевку, чтобы они не стояли вечно в Idle
	GameManager.is_combat_active = true
	
	# 2. Музыка меню (если у тебя есть AudioManager)
	if AudioManager.has_method("play_menu_music"):
		AudioManager.play_menu_music()

	# ==========================================
	# СПАВН ДОРОЖКИ 1 (ПЕРЕДНИЙ ПЛАН)
	# ==========================================
	# Позиции Y подгони под свой пол (например 300)
	var f1 = spawn_bot(knight_scene, Vector2(150, 300), 1, 0, 1.3)
	var f2 = spawn_bot(samurai_scene, Vector2(490, 300), 2, 0, 1.3)
	
	f1.opponent = f2
	f2.opponent = f1

	# ==========================================
	# СПАВН ДОРОЖКИ 2 (ЗАДНИЙ ПЛАН)
	# ==========================================
	# Позиции Y ставим ВЫШЕ (например 240), масштаб МЕНЬШЕ (0.85), Z-index = -2
	var f3 = spawn_bot(samurai_scene, Vector2(220, 150), 3, -1, 0.85)
	var f4 = spawn_bot(knight_scene, Vector2(420, 150), 4, -1, 0.85)
	
	f3.opponent = f4
	f4.opponent = f3
	
	# Если выпал зеркальный матч на линии, красим одного в альт-палитру
	f2.apply_alt_palette() # f2 и f3 у нас самураи, можно оставить как есть, а можно покрасить

	fighters = [f1, f2, f3, f4]


# Универсальная функция создания бота
func spawn_bot(scene: PackedScene, pos: Vector2, bot_id: int, z_idx: int, bot_scale: float) -> BaseFighter:
	var fighter = scene.instantiate() as BaseFighter
	fighter.global_position = pos
	fighter.z_index = z_idx
	
	# Фейковое 3D (уменьшаем тех, кто сзади)
	fighter.scale = Vector2(bot_scale, bot_scale)
	
	add_child(fighter)

	# --- ИЗОЛЯЦИЯ ДОРОЖЕК (Магия коллизий) ---
	# Разводим их по разным физическим слоям, чтобы они не толкали и не били соседнюю линию
	var hurtbox = fighter.get_node("Pivot/Hurtbox")
	var hitbox = fighter.get_node("Pivot/Hitbox")
	
	if z_idx == 0: 
		# Передняя дорожка (Слой 2)
		fighter.collision_layer = 2  # Физическое тело
		fighter.collision_mask = 1   # 1 (Стены меню) + 2 (Враг на линии)
		hurtbox.collision_layer = 2
		hitbox.collision_mask = 2
	else:
		# Задняя дорожка (Слой 3)
		fighter.collision_layer = 4  
		fighter.collision_mask = 1   # 1 (Стены меню) + 4 (Враг на линии 2)
		hurtbox.collision_layer = 4
		hitbox.collision_mask = 4

	# --- ВЫДАЕМ МОЗГИ ---
	var brain = BotBrain.new()
	fighter.add_child(brain)
	brain.setup(fighter, "bot" + str(bot_id))
	
	return fighter

func _process(_delta: float) -> void:
	# ==========================================
	# БЕССМЕРТИЕ (Хак для меню)
	# ==========================================
	# Проверяем ХП всех ботов. Если падает ниже 30% — моментально и незаметно отхиливаем до фулла.
	# Они будут драться вечно, не переходя в стейт Dead.
	for f in fighters:
		if is_instance_valid(f):
			if f.current_hp < (f.max_hp * 0.3):
				f.current_hp = f.max_hp
				f.current_guard = f.max_guard
