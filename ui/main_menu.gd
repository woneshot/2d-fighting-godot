extends Control

func _ready() -> void:
	AudioManager.play_menu_music()

func _input(event: InputEvent) -> void:
	# Если игрок 1 нажал легкую атаку (или Enter/Space)
	if event.is_action_pressed("p1_atk_light") or event.is_action_pressed("ui_accept"):
		# Здесь позже будет звук "ВШУУХ" и дроп бита!
		get_tree().change_scene_to_file("res://ui/SelectScreen.tscn")
