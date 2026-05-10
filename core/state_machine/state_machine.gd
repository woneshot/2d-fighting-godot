class_name StateMachine extends Node

@export var initial_state: State
var current_state: State

func _ready() -> void:
	await owner.ready
	for child in get_children():
		if child is State:
			child.fighter = owner
			child.state_machine = self
	if initial_state:
		current_state = initial_state
		current_state.enter()

func _process(delta: float) -> void:
	if current_state:
		current_state.process_frame(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.process_physics(delta)

func _unhandled_input(event: InputEvent) -> void:
	# НОВОЕ: Игнорируем нажатия кнопок, пока идет заставка раунда
	if not GameManager.is_combat_active:
		return
		
	if current_state:
		if current_state.name == "Dead":
			return
		current_state.process_input(event)

func transition_to(target_state_name: String) -> void:
	if not has_node(target_state_name):
		push_error("StateMachine: State '%s' does not exist." % target_state_name)
		return
	if current_state:
		current_state.exit()
	current_state = get_node(target_state_name)
	current_state.enter()
