extends Node

# Словари с путями к сценам (Впиши свои реальные пути!)
# Если сцены пока нет, оставляем пустую строку "" как заглушку.
var roster = {
	"Knight": "res://characters/Knight/Knight.tscn", 
	"Samurai": "res://characters/samurai/Samurai.tscn",
	"Mage": "",     # Заглушка
	"Skeleton": ""  # Заглушка
}

var stages = {
	"Temple": "res://levels/MainArena.tscn",
	"Forest": "res://levels/forest.tscn",
	"Ruins": "res://levels/ruins.tscn",   # Заглушка
	"Cemetery": "res://levels/cemetery.tscn"   # Заглушка
}

# Текущий выбор игроков
var p1_selected: String = "Knight"
var p2_selected: String = "Samurai"
var stage_selected: String = "Temple"

# Функция для безопасного получения пути (если выбрана заглушка - даем Рыцаря)
func get_char_path(char_name: String) -> String:
	var path = roster.get(char_name, "")
	if path == "":
		print("Сцена для ", char_name, " еще не готова! Спавним Рыцаря как заглушку.")
		return roster["Knight"]
	return path

func get_stage_path() -> String:
	var path = stages.get(stage_selected, "")
	if path == "":
		return stages["Temple"]
	return path
