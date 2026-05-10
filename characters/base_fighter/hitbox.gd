extends Area2D

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if not area.has_method("get_fighter"):
		return
	
	var target = area.get_fighter()
	var attacker = owner as BaseFighter
	
	if target == attacker:
		return
		
	# Если цель неуязвима (i-frames), оружие проходит сквозь неё!
	if target.is_invincible:
		return 
	
	var attack_state = attacker.state_machine.current_state
	
	# Защита от краша, если стейт не атака
	if not "has_hit" in attack_state:
		return
		
	# Если уже ударили этим кадром анимации
	if attack_state.has_hit:
		return
		
	# === 1. ПРОВЕРЯЕМ ПАРИРОВАНИЕ (ДО НАНЕСЕНИЯ УРОНА) ===
	if target.is_parrying and attack_state.is_parryable:
		attack_state.has_hit = true
		
		# --- ЭФФЕКТЫ ПАРИРОВАНИЯ ---
		var contact_point = global_position.lerp(target.global_position, 0.65)
		contact_point.y -= 40.0 # Поднимаем искры на уровень груди/оружия
		
		# Вызов спавна искр (твоя новая функция из VFXManager)
		if VFXManager.has_method("spawn_parry_spark"):
			VFXManager.spawn_parry_spark(contact_point)
		
		# Жесткий хитстоп и шейк при парировании
		ImpactManager.hitstop(0.15) 
		ImpactManager.shake(8.0, 0.2)
		
		# Сообщаем бойцам об успешном парировании (attacker уйдет в Parried)
		target.successful_parry(attacker)
		return # ПРЕРЫВАЕМ ФУНКЦИЮ! Обычный урон не пройдет.


	# === 2. ОБЫЧНОЕ ПОПАДАНИЕ ИЛИ УДАР В БЛОК ===
	attack_state.has_hit = true
	
	# Обычный хитстоп из настроек атаки
	if attack_state.hitstop_duration > 0:
		ImpactManager.hitstop(attack_state.hitstop_duration)
		
	# Обычная тряска из настроек атаки
	if attack_state.shake_intensity > 0:
		ImpactManager.shake(attack_state.shake_intensity, 0.15)
		
	# Наносим урон (Внутри take_damage вызовется кровь или снимется Guard)
	target.take_damage(
		attack_state.damage,
		attack_state.hitstun_time,
		attack_state.knockback,
		attack_state.guard_damage,
		attack_state.blood_angle
	)
