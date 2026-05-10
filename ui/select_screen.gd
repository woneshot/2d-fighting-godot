extends Control

@onready var p1_label = $CanvasLayer/P1_Label
@onready var p2_label = $CanvasLayer/P2_Label
@onready var stage_label = $CanvasLayer/Stage_Label
@onready var stage_preview = $StagePreview # TextureRect

var char_list = ["Random", "Knight", "Samurai", "Mage", "Skeleton"]
var stage_list = ["Random", "Temple", "Cemetery", "Forest", "Ruins"]

var p1_idx: int = 0
var p2_idx: int = 0
var stage_idx: int = 0

# Словарь превью-картинок (проверь пути!)
var stage_previews = {
	"Random":   preload("res://bgs/random.png"),
	"Temple":   preload("res://bgs/PNG/Battleground2/Bright/Battleground2.png"),
	"Cemetery": preload("res://bgs/PNG/Battleground4/Bright/Battleground4.png"),
	"Forest":   preload("res://bgs/PNG/Battleground3/Bright/Battleground3.png"),
	"Ruins":    preload("res://bgs/PNG/Battleground1/Bright/Battleground1.png")
}

var p1_idx_prev: int = -1
var stage_idx_prev: int = -1

func _ready() -> void:
	AudioManager.play_select_music()
	randomize()
	update_ui()
	update_preview()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("p1_left"):
		p1_idx = (p1_idx - 1 + char_list.size()) % char_list.size()
		update_ui()
	elif event.is_action_pressed("p1_right"):
		p1_idx = (p1_idx + 1) % char_list.size()
		update_ui()
		
	if event.is_action_pressed("p2_left"):
		p2_idx = (p2_idx - 1 + char_list.size()) % char_list.size()
		update_ui()
	elif event.is_action_pressed("p2_right"):
		p2_idx = (p2_idx + 1) % char_list.size()
		update_ui()
		
	if event.is_action_pressed("p1_jump"):
		stage_idx = (stage_idx - 1 + stage_list.size()) % stage_list.size()
		update_ui()
		update_preview()
	elif event.is_action_pressed("p1_crouch"):
		stage_idx = (stage_idx + 1) % stage_list.size()
		update_ui()
		update_preview()
		
	if event.is_action_pressed("ui_accept"):
		var final_p1 = char_list[p1_idx]
		var final_p2 = char_list[p2_idx]
		var final_stage = stage_list[stage_idx]
		
		var real_chars = char_list.duplicate()
		real_chars.erase("Random")
		var real_stages = stage_list.duplicate()
		real_stages.erase("Random")
		
		if final_p1 == "Random":
			final_p1 = real_chars.pick_random()
		if final_p2 == "Random":
			final_p2 = real_chars.pick_random()
		if final_stage == "Random":
			final_stage = real_stages.pick_random()
		
		MatchData.p1_selected = final_p1
		MatchData.p2_selected = final_p2
		MatchData.stage_selected = final_stage
		
		print("БОЙ НАЧИНАЕТСЯ: ", final_p1, " VS ", final_p2, " НА АРЕНЕ ", final_stage)
		get_tree().change_scene_to_file(MatchData.get_stage_path())

func update_ui() -> void:
	p1_label.text = "P1: " + char_list[p1_idx]
	p2_label.text = "P2: " + char_list[p2_idx]
	stage_label.text = "STAGE: " + stage_list[stage_idx]

func update_preview() -> void:
	var stage_name = stage_list[stage_idx]
	
	if stage_previews.has(stage_name) and stage_previews[stage_name] != null:
		stage_preview.texture = stage_previews[stage_name]
		stage_preview.show()
	else:
		# Random или нет картинки — просто черный фон
		stage_preview.texture = null
		stage_preview.hide()
